#!/usr/bin/env python3
"""Project commands. Same on Windows and in CI (GitHub Actions, Linux).

    python tools/dev.py check    # import headless, fail on script/scene errors and asset errors
    python tools/dev.py test     # run the GUT tests headless
    python tools/dev.py assets   # report triangles/draw calls/textures of every model
    python tools/dev.py assets --fix   # also set model textures to VRAM compressed + mipmaps
    python tools/dev.py export   # export the "Web" preset (release) to build/web/
    python tools/dev.py serve    # serve build/web/ on http://localhost:8060 (Ctrl+C to stop)

The Godot binary is taken from the GODOT environment variable, else `godot_console`
(Windows, prints to the terminal), else `godot` from PATH.
"""

from __future__ import annotations

import functools
import gzip
import hashlib
import http.server
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WEB_PRESET = "Web"
WEB_DIR = ROOT / "build" / "web"
SERVE_HOST = "127.0.0.1"
SERVE_PORT = 8060
TIMEOUT_SECONDS = 600
FINGERPRINT_LENGTH = 10
ANSI_ESCAPE = re.compile(r"\x1b\[[0-9;]*m")
# Lines that mean the project is broken. Warnings are not listed: GDScript warnings that
# matter (e.g. untyped declarations) are configured as errors in project.godot.
ERROR_PATTERN = re.compile(
    r"^\s*(SCRIPT ERROR|USER ERROR|ERROR):|Parse Error|Failed to load script|CHECK FAILED|ASSET ERROR",
    re.MULTILINE,
)


def godot_binary() -> str:
    from_env = os.environ.get("GODOT")
    if from_env:
        return from_env
    for name in ("godot_console", "godot"):
        found = shutil.which(name)
        if found:
            return found
    sys.exit("Godot not found: put it on PATH or set the GODOT environment variable.")


def run_godot(args: list[str], capture: bool) -> tuple[int, str]:
    command = [godot_binary(), "--headless", "--path", str(ROOT), *args]
    print("$ " + " ".join(command), flush=True)
    if not capture:
        return subprocess.run(command, timeout=TIMEOUT_SECONDS).returncode, ""
    result = subprocess.run(
        command,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=TIMEOUT_SECONDS,
        encoding="utf-8",
        errors="replace",
    )
    return result.returncode, ANSI_ESCAPE.sub("", result.stdout)


def report_errors(step: str, code: int, output: str) -> bool:
    errors = [line for line in output.splitlines() if ERROR_PATTERN.search(line)]
    if code == 0 and not errors:
        return True
    print(output)
    print(f"FAILED: {step} (exit code {code}, {len(errors)} error line(s))")
    for line in errors:
        print("  " + line.strip())
    return False


def import_project() -> bool:
    if not (ROOT / ".godot" / "imported").exists():
        # Fresh checkout (GitHub): the project theme is loaded before its font is imported, which
        # prints errors once. This warm-up imports everything; the import below must be clean.
        run_godot(["--import"], capture=True)
    code, output = run_godot(["--import"], capture=True)
    return report_errors("import", code, output)


def cmd_check() -> int:
    if not import_project():
        return 1
    code, output = run_godot(["-s", "res://tools/check.gd"], capture=True)
    if not report_errors("check", code, output):
        return 1
    summary = [line for line in output.splitlines() if line.startswith("CHECK:")]
    print(summary[-1] if summary else "CHECK: ok")
    code, output = run_godot(["-s", "res://tools/asset_report.gd"], capture=True)
    if not report_errors("asset check", code, output):
        return 1
    summary = [line for line in output.splitlines() if line.startswith("ASSETS:")]
    print(summary[-1] if summary else "ASSETS: ok")
    return 0


def cmd_assets(fix: bool = False) -> int:
    if not import_project():
        return 1
    if fix:
        code, output = run_godot(["-s", "res://tools/asset_report.gd", "--", "--fix"], capture=True)
        if not report_errors("asset fix", code, output):
            return 1
        print(next((l for l in reversed(output.splitlines()) if l.startswith("ASSETS:")), "ASSETS: done"))
        if not import_project():
            return 1
    code, output = run_godot(["-s", "res://tools/asset_report.gd"], capture=True)
    print("\n".join(line for line in output.splitlines() if not line.startswith("Godot Engine")))
    return 0 if code == 0 else 1


def cmd_test() -> int:
    if not (ROOT / ".godot" / "global_script_class_cache.cfg").exists() and not import_project():
        return 1
    code, _ = run_godot(["-s", "res://addons/gut/gut_cmdln.gd", "-gexit"], capture=False)
    print("TESTS PASSED" if code == 0 else f"TESTS FAILED (exit code {code})")
    return code


def cmd_export() -> int:
    if not import_project():
        return 1
    if WEB_DIR.exists():
        shutil.rmtree(WEB_DIR)
    WEB_DIR.mkdir(parents=True)
    output_path = (WEB_DIR / "index.html").relative_to(ROOT).as_posix()
    code, output = run_godot(["--export-release", WEB_PRESET, output_path], capture=True)
    if not report_errors("export", code, output) or not (WEB_DIR / "index.html").exists():
        return 1
    if not version_game_files():
        return 1
    print_sizes()
    return 0


def version_game_files() -> bool:
    """Put a fingerprint in the name of the game file and the address of the loader script.

    GitHub Pages lets browsers keep files for 10 minutes. With names that never change, a phone could
    load the new page together with the old game.
    """
    page = WEB_DIR / "index.html"
    pack = WEB_DIR / "index.pck"
    pack_name = f"index-{fingerprint(pack)}.pck"
    replacements = {
        '"index.pck":': f'"{pack_name}":',
        '"executable":"index",': f'"executable":"index","mainPack":"{pack_name}",',
        'src="index.js"': f'src="index.js?v={fingerprint(WEB_DIR / "index.js")}"',
    }
    html = page.read_text(encoding="utf-8")
    for old, new in replacements.items():
        if html.count(old) != 1:
            print(f"FAILED: expected {old} exactly once in index.html (did Godot's web page change?)")
            return False
        html = html.replace(old, new)
    page.write_text(html, encoding="utf-8", newline="\n")
    pack.rename(WEB_DIR / pack_name)
    return True


def fingerprint(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:FINGERPRINT_LENGTH]


def print_sizes() -> None:
    """Size of each exported file, and roughly what a gzip-compressing host transfers."""
    total = total_gzip = 0
    print(f"{'file':<34}{'size':>12}{'gzip':>12}")
    for path in sorted(WEB_DIR.iterdir()):
        if not path.is_file():
            continue
        data = path.read_bytes()
        compressed = len(gzip.compress(data, compresslevel=6))
        total += len(data)
        total_gzip += compressed
        print(f"{path.name:<34}{mib(len(data)):>12}{mib(compressed):>12}")
    print(f"{'total':<34}{mib(total):>12}{mib(total_gzip):>12}")


def mib(size: int) -> str:
    return f"{size / (1024 * 1024):.2f} MiB"


class WebHandler(http.server.SimpleHTTPRequestHandler):
    """Static server with the MIME types Godot's web export needs and no caching."""

    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".html": "text/html",
        ".js": "application/javascript",
        ".wasm": "application/wasm",
        ".pck": "application/octet-stream",
        ".png": "image/png",
        ".svg": "image/svg+xml",
    }

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


def cmd_serve() -> int:
    if not (WEB_DIR / "index.html").exists():
        print("Nothing to serve: run `python tools/dev.py export` first.")
        return 1
    handler = functools.partial(WebHandler, directory=str(WEB_DIR))
    with http.server.ThreadingHTTPServer((SERVE_HOST, SERVE_PORT), handler) as server:
        print(f"Serving {WEB_DIR} at http://localhost:{SERVE_PORT}/ (Ctrl+C to stop)", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
    return 0


COMMANDS = {"check": cmd_check, "test": cmd_test, "assets": cmd_assets, "export": cmd_export, "serve": cmd_serve}


def main() -> int:
    args = sys.argv[1:]
    if args == ["assets", "--fix"]:
        return cmd_assets(fix=True)
    if len(args) != 1 or args[0] not in COMMANDS:
        print(__doc__)
        return 2
    return COMMANDS[args[0]]()


if __name__ == "__main__":
    sys.exit(main())

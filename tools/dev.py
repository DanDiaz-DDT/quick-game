#!/usr/bin/env python3
"""Project commands. Same on Windows and in CI (GitHub Actions, Linux).

    python tools/dev.py check   # import the project headless, fail on script/scene errors
    python tools/dev.py test    # run the GUT tests headless

The Godot binary is taken from the GODOT environment variable, else `godot_console`
(Windows, prints to the terminal), else `godot` from PATH.
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TIMEOUT_SECONDS = 600
ANSI_ESCAPE = re.compile(r"\x1b\[[0-9;]*m")
# Lines that mean the project is broken. Warnings are not listed: GDScript warnings that
# matter (e.g. untyped declarations) are configured as errors in project.godot.
ERROR_PATTERN = re.compile(
    r"^\s*(SCRIPT ERROR|USER ERROR|ERROR):|Parse Error|Failed to load script|CHECK FAILED",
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
    return 0


def cmd_test() -> int:
    if not (ROOT / ".godot" / "global_script_class_cache.cfg").exists() and not import_project():
        return 1
    code, _ = run_godot(["-s", "res://addons/gut/gut_cmdln.gd", "-gexit"], capture=False)
    print("TESTS PASSED" if code == 0 else f"TESTS FAILED (exit code {code})")
    return code


COMMANDS = {"check": cmd_check, "test": cmd_test}


def main() -> int:
    if len(sys.argv) != 2 or sys.argv[1] not in COMMANDS:
        print(__doc__)
        return 2
    return COMMANDS[sys.argv[1]]()


if __name__ == "__main__":
    sys.exit(main())

"""Builds the 5x7 pixel font (BMFont text format) with Italian accents. Each glyph is 5 columns, bit 0 = top row."""
import pathlib

from PIL import Image

OUT = pathlib.Path("assets/fonts")
G = {
    "!": "005F00", '"': "070007", "#": "147F147F14", "$": "242A7F2A12", "%": "2313086462", "&": "3649562050", "'": "07", "(": "1C2241", ")": "41221C",
    "*": "2A1C7F1C2A", "+": "08083E0808", ",": "8060", "-": "080808", ".": "6060", "/": "2010080402", "0": "3E5149453E", "1": "427F40", "2": "6251494946", "3": "2241494936",
    "4": "1814127F10", "5": "2745454539", "6": "3C4A494930", "7": "0171090503", "8": "3649494936", "9": "064949291E", ":": "3636", ";": "8066", "<": "081422", "=": "14141414", ">": "221408",
    "?": "0201510906", "@": "3E415D551E", "A": "7E1111117E", "B": "7F49494936", "C": "3E41414122", "D": "7F4141221C", "E": "7F49494941", "F": "7F09090901", "G": "3E4149497A"[:10], "H": "7F0808087F",
    "I": "417F41", "J": "2040413F01", "K": "7F08142241", "L": "7F40404040", "M": "7F020C027F", "N": "7F0408107F", "O": "3E4141413E", "P": "7F09090906", "Q": "3E4151215E", "R": "7F09192946",
    "S": "4649494931", "T": "01017F0101", "U": "3F4040403F", "V": "1F2040201F", "W": "3F4038403F", "X": "6314081463", "Y": "0708700807", "Z": "6151494543", "[": "7F4141", "]": "41417F", "_": "4040404040",
    "a": "2054545478", "b": "7F48444438", "c": "3844444420", "d": "384444487F", "e": "3854545418", "f": "087E0902", "g": "18A4A4A47C", "h": "7F08040478", "i": "7D", "j": "80847D"[:6], "k": "7F102844", "l": "7F40",
    "m": "7C04780478", "n": "7C08040478", "o": "3844444438", "p": "FC24242418", "q": "18242418FC", "r": "7C080408", "s": "48545424", "t": "043F4420", "u": "3C4040207C", "v": "1C2040201C", "w": "3C4030403C",
    "x": "4428102844", "y": "1CA0A0A07C", "z": "4464544C44", "|": "7F", "~": "0804080408"[:8], "\u2192": "08083E1C08", "\u2665": "0E1F3E1F0E", "\u266a": "60701F0204", "\u2019": "07", "\u2026": "4000400040",
}
G["G"] = "3E4149497A"
ACCENT = {"\u00e0": ("a", 0), "\u00e8": ("e", 0), "\u00e9": ("e", 1), "\u00ec": ("\u0131", 0), "\u00f2": ("o", 0), "\u00f9": ("u", 0),
          "\u00c0": ("A", 0), "\u00c8": ("E", 0), "\u00c9": ("E", 1), "\u00cc": ("I", 0), "\u00d2": ("O", 0), "\u00d9": ("U", 0)}
G["\u0131"] = "7C"
TOP, CELL_H, LINE = 3, 11, 11  # rows kept above the letters for accents


def columns(ch):
    h = G[ch]
    return [int(h[i:i + 2], 16) for i in range(0, len(h), 2)]


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    glyphs = {ch: (columns(ch), None) for ch in G}
    for ch, (base, acute) in ACCENT.items():
        glyphs[ch] = (columns(base), (acute, base.isupper()))
    width = sum(len(c) + 2 for c, _ in glyphs.values()) + 8
    im = Image.new("RGBA", (256, CELL_H * (width // 250 + 1)), (255, 255, 255, 0))
    px, lines, x, y = im.load(), [f"char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=4 page=0 chnl=15"], 1, 0
    for ch, (cols, accent) in glyphs.items():
        if x + max(len(cols), 3) + 1 >= 256:
            x, y = 1, y + CELL_H
        w = max(len(cols), 3 if accent else 1)
        shift = (w - len(cols)) // 2
        for i, bits in enumerate(cols):
            for r in range(8):
                if bits >> r & 1:
                    px[x + shift + i, y + TOP + r] = (255, 255, 255, 255)
        if accent:
            mid, top = x + w // 2, y + (0 if accent[1] else 2)
            a, b = ((mid + 1, top), (mid, top + 1)) if accent[0] else ((mid - 1, top), (mid, top + 1))
            px[a] = px[b] = (255, 255, 255, 255)
        lines.append(f"char id={ord(ch)} x={x} y={y} width={w} height={CELL_H} xoffset=0 yoffset=0 xadvance={w + 1} page=0 chnl=15")
        x += w + 1
    im.save(OUT / "pixel.png")
    head = [f'info face="Bologna Pixel" size={LINE} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
            f"common lineHeight={LINE} base={TOP + 7} scaleW={im.size[0]} scaleH={im.size[1]} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
            'page id=0 file="pixel.png"', f"chars count={len(lines)}"]
    (OUT / "pixel.fnt").write_text("\n".join(head + lines) + "\n", encoding="utf-8", newline="\n")
    print(f"font: {len(lines)} glyphs, {im.size}")


if __name__ == "__main__":
    build()

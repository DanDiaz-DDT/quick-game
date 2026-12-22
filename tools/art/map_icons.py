"""Tiny pictures of the sights for the minimap. One map pixel is 12 game pixels. Feet on the last row."""
from PIL import Image

CELL_W, CELL_H = 18, 14
COLORS = {"#": "#1d1230", "b": "#b0583f", "o": "#cf8a4a", "r": "#a8503c", "m": "#f3e3dc", "p": "#e0a8a0", "d": "#5a2f2a", "g": "#58b094",
          "w": "#59d0ff", "s": "#c9bccb", "y": "#ffe08a", "t": "#d9a066", "n": "#7ee06a"}
CATHEDRAL = """
.......bb.......
.....bbbbbb.....
...bbbbbbbbbb...
bbbbbbb##bbbbbbb
bbbbbbbbbbbbbbbb
mpmpmpmpmpmpmpmp
mmmmmmmyymmmmmmm
mdddmmyyyymmdddm
mdddmmddddmmdddm"""
NEPTUNE = """
...g.g
..gg.g
...ggg
..ss..
wwwwww
ssssss"""
TOWERS = """
.tt.......
.tt.......
.tt.......
.tt.......
.tt...bb..
.tt...bb..
.tt..bb...
.tt..bb...
.tt..bb..."""
PALACE = """
r.r.rr.r.r
rrrryyrrrr
rrrrrrrrrr
rrrrrrrrrr
yrryrryrry"""
PORTICO = """
bbbbbbbb
bbbbbbbb
b.bb.bb.
b.bb.bb."""
PORTICO_LONG = """
oooooooooooooo
oooooooooooooo
o.oo.oo.oo.oo.
o.oo.oo.oo.oo."""
CAFE = """
n..mm..n
.mm..mm.
....mm.."""
# Order = map_icon number in the landmark scenes.
ICONS = [CATHEDRAL, NEPTUNE, TOWERS, PALACE, PORTICO, PORTICO_LONG, CAFE]


def strip():
    im = Image.new("RGBA", (CELL_W * len(ICONS), CELL_H), (0, 0, 0, 0))
    for i, art in enumerate(ICONS):
        rows = art.strip("\n").split("\n")
        left = i * CELL_W + (CELL_W - len(rows[0])) // 2
        for y, row in enumerate(rows):
            for x, key in enumerate(row):
                if key != ".":
                    h = COLORS[key]
                    im.putpixel((left + x, CELL_H - len(rows) + y), tuple(int(h[k:k + 2], 16) for k in (1, 3, 5)) + (255,))
    return im

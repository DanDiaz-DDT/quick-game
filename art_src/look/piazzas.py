"""Mock-ups of five backgrounds for the endless piazza. Run: python art_src/look/piazzas.py <folder>"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "art"))
import people as pe  # noqa: E402
import things as th  # noqa: E402
from pixel import C, INK, Pen, new, outline  # noqa: E402

W, H = 216, 468
WHITE = C("#ffffff")


def mix(a, b, k):
    return tuple(round(x + (y - x) * k) for x, y in zip(a[:3], b[:3])) + (255,)


def dark(c, k=.25):
    return mix(c, INK, k)


def light(c, k=.25):
    return mix(c, WHITE, k)


# ---------- materials ----------
def bricks(im, box, c, seed=1, k=.14):
    """Rows of small bricks with a few odd ones, only where the picture is already solid."""
    r, px = random.Random(seed), im.load()
    x0, y0, x1, y1 = box
    odd = {}
    for y in range(y0, y1 + 1):
        row = (y - y0) // 3
        for x in range(x0, x1 + 1):
            if not (0 <= x < im.width and 0 <= y < im.height) or px[x, y][3] == 0:
                continue
            col = (x + (row % 2) * 3) // 6
            tone = odd.setdefault((row, col), r.choice((0, 0, 0, .08, -.10, -.05)))
            v = light(c, tone) if tone > 0 else dark(c, -tone)
            if (y - y0) % 3 == 2:
                v = dark(c, k)
            px[x, y] = v


def rect(d, x0, y0, x1, y1, c):
    d.rectangle((x0, y0, x1, y1), fill=c)


def shutter_window(d, x, y, lit, shut="#4f7f6a", h=11):
    s = C(shut)
    rect(d, x - 1, y - 2, x + 11, y - 1, C("#d9b79c")); rect(d, x, y, x + 10, y + h, s); rect(d, x + 3, y, x + 7, y + h, C("#ffd978") if lit else C("#2b1c3f"))
    rect(d, x + 5, y, x + 5, y + h, dark(s, .3)); rect(d, x - 1, y + h + 1, x + 11, y + h + 1, C("#e6d2c2"))
    for i in range(1, h, 2):
        d.point([(x + 1, y + i), (x + 9, y + i)], fill=dark(s, .3))


def arcade(arches, wall, seed=1, upper=30, merlons=False, clock=False, lit=(0, 2), shut="#4f7f6a", roof="#b5523c"):
    """A Bologna portico: round arches on columns, warm light inside, windows above."""
    n, w = 32, arches * 32 + 8
    top = 10
    h = top + upper + 44
    im = new(w, h); d = ImageDraw.Draw(im); c = C(wall)
    rect(d, 2, top, w - 3, h - 1, c); bricks(im, (2, top, w - 3, h - 1), c, seed, .10); d = ImageDraw.Draw(im)
    if merlons:
        for x in range(2, w - 8, 9):
            rect(d, x, top - 7, x + 5, top, c); d.point([(x + 2, top - 7), (x + 3, top - 7)], fill=(0, 0, 0, 0)); rect(d, x + 5, top - 7, x + 5, top, dark(c))
    else:
        rect(d, 0, top - 4, w - 1, top + 1, C(roof)); rect(d, 0, top + 2, w - 1, top + 2, dark(C(roof), .4))
        for x in range(0, w, 4):
            rect(d, x, top - 4, x, top + 1, dark(C(roof)))
    rect(d, 2, top + upper, w - 3, top + upper + 1, light(c, .35)); rect(d, 2, top + upper + 2, w - 3, top + upper + 2, dark(c))
    base = h - 1
    for i in range(arches):
        x = 7 + i * n; y = top + upper + 6
        inner = new(26, base - y + 1); di = ImageDraw.Draw(inner)
        shape = Image.new("L", inner.size, 0); ds = ImageDraw.Draw(shape); ds.ellipse((0, 0, 25, 25), fill=255); ds.rectangle((0, 13, 25, base - y), fill=255)
        warm = i % 3 in lit
        for yy in range(base - y + 1):
            k = yy / (base - y)
            di.line((0, yy, 25, yy), fill=mix(C("#2a1a3c"), C("#a8642f") if warm else C("#4a3050"), k * (.85 if warm else .6)))
        if warm:
            rect(di, 11, 8, 14, 12, C("#ffe9a0")); rect(di, 12, 4, 12, 8, INK)
        rect(di, 8, 17, 17, base - y, C("#3a2140") if not warm else C("#6b3427")); rect(di, 12, 17, 12, base - y, C("#22132f"))
        im.paste(inner, (x, y), shape)
        d.arc((x - 1, y - 1, x + 26, y + 26), 180, 360, fill=light(c, .45)); d.arc((x - 2, y - 2, x + 27, y + 27), 190, 350, fill=light(c, .2))
        if upper >= 24:
            shutter_window(d, x + 7, top + 8, (i * 7 + seed) % 3 == 0, shut)
    for i in range(arches + 1):
        x = 2 + i * n; y = top + upper + 17
        rect(d, x, y, x + 4, base, C("#d8b59a")); rect(d, x, y, x, base, C("#f2d9c2")); rect(d, x + 4, y, x + 4, base, C("#97705f"))
        rect(d, x - 1, y - 2, x + 5, y, C("#f2d9c2")); rect(d, x - 1, base - 2, x + 5, base, C("#c49b83"))
    if clock:
        x = w // 2 - 12
        rect(d, x, 0, x + 24, top + 18, dark(c, .08)); rect(d, x - 1, 0, x + 25, 2, light(c, .3)); d.ellipse((x + 4, 5, x + 20, 21), fill=C("#fff3d0"), outline=INK); d.line((x + 12, 13, x + 12, 8), fill=INK); d.line((x + 12, 13, x + 16, 13), fill=INK)
    return outline(im)


def cathedral():
    """San Petronio: marble below, bare brick above, because it was never finished."""
    w, h = 176, 132
    im = new(w, h); d = ImageDraw.Draw(im); b = C("#a5603f"); split = 82
    d.polygon([(2, 50), (30, 44), (30, 36), (56, 28), (56, 16), (88, 2), (119, 16), (119, 28), (145, 36), (145, 44), (173, 50), (173, h - 1), (2, h - 1)], fill=b)
    bricks(im, (2, 0, 173, split), b, 5, .16); d = ImageDraw.Draw(im); r = random.Random(3)
    for x in (30, 56, 119, 145):
        rect(d, x - 2, 30 if x in (56, 119) else 46, x + 1, split, dark(b, .16)); rect(d, x - 2, 30 if x in (56, 119) else 46, x - 2, split, light(b, .15))
    for _ in range(46):   # The holes that were meant to hold the marble.
        x, y = r.randrange(8, 168), r.randrange(24, split - 4)
        if im.getpixel((x, y))[3] and im.getpixel((x, max(y - 5, 0)))[3]:
            rect(d, x, y, x, y + 1, dark(b, .45))
    d.ellipse((78, 28, 98, 48), fill=dark(b, .3)); d.ellipse((80, 30, 96, 46), fill=C("#35244a")); d.line((88, 30, 88, 46), fill=dark(b, .1)); d.line((80, 38, 96, 38), fill=dark(b, .1))
    # Marble: white and pink fields with frames.
    rect(d, 2, split, 173, h - 1, C("#e9dcd8"))
    for x in range(2, 172, 10):
        for y in range(split + 5, h - 10, 11):
            rect(d, x + 2, y, x + 8, y + 7, C("#dba9a2") if (x // 10 + y // 11) % 2 else C("#f7efea"))
    rect(d, 2, split, 173, split + 2, WHITE); rect(d, 2, split + 3, 173, split + 3, C("#b39aa4")); rect(d, 0, h - 7, 175, h - 4, C("#cdbcc0")); rect(d, 0, h - 4, 175, h - 1, C("#f4ecea"))
    for x in (2, 54, 118, 170):
        rect(d, x, split, x + 3, h - 5, C("#f7efea")); rect(d, x + 3, split, x + 3, h - 5, C("#b39aa4"))
    for cx, dw, dh in ((29, 10, 28), (88, 14, 38), (146, 10, 28)):
        y = h - 5 - dh
        d.polygon([(cx - dw - 5, y + 8), (cx, y - 9), (cx + dw + 5, y + 8)], fill=C("#f7efea")); d.line((cx - dw - 5, y + 8, cx, y - 9), fill=C("#b39aa4")); d.line((cx + dw + 5, y + 8, cx, y - 9), fill=C("#b39aa4"))
        for s, c in ((4, "#c99a94"), (2, "#f7efea"), (0, "#4a2c33")):
            d.ellipse((cx - dw - s, y - s, cx + dw + s, y + 2 * dw + s), fill=C(c)); rect(d, cx - dw - s, y + dw, cx + dw + s, h - 5, C(c))
        rect(d, cx - dw + 2, y + dw, cx - 1, h - 5, C("#7a4a2c")); rect(d, cx + 1, y + dw, cx + dw - 2, h - 5, C("#7a4a2c"))
        d.ellipse((cx - dw + 3, y + 2, cx + dw - 3, y + dw + 2), fill=C("#c9803f")); rect(d, cx - 1, y + 5, cx + 1, y + dw, C("#ffe0a0"))
    return outline(im)


def neptune(snow=False):
    """The real one: a square marble base with a bronze giant, and water from every corner."""
    p = Pen(92, 104); s, s2, s3, w, b, b2, b3 = C("#d2c8d6"), C("#a095b2"), C("#776b8f"), C("#4fb4d8"), C("#5b8f78"), C("#3f6a5a"), C("#8cc4a4")
    if snow:
        w = C("#9fdcf0")
    p.R(2, 88, 89, 101, s3); p.R(0, 84, 91, 90, s2); p.R(4, 78, 87, 86, s); p.R(6, 80, 85, 84, w); p.R(10, 81, 36, 81, light(w, .5)); p.R(52, 83, 74, 83, light(w, .5)); p.R(2, 92, 89, 92, s2)
    p.R(26, 52, 65, 82, s); p.R(26, 52, 28, 82, WHITE); p.R(61, 52, 65, 82, s2); p.R(22, 48, 69, 52, s2); p.R(22, 48, 69, 49, WHITE); p.R(22, 72, 69, 76, s2); p.R(22, 72, 69, 73, WHITE)
    p.RR(38, 56, 53, 68, 2, C("#c98a7a")); p.R(41, 59, 50, 65, C("#f0d6b0")); p.R(45, 58, 46, 66, C("#c98a7a"))
    for x in (17, 68):   # Bronze sea creatures on the corners.
        p.E(x, 62, x + 7, 69, b); p.R(x + 1, 68, x + 6, 78, b); p.R(x + 1, 68, x + 1, 78, b3); p.R(x + 2, 65, x + 2, 65, INK); p.R(x + 5, 65, x + 5, 65, INK)
    for x, y in ((14, 70), (77, 70), (33, 76), (57, 76)):
        p.R(x, y, x, 81, C("#d6f4ff")); p.R(x + 1, y + 2, x + 1, 82, C("#9fdcf0"))
    p.R(36, 45, 55, 48, b2)
    p.R(40, 32, 44, 45, b); p.R(48, 31, 52, 45, b); p.R(44, 33, 44, 45, b2); p.R(52, 32, 52, 45, b2); p.R(38, 29, 53, 34, b2)
    p.P([(37, 15), (55, 15), (53, 31), (39, 31)], b); p.R(39, 16, 41, 26, b3); p.R(46, 17, 46, 29, b2); p.R(41, 22, 51, 22, b2)
    p.RR(42, 3, 51, 13, 2, b); p.R(42, 9, 51, 15, b2); p.R(43, 2, 50, 4, b2); p.R(44, 7, 44, 7, INK); p.R(49, 7, 49, 7, INK); p.R(43, 5, 43, 8, b3)
    p.L(37, 17, 28, 24, b, 4); p.L(28, 24, 23, 18, b, 3); p.R(20, 15, 25, 18, b3)   # The famous calming hand.
    p.L(55, 17, 62, 25, b, 4); p.R(62, 2, 63, 47, C("#a9d8bc")); p.R(58, 2, 58, 9, C("#a9d8bc")); p.R(67, 2, 67, 9, C("#a9d8bc")); p.R(58, 9, 67, 10, C("#a9d8bc")); p.R(60, 24, 65, 27, b3)
    if snow:
        for x0, x1, y in ((4, 87, 77), (22, 69, 47), (43, 50, 1), (38, 41, 14), (50, 55, 14)):
            p.R(x0, y, x1, y + 1, WHITE)
    return outline(p.im)


def tower(h, w, lean, seed, color="#b06a45", windows=5):
    im = new(w + abs(lean) + 14, h + 8); c = C(color); ox = 7 + (abs(lean) if lean < 0 else 0)
    flat = new(w, h); d = ImageDraw.Draw(flat); rect(d, 0, 0, w - 1, h - 1, c); bricks(flat, (0, 0, w - 1, h - 1), c, seed, .13); d = ImageDraw.Draw(flat)
    for x in range(4):
        for y in range(h):
            flat.putpixel((w - 1 - x, y), dark(flat.getpixel((w - 1 - x, y)), .30 - x * .06))
    rect(d, 0, 0, 1, h - 1, light(c, .18))
    for i in range(windows):
        y = 14 + i * (h - 34) // max(windows, 1); rect(d, w // 2 - 1, y, w // 2 + 1, y + 5, INK); rect(d, w // 2 - 2, y - 1, w // 2 + 2, y - 1, light(c, .3))
    rect(d, w // 2 - 4, h - 13, w // 2 + 4, h - 1, C("#3a2030")); rect(d, w // 2 - 5, h - 14, w // 2 + 5, h - 14, C("#e0c3ad"))
    for y in range(h):
        im.paste(flat.crop((0, y, w, y + 1)), (ox + round(lean * (h - y) / h), y + 7))
    d = ImageDraw.Draw(im); x = ox + lean
    rect(d, x - 2, 6, x + w + 1, 10, dark(c, .12)); rect(d, x - 2, 6, x + w + 1, 6, light(c, .3))
    for i in range(0, w + 3, 5):
        rect(d, x - 2 + i, 2, x + i, 6, c)
    if h > 120:   # Asinelli has a smaller top part.
        rect(d, x + 5, 0, x + w - 6, 6, dark(c, .1)); rect(d, x + 4, 0, x + w - 5, 0, light(c, .3))
    return outline(im)


def cypress(h=50):
    p = Pen(16, h + 4); g, g2, g3 = C("#2f6a4a"), C("#214d3c"), C("#4f9460")
    p.R(7, h - 4, 8, h + 2, C("#5a3a2c")); r = random.Random(h)
    for y in range(h - 2):
        k = math.sin(min(y / (h * .72), 1) * math.pi * .5) * 7 if y < h * .8 else 7 - (y - h * .8) / (h * .2) * 3
        k = max(k, 1); a, b = round(8 - k), round(7 + k); p.R(a, y, b, y, g); p.R(b - max(1, round(k * .5)), y, b, y, g2)
        if y % 2 == 0 and k > 2:
            x = r.randrange(a, a + max(2, round(k))); p.R(x, y, x + 1, y, g3)
    return outline(p.im)


def seven_churches():
    """Santo Stefano: the round church with its brick stars, next to the plain one."""
    w, h = 172, 96
    im = new(w, h); d = ImageDraw.Draw(im); b, cr, roof = C("#b5714a"), C("#ecd9b0"), C("#c06a48")
    d.polygon([(2, 34), (36, 12), (70, 34), (70, h - 1), (2, h - 1)], fill=C("#c08258")); bricks(im, (2, 10, 70, h - 1), C("#c08258"), 8, .12); d = ImageDraw.Draw(im)
    d.line((1, 34, 36, 11), fill=roof, width=4); d.line((36, 11, 71, 34), fill=roof, width=4)
    d.ellipse((28, 30, 44, 46), fill=cr); d.ellipse((30, 32, 42, 44), fill=C("#3a2645")); d.line((36, 32, 36, 44), fill=cr); d.line((30, 38, 42, 38), fill=cr)
    d.ellipse((26, 60, 46, 80), fill=cr); rect(d, 26, 70, 46, h - 1, cr); d.ellipse((29, 63, 43, 77), fill=C("#4a2c33")); rect(d, 29, 70, 43, h - 1, C("#6b4028")); rect(d, 36, 70, 36, h - 1, INK)
    for x in (10, 56):
        rect(d, x, 50, x + 5, 64, C("#3a2645")); rect(d, x - 1, 49, x + 6, 49, cr)
    # The octagon: three visible sides.
    for i, (x0, x1, k) in enumerate(((72, 95, .10), (96, 141, 0), (142, 165, .22))):
        c = dark(b, k); rect(d, x0, 40, x1, h - 1, c); bricks(im, (x0, 40, x1, h - 1), c, 20 + i, .12); d = ImageDraw.Draw(im)
        for y in range(48, 60, 6):   # Rows of stars and diamonds in coloured stone.
            for x in range(x0 + 4, x1 - 2, 7):
                d.point([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], fill=dark(cr, k)); d.point((x, y), fill=C("#4b3a5c"))
        rect(d, x0, 43, x1, 43, dark(cr, k)); rect(d, x0, 63, x1, 64, dark(cr, k))
        step = (x1 - x0 + 1) // (2 if i == 1 else 1)
        for x in range(x0, x1 - 6, step):
            m = x + step // 2; d.ellipse((m - 7, 69, m + 7, 83), fill=dark(cr, k)); rect(d, m - 7, 76, m + 7, h - 1, dark(cr, k)); d.ellipse((m - 5, 71, m + 5, 81), fill=C("#3a2645")); rect(d, m - 5, 76, m + 5, h - 1, C("#3a2645"))
        rect(d, x0, 40, x0, h - 1, light(c, .2))
    d.polygon([(70, 41), (94, 22), (143, 22), (167, 41)], fill=roof); d.polygon([(94, 22), (143, 22), (141, 41), (96, 41)], fill=light(roof, .12))
    for x in range(74, 166, 4):
        d.line((x, 40, 118 + (x - 118) * .56, 23), fill=dark(roof, .14))
    rect(d, 104, 8, 132, 22, b); bricks(im, (104, 8, 132, 22), b, 30, .12); d = ImageDraw.Draw(im); d.polygon([(101, 9), (118, 0), (135, 9)], fill=roof)
    for x in (108, 116, 124):
        rect(d, x, 12, x + 3, 19, C("#3a2645"))
    return outline(im)


def canal():
    """The hidden canal: tall painted houses straight on the water, with washing out to dry."""
    w, h = 204, 176
    im = new(w, h); d = ImageDraw.Draw(im); water_y = 96
    x = 2
    for i, (ww, top, wall, shut) in enumerate(((46, 16, "#d9824a", "#3f7a62"), (38, 4, "#e6b45c", "#8a4a34"), (44, 22, "#c85f4c", "#4a7f8a"), (34, 10, "#eac9a0", "#3f7a62"), (38, 20, "#d77a68", "#5a5f8a"))):
        c = C(wall); rect(d, x, top, x + ww - 1, water_y + 6, c); r = random.Random(i)
        for _ in range(26):
            a, y = r.randrange(x, x + ww - 4), r.randrange(top + 6, water_y); rect(d, a, y, a + r.randrange(1, 4), y, r.choice((light(c, .14), dark(c, .10))))
        rect(d, x, water_y - 6, x + ww - 1, water_y + 6, dark(c, .28)); rect(d, x + ww - 2, top, x + ww - 1, water_y + 6, dark(c, .2))
        rect(d, x - 1, top - 5, x + ww, top, C("#b5523c")); rect(d, x - 1, top + 1, x + ww, top + 1, dark(C("#b5523c"), .4))
        for a in range(x, x + ww, 4):
            rect(d, a, top - 5, a, top, dark(C("#b5523c")))
        for row, y in enumerate(range(top + 9, water_y - 18, 22)):
            for col in range(2):
                shutter_window(d, x + 5 + col * (ww - 21), y, (row + col + i) % 3 == 0, shut, 10)
                if (row * 2 + col + i) % 4 == 1:
                    rect(d, x + 3 + col * (ww - 21), y + 11, x + 17 + col * (ww - 21), y + 13, C("#7a4a2c"))
                    for a in range(0, 14, 3):
                        rect(d, x + 4 + a + col * (ww - 21), y + 9, x + 5 + a + col * (ww - 21), y + 11, C("#e8506a") if a % 2 else C("#5fae5c"))
        x += ww
    base, mirror = C("#2f7f88"), im.copy().load()
    for y in range(water_y + 7, h - 12):   # The houses again, upside down and rippling.
        up = max(2 * water_y + 8 - y, 30); shift = round(1.6 * math.sin(y * .9)); fade = .46 - (y - water_y) / 260
        for a in range(2, 202):
            im.putpixel((a, y), mix(base, mirror[min(max(a + shift, 3), 200), up], fade))
    d = ImageDraw.Draw(im)
    r = random.Random(9)
    for _ in range(46):
        a, y = r.randrange(4, 190), r.randrange(water_y + 10, h - 15); d.line((a, y, a + r.randrange(2, 9), y), fill=C("#8fdcd6") if r.random() < .4 else C("#27666f"))
    rect(d, 0, h - 14, w - 1, h - 9, C("#e0c8b0")); rect(d, 0, h - 9, w - 1, h - 1, C("#8f5a48")); bricks(im, (0, h - 9, w - 1, h - 1), C("#9a6450"), 4, .16); d = ImageDraw.Draw(im)
    for a in range(4, w, 12):
        rect(d, a, h - 26, a, h - 14, INK)
    rect(d, 0, h - 27, w - 1, h - 26, INK); rect(d, 0, h - 21, w - 1, h - 21, INK)
    d.line((48, 44, 92, 50, 134, 44), fill=INK)
    for a, c in ((56, "#ffffff"), (67, "#59d0ff"), (78, "#ff5d7a"), (97, "#ffe08a"), (108, "#ffffff"), (119, "#8fcf6a")):
        y = 45 + round(4 * math.sin((a - 48) / 86 * math.pi)); rect(d, a, y, a + 7, y + 9, C(c)); rect(d, a + 6, y, a + 7, y + 9, dark(C(c), .15)); rect(d, a + 2, y + 9, a + 4, y + 9, dark(C(c), .15))
    return outline(im)


def bridge():
    p = Pen(58, 40); s, s2, b = C("#e0c8b0"), C("#b59880"), C("#a8644c")
    p.R(0, 0, 57, 39, b); bricks(p.im, (0, 0, 57, 39), b, 6, .14); p.d = ImageDraw.Draw(p.im)
    for x in (0, 50):
        p.R(x, 0, x + 7, 39, s); p.R(x + 6, 0, x + 7, 39, s2)
        for y in range(3, 39, 8):
            p.R(x, y, x + 7, y, s2)
    return p.im


def san_luca():
    """The sanctuary on the hill: a big round church with two curved wings."""
    w, h = 184, 124
    im = new(w, h); d = ImageDraw.Draw(im); o, cr, dome = C("#d5744a"), C("#f3dcb8"), C("#b9705a")
    rect(d, 40, 50, 143, h - 2, o)
    for x in range(40, 144):   # Round the wall with light.
        k = abs(x - 82) / 62
        for y in range(50, h - 1):
            im.putpixel((x, y), dark(o, min(k * k * .42, .42)) if x > 82 else mix(o, C("#ffb070"), .25 - k * .3 if k < .8 else 0))
    d = ImageDraw.Draw(im)
    rect(d, 38, 47, 145, 51, cr); rect(d, 38, 52, 145, 52, dark(o, .3)); rect(d, 40, 78, 143, 79, cr)
    for x in range(50, 140, 15):
        d.ellipse((x, 57, x + 8, 65), fill=C("#5a2f45")); rect(d, x, 61, x + 8, 72, C("#5a2f45")); rect(d, x + 3, 60, x + 5, 72, C("#ffd978") if x % 2 else C("#7a4a5c")); rect(d, x - 1, 73, x + 9, 73, cr)
    # Drum, dome and lantern.
    rect(d, 62, 32, 121, 47, C("#e08a5c")); rect(d, 60, 30, 123, 33, cr)
    for x in range(67, 120, 11):
        rect(d, x, 36, x + 4, 45, C("#5a2f45"))
    d.pieslice((60, 6, 123, 56), 180, 360, fill=dome); d.pieslice((62, 8, 96, 54), 180, 270, fill=light(dome, .16))
    for k in (-.55, 0, .55):   # Ribs that follow the dome.
        for y in range(8, 30):
            x = 91 + round(k * 31 * math.sqrt(max(0, 1 - ((31 - y) / 25) ** 2))); d.point((x, y), fill=dark(dome, .22))
    rect(d, 87, 0, 96, 9, cr); rect(d, 89, 3, 91, 8, C("#5a2f45")); rect(d, 93, 3, 94, 8, C("#5a2f45"))
    # Curved wings and the porch.
    for x0, s in ((2, 1), (140, -1)):
        for x in range(42):
            y = 74 + round((x if s > 0 else 41 - x) * .16); rect(d, x0 + x, y, x0 + x, h - 1, C("#dd8054")); rect(d, x0 + x, y - 3, x0 + x, y, cr)
        for i in range(3):
            x = x0 + 3 + i * 13; d.ellipse((x, 86, x + 9, 95), fill=C("#5a2f45")); rect(d, x, 91, x + 9, h - 2, C("#5a2f45")); d.arc((x - 1, 85, x + 10, 96), 180, 360, fill=cr); rect(d, x + 4, 94, x + 5, 98, C("#ffd978"))
    rect(d, 62, 82, 121, h - 1, C("#e9945f")); d.polygon([(59, 83), (91, 66), (124, 83)], fill=cr); d.polygon([(66, 81), (91, 69), (117, 81)], fill=o)
    for i in range(3):
        x = 66 + i * 18; d.ellipse((x, 90, x + 14, 104), fill=C("#5a2f45")); rect(d, x, 97, x + 14, h - 2, C("#5a2f45")); d.arc((x - 1, 89, x + 15, 105), 180, 360, fill=cr); rect(d, x + 6, 97, x + 8, 101, C("#ffd978"))
    rect(d, 0, h - 3, w - 1, h - 1, C("#e0c8b0"))
    return outline(im)


def bush(seed):
    p = Pen(30, 22); r = random.Random(seed); g = [C("#3f7a48"), C("#55954f"), C("#7ab45c")]
    for i, c in enumerate(g):
        for _ in range(7 - i):
            x, y = r.randrange(1, 18 - i), r.randrange(1 + 0, 11 - i * 2); p.E(x, y, x + 10 - i * 2, y + 9 - i * 2, c)
    for _ in range(6):
        x, y = r.randrange(5, 24), r.randrange(4, 14); p.R(x, y, x + 1, y + 1, C("#ffb0c8"))
    return outline(p.im)


def fir(h=112):
    """The big red fir that really stands next to Neptune in December."""
    w = 72; p = Pen(w, h + 10); g, g2, g3 = C("#2c6b56"), C("#1d4a45"), C("#4f9c74"); r = random.Random(2)
    p.R(32, h - 6, 39, h + 7, C("#6b4028")); p.R(24, h + 3, 47, h + 9, C("#c8433f")); p.R(24, h + 3, 47, h + 4, WHITE)
    for i in range(6):
        y0, y1 = 8 + i * 14, 8 + i * 14 + 26; half = 9 + i * 5
        p.P([(36, y0), (36 + half, y1), (36 - half, y1)], g2 if i % 2 else dark(g, .1)); p.P([(36, y0), (36 + half - 5, y1 - 2), (36 - half, y1 - 2)], g)
        for x in range(36 - half + 1, 36 + half - 2, 5):
            p.P([(x, y1 - 3), (x + 4, y1 - 3), (x + 2, y1 + 3)], g); p.R(x, y1 - 4, x + 3, y1 - 4, WHITE)
        p.L(36 - half + 5, y1 - 7, 36 + half - 8, y1 - 12, C("#ffe08a"))
    for _ in range(60):
        y = r.randrange(18, h - 8); half = 4 + (y - 8) * .34; x = round(36 + r.uniform(-half, half) * .8); c = C(r.choice(("#ffe08a", "#ff5d7a", "#59d0ff", "#ffffff")))
        p.R(x, y, x + 1, y + 1, c)
    p.P([(36, 0), (39, 6), (45, 7), (40, 11), (42, 17), (36, 13), (30, 17), (32, 11), (27, 7), (33, 6)], C("#ffe08a"))
    return outline(p.im)


def stall(c, goods):
    p = Pen(54, 44); wd = C("#8a5a3a"); c = C(c)
    p.R(3, 10, 5, 42, dark(wd)); p.R(48, 10, 50, 42, dark(wd)); p.R(6, 14, 47, 28, C("#5a3428")); p.R(9, 17, 44, 26, C("#ffc878")); p.R(2, 28, 51, 42, wd)
    for x in range(2, 52, 6):
        p.R(x, 30, x, 42, dark(wd))
    for i, x in enumerate(range(8, 46, 6)):
        p.E(x, 23, x + 4, 28, C(goods[i % len(goods)]))
    for i in range(9):
        p.R(i * 6, 3, i * 6 + 5, 13, c if i % 2 else WHITE); p.E(i * 6, 10, i * 6 + 5, 15, c if i % 2 else WHITE)
    p.R(0, 0, 53, 3, WHITE); p.R(4, 4, 20, 4, WHITE)
    return outline(p.im)


def lights(w, sag=12):
    im = new(w, sag + 14); d = ImageDraw.Draw(im); cols = ("#ffe08a", "#ff5d7a", "#59d0ff", "#8fcf6a")
    for x in range(w):
        y = round(sag * 4 * (x / w) * (1 - x / w)); d.point((x, y), fill=C("#3b2d52"))
        if x % 9 == 4:
            rect(d, x - 1, y + 1, x + 1, y + 3, C(cols[x // 9 % 4])); d.point((x, y + 1), fill=WHITE)
    return im


# ---------- floors: each picture repeats without a seam ----------
def wrap(im, piece, x, y):
    for a in (x, x - im.width):
        for b in (y, y - im.height):
            im.alpha_composite(piece, (max(a, 0), max(b, 0)), (max(-a, 0), max(-b, 0))) if a > -piece.width and b > -piece.height and a < im.width and b < im.height else None


def slabs(base, tones, band, seam, sw=28, sh=16, w=112, h=128, seed=1):
    im = new(w, h, C(seam)); r = random.Random(seed)
    for j in range(h // sh):
        for i in range(w // sw):
            c = C(r.choice(tones)); s = new(sw - 1, sh - 1, c); d = ImageDraw.Draw(s); rect(d, 0, 0, sw - 2, 0, light(c, .10)); rect(d, 0, sh - 2, sw - 2, sh - 2, dark(c, .10))
            for _ in range(7):
                d.point((r.randrange(sw - 1), r.randrange(1, sh - 2)), fill=r.choice((light(c, .14), dark(c, .14))))
            if r.random() < .16:
                x = r.randrange(4, sw - 8); d.line((x, 1, x + 3, 5, x + 2, 9), fill=dark(c, .2))
            wrap(im, s, i * sw + (sw // 2 if j % 2 else 0), j * sh)
    if band:
        d = ImageDraw.Draw(im); b = C(band)
        for y in (0,):
            rect(d, 0, y, w - 1, y + 7, b); rect(d, 0, y + 7, w - 1, y + 7, C(seam)); rect(d, 0, y, w - 1, y, light(b, .2))
        rect(d, 0, 0, 7, h - 1, b); rect(d, 7, 8, 7, h - 1, C(seam)); rect(d, 0, 8, 0, h - 1, light(b, .2))
        for k in range(24, max(w, h), 28):
            rect(d, k, 0, k, 7, dark(b, .25)); rect(d, 0, k, 7, k, dark(b, .25))
        rect(d, 0, 0, 7, 7, light(b, .15)); d.polygon([(3, 1), (6, 4), (3, 7), (0, 4)], fill=C("#b0616a"))
    return im


def pebbles():
    w, h = 128, 128; im = new(w, h, C("#69575f")); r = random.Random(7); tones = ("#7f6d70", "#867474", "#79676b", "#8b7977", "#816b68")
    for j in range(h // 4):
        for i in range(16):
            c = C(r.choice(tones)); s = new(7, 3); d = ImageDraw.Draw(s); a = r.randrange(2)
            rect(d, a, 1, 6, 1, c); rect(d, a + 1, 0, 5, 2, c); d.point([(a + 1, 0), (a + 2, 0)], fill=light(c, .10)); wrap(im, s, i * 8 + (4 if j % 2 else 0), j * 4)
    for y in range(h):   # Two pale walking paths crossing the pebbles.
        for off, sgn in ((20, 1), (20, -1)):
            for k in range(15):
                x = (off + sgn * y + k) % w; edge = k in (0, 14); joint = (y % 16) in (0,)
                im.putpixel((x, y), C("#8a7378") if edge or joint else C("#cdb6a4") if (y // 16 + (sgn > 0)) % 2 else C("#c2a998"))
    return im


def herringbone():
    w, h = 96, 96; im = new(w, h, C("#6b3f40")); r = random.Random(4); tones = ("#94584c", "#9b5f50", "#8c5148", "#a16755")
    for j in range(-2, 14):
        for i in range(-2, 14):
            x, y = i * 8, j * 8; k = (i - j) % 4
            c = C(r.choice(tones)) if 0 <= i < 12 and 0 <= j < 12 else None
            if c is None:
                continue
            if k in (0, 1):
                rect(ImageDraw.Draw(im), x + (1 if k == 0 else 0), y + 1, x + 7, y + 7, C(tones[(j * 5 + (i - k) * 3) % 4])); rect(ImageDraw.Draw(im), x + (1 if k == 0 else 0), y + 1, x + 7, y + 1, light(C(tones[(j * 5 + (i - k) * 3) % 4]), .12))
            else:
                t = (i * 7 + (j - (k == 2)) * 3) % 4; rect(ImageDraw.Draw(im), x + 1, y + (1 if k == 3 else 0), x + 7, y + 7, C(tones[t])); rect(ImageDraw.Draw(im), x + 1, y + (1 if k == 3 else 0), x + 1, y + 7, light(C(tones[t]), .12))
    return im


def meadow():
    w, h = 128, 128; im = new(w, h, C("#5f8f4e")); r = random.Random(12)
    for _ in range(26):
        s = new(34, 18); ImageDraw.Draw(s).ellipse((0, 0, r.randrange(16, 33), r.randrange(8, 17)), fill=C(r.choice(("#679853", "#578648", "#6c9c55")))); wrap(im, s, r.randrange(w), r.randrange(h))
    for _ in range(150):
        s = new(5, 5); d = ImageDraw.Draw(s); c = C(r.choice(("#7fb060", "#4a7a42", "#4a7a42"))); d.line((0, 1, 1, 4), fill=c); d.line((4, 0, 2, 4), fill=c); wrap(im, s, r.randrange(w), r.randrange(h))
    for _ in range(20):
        s = new(3, 3); d = ImageDraw.Draw(s); c = C(r.choice(("#fff3d0", "#ff9ab5", "#ffd65c"))); d.point([(1, 0), (0, 1), (2, 1), (1, 2)], fill=c); d.point((1, 1), fill=C("#e08a3c")); wrap(im, s, r.randrange(w), r.randrange(h))
    for _ in range(16):
        s = new(4, 3); d = ImageDraw.Draw(s); c = C(r.choice(("#d9824a", "#c85f3c"))); rect(d, 0, 1, 2, 1, c); d.point([(1, 0), (3, 2)], fill=c); wrap(im, s, r.randrange(w), r.randrange(h))
    return im


def path_tile():
    """Terracotta way that climbs to San Luca."""
    im = new(64, 24, C("#8f5444"))
    d = ImageDraw.Draw(im)
    for j in range(3):
        for i in range(-1, 5):
            c = C(("#c98a66", "#bd7c5a", "#d29a74")[(i * 2 + j) % 3]); x = i * 16 + (8 if j % 2 else 0); rect(d, x, j * 8, x + 14, j * 8 + 6, c); rect(d, x, j * 8, x + 14, j * 8, light(c, .15))
    return im


def snow_floor():
    """Fresh snow; here and there the stones of the piazza look through."""
    stone = slabs("", ("#7484b4", "#7c8cba", "#6f7fae"), None, "#6272a4", seed=5); w, h = stone.size; im = new(w, h); r = random.Random(6)
    waves = [(r.randrange(1, 4), r.randrange(1, 4), r.uniform(0, 6.3), r.choice((1, -1))) for _ in range(6)]
    for y in range(h):
        for x in range(w):
            v = sum(math.sin(2 * math.pi * (a * x / w + s * b * y / h) + f) for a, b, f, s in waves) / 6 + r.uniform(-.03, .03)
            px = stone.getpixel((x, y))
            im.putpixel((x, y), mix(px, C("#b4c4e6"), .25) if v < -.46 else C("#a9bae0") if v < -.38 else C("#b7c7e8") if v < .22 else C("#c3d1ee"))
    for i in range(9):   # Somebody walked here.
        s = new(3, 4); rect(ImageDraw.Draw(s), 0, 0, 1, 2, C("#94a5d0")); wrap(im, s, (8 + i * 12 + (i % 2) * 2) % w, (20 + i * 10) % h)
    for _ in range(24):
        im.putpixel((r.randrange(w), r.randrange(h)), WHITE)
    return im


# ---------- scenes ----------
class Scene:
    def __init__(self, floor, shade="#1d1230"):
        self.im = new(W, H); self.things = []; self.shade = shade
        for y in range(-40, H, floor.height):
            for x in range(-30, W, floor.width):
                self.im.alpha_composite(floor, (max(x, 0), max(y, 0)), (max(-x, 0), max(-y, 0)))

    def paste(self, im, x, y):
        if x < W and y < H and x > -im.width and y > -im.height:
            self.im.alpha_composite(im, (max(x, 0), max(y, 0)), (max(-x, 0), max(-y, 0)))

    def add(self, im, cx, foot, shadow=True):
        """cx = middle, foot = where it touches the ground."""
        self.things.append((foot, im, cx, shadow)); return self

    def glow(self, cx, cy, r, color):
        self.paste(th.glow(r, color), cx - r, cy - r); return self

    def actors(self, spots):
        for kind, cx, foot in spots:
            im = pe.person(pe.LEO, 0) if kind == "leo" else pe.person(pe.MATI, 0) if kind == "mati" else th.food(kind, 0, 2 if kind == "giant" else 1)
            self.add(im, cx, foot)
        return self

    def done(self):
        for foot, im, cx, shadow in sorted(self.things, key=lambda t: t[0]):
            if shadow:
                w = im.width; s = new(w + 16, 20); d = ImageDraw.Draw(s); c = C(self.shade, 105)
                if w > 60:
                    d.polygon([(2, 0), (w - 2, 0), (w + 8, 13), (8, 13)], fill=c)
                else:
                    d.ellipse((w * .12, 2, w * .88, 9), fill=c)
                self.paste(s, cx - w // 2, foot - 5)
            self.paste(im, cx - im.width // 2, foot - im.height + 1)
        return self.im


CROWD = [("leo", 108, 330), ("mati", 74, 352), ("tortellino", 40, 296), ("spinach", 176, 306), ("mortadella", 160, 366), ("tortellino", 58, 404), ("giant", 188, 404), ("spinach", 110, 408), ("tortellino", 22, 362)]


STONE = ("#7d5a70", "#875f74", "#74536b", "#80566a")


def maggiore(crowd=None):
    s = Scene(slabs("", STONE, "#a88c9c", "#5a3f58"))
    s.glow(26, 262, 48, "#ffc45c").glow(190, 262, 48, "#ffc45c").glow(108, 330, 60, "#ffc45c")
    s.add(cathedral(), 112, 142).add(neptune(), 104, 268).add(th.lamp(), 26, 264).add(th.lamp(), 190, 264)
    s.add(arcade(4, "#b0583f", 3, 26, merlons=True), 34, 494).add(tower(156, 24, 3, 4), 158, 556).add(tower(96, 26, -9, 8, "#a55f3e", 3), 196, 540)
    if crowd is None:
        return s.actors(CROWD).done()
    for im, x, y in crowd:
        s.add(im, x, y)
    return s.actors(CROWD[:2]).done()


def stefano():
    s = Scene(pebbles(), "#3a2140")
    s.glow(108, 330, 70, "#ffe0a0").glow(40, 200, 50, "#ffb45c")
    s.add(seven_churches(), 104, 128).add(cypress(56), 14, 136).add(cypress(44), 200, 134).add(cypress(50), 210, 216)
    s.add(th.table(), 46, 232).add(th.table(), 176, 246).add(th.plant(), 16, 236).add(th.plant(), 76, 236).add(arcade(4, "#c97a4c", 6, 28, shut="#7a4a3c"), 160, 492).add(cypress(48), 20, 470)
    return s.actors([(k, x, y - 4) for k, x, y in CROWD]).done()


def water():
    s = Scene(herringbone(), "#2a1838")
    s.glow(108, 330, 64, "#ffe0a0")
    s.add(canal(), 106, 196).add(th.plant(), 18, 226).add(th.table(), 172, 252).add(th.plant(), 200, 230).add(th.lamp(), 52, 254)
    s.add(arcade(5, "#e0a050", 9, 30, shut="#3f7a62"), 90, 496)
    return s.actors(CROWD).done()


def hill():
    s = Scene(meadow(), "#1f3a2c"); t = path_tile()
    for y in range(130, H, 24):
        off = round(18 * math.sin(y / 70)); piece = t.copy(); edge = ImageDraw.Draw(piece); r = random.Random(y)
        for yy in range(24):
            edge.line((0, yy, r.randrange(1, 4), yy), fill=(0, 0, 0, 0)); edge.line((63 - r.randrange(1, 4), yy, 63, yy), fill=(0, 0, 0, 0))
        for yy in range(24):
            s.paste(piece.crop((0, yy, 64, yy + 1)), 76 + round(18 * math.sin((y + yy) / 70)), y + yy)
    s.glow(108, 330, 64, "#ffd08a")
    s.add(san_luca(), 108, 138).add(cypress(54), 10, 172).add(cypress(46), 206, 168).add(bush(1), 34, 214).add(bush(2), 184, 236).add(cypress(50), 24, 276).add(bush(3), 198, 330)
    s.add(arcade(4, "#d5744a", 4, 10, lit=(0, 1, 2)), 24, 480).add(bush(5), 128, 460)
    return s.actors(CROWD).done()


def christmas():
    s = Scene(snow_floor(), "#26305c")
    s.glow(66, 120, 70, "#ffd978").glow(108, 330, 64, "#ffd978").glow(40, 236, 40, "#ffb45c").glow(178, 250, 40, "#ffb45c")
    s.add(neptune(True), 158, 156).add(fir(), 62, 160).add(stall("#c8433f", ("#ff5d7a", "#ffe08a", "#8fcf6a")), 36, 246).add(stall("#3f8a62", ("#c9803f", "#fff0d0", "#ff9ab5")), 180, 256).add(th.lamp(), 108, 240)
    s.add(arcade(5, "#a8503f", 7, 28), 100, 496)
    s.actors(CROWD); im = s.done()
    for x, y, w in ((-20, 6, 140), (118, 10, 120), (-6, 262, 116), (108, 262, 116)):
        s.paste(lights(w), x, y)
    r = random.Random(8); d = ImageDraw.Draw(im)
    for _ in range(90):
        x, y = r.randrange(W), r.randrange(H); rect(d, x, y, x + (r.random() < .3), y + (r.random() < .3), WHITE)
    return im


ALL = {"1_piazza_maggiore": maggiore, "2_santo_stefano": stefano, "3_canal": water, "4_san_luca": hill, "5_christmas": christmas}

if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); pics = []
    for name, make in ALL.items():
        im = make().convert("RGB"); im.resize((W * 3, H * 3), 0).save(out / f"{name}.png"); pics.append(im)
    from make_sprites import text_image
    names = ("1  PIAZZA MAGGIORE", "2  SANTO STEFANO", "3  THE HIDDEN CANAL", "4  SAN LUCA", "5  CHRISTMAS")
    sheet = Image.new("RGBA", (len(pics) * (W + 6) * 2 - 12, H * 2 + 44), (20, 14, 34, 255))
    for i, im in enumerate(pics):
        x = i * (W + 6) * 2; title = text_image(names[i], "#ffe08a", 3)
        sheet.paste(im.resize((W * 2, H * 2), 0), (x, 44)); sheet.alpha_composite(title, (x + W - title.width // 2, 11))
    sheet.convert("RGB").save(out / "backgrounds.png")

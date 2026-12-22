"""Food enemies, items, buildings and card icons."""
import math
import random

from PIL import ImageDraw

from pixel import C, INK, Pen, new, outline

WHITE = C("#ffffff")
FLOOR = ("#4b3a5c", "#574569", "#61507a")
WALL, WALL2, ARCH, STONE = C("#a8483a"), C("#7d3340"), C("#221534"), C("#61507a")


def food(kind, frame=0, scale=1):
    bob = 1 if frame in (1, 3) else 0
    p = Pen(20, 19, scale, 0, 1 - bob)
    lift = {1: (2, 0), 3: (0, 2)}.get(frame, (0, 0))
    p.oy = 1
    for x, up in ((6, lift[0]), (12, lift[1])):
        p.R(x, 13, x, 16 - up, INK); p.R(x - 1, 16 - up, x, 16 - up, INK)
    p.oy = 1 - bob
    if kind in ("tortellino", "spinach", "bodyguard"):
        a, b = (C("#ffd65c"), C("#b8641e")) if kind != "spinach" else (C("#9ed85c"), C("#4f7f2a"))
        hi = C("#fff0a8") if kind != "spinach" else C("#d2f29a")
        p.E(5, 0, 14, 8, a); p.E(0, 4, 19, 14, a); p.L(6, 5, 13, 5, b); p.R(3, 7, 4, 7, hi); p.R(8, 1, 10, 1, hi)
    else:
        p.E(2, 0, 17, 14, C("#f28fa8")); p.R(5, 2, 7, 2, C("#ffc2cf"))
        for x, y in ((5, 4), (12, 2), (14, 10), (4, 9)):
            p.R(x, y, x + 1, y + 1, WHITE)
        if kind == "giant":
            for x, y in ((9, 2), (15, 6), (8, 12)):
                p.R(x, y, x, y, C("#8fcf6a"))
    for x in (6, 12):
        p.R(x, 8, x + 1, 9, INK)
    if kind == "bodyguard":
        # A black suit, sunglasses and no sense of humour.
        p.P([(1, 10), (19, 10), (17, 15), (3, 15)], C("#23202e")); p.P([(8, 10), (12, 10), (10, 14)], WHITE); p.R(9, 11, 10, 13, C("#d8463c"))
        p.R(4, 6, 8, 8, INK); p.R(11, 6, 15, 8, INK); p.R(3, 6, 16, 6, INK); p.R(5, 7, 5, 7, C("#8a83a8")); p.R(12, 7, 12, 7, C("#8a83a8")); p.R(18, 7, 18, 9, WHITE)
        return outline(outline(p.im))
    p.L(4, 6, 7, 7, INK); p.L(15, 6, 12, 7, INK); p.L(8, 12, 11, 12, INK)
    im = outline(p.im)
    return outline(im) if scale > 1 else im


def note(color):
    im = new(10, 10); d = ImageDraw.Draw(im); k = C(color)
    d.rectangle((2, 0, 9, 1), fill=k); d.line((2, 0, 2, 8), fill=k); d.line((9, 0, 9, 7), fill=k)
    d.rectangle((0, 7, 2, 9), fill=k); d.rectangle((7, 6, 9, 8), fill=k)
    return outline(im)


def gem(color, hi, r=2):
    im = new(r * 2 + 1, r * 2 + 1)
    ImageDraw.Draw(im).polygon(((r, 0), (r * 2, r), (r, r * 2), (0, r)), fill=C(color))
    im.putpixel((r, 1), C(hi)); im.putpixel((r - 1, r), C(hi))
    return outline(im)


def heart(color="#ff5d7a", r=1):
    p = Pen(9, 8); c = C(color)
    p.R(1, 0, 3, 0, c); p.R(5, 0, 7, 0, c); p.R(0, 1, 8, 3, c); p.R(1, 4, 7, 4, c); p.R(2, 5, 6, 5, c); p.R(3, 6, 5, 6, c); p.R(4, 7, 4, 7, c); p.R(2, 1, 2, 2, WHITE)
    return outline(p.im)


def ball(scale=1):
    """A basketball."""
    p = Pen(12, 12, scale); k = C("#7a3a1a"); p.E(0, 0, 11, 11, C("#f08c3a")); p.R(5, 0, 5, 11, k); p.R(0, 5, 11, 5, k)
    p.L(1, 1, 3, 5, k); p.L(3, 5, 1, 10, k); p.L(10, 1, 8, 5, k); p.L(8, 5, 10, 10, k); p.R(6, 2, 7, 3, C("#ffc87a"))
    return outline(p.im)


def big_note(color):
    """The note Leo plays once his amp is loud enough."""
    p = Pen(13, 13); k = C(color)
    p.R(3, 0, 12, 2, k); p.R(3, 0, 4, 11, k); p.R(11, 0, 12, 9, k); p.R(0, 9, 4, 12, k); p.R(8, 8, 12, 11, k); p.R(4, 1, 6, 1, WHITE)
    return outline(p.im)


def spritz():
    p = Pen(11, 14); o = C("#ff7a2e"); p.P([(0, 1), (11, 1), (8, 8), (3, 8)], o); p.R(1, 1, 9, 1, C("#ffd0a0")); p.R(5, 8, 5, 11, WHITE); p.R(2, 12, 8, 12, WHITE)
    p.L(7, 3, 10, -1, C("#7ee06a")); p.R(2, 3, 4, 4, C("#ffb070"))
    return outline(p.im)


def amp_item():
    p = Pen(14, 14); p.RR(0, 0, 13, 13, 2, C("#d8463c")); p.P([(8, 1), (3, 8), (6, 8), (5, 13), (11, 5), (7.6, 5)], C("#ffe08a"))
    return outline(p.im)


def guard():
    """A tortellino in Mati's service."""
    p = Pen(14, 14); a = C("#ffd65c"); p.E(0, 5, 13, 12, a); p.R(3, 12, 3, 13, INK); p.R(10, 12, 10, 13, INK)
    g = C("#4d6b4a"); p.P([(1, 1), (13, 1), (11, 5), (3, 5)], g); p.R(2, 5, 11, 5, C("#ffd65c")); p.R(3, 6, 10, 6, INK); p.R(6, 2, 7, 3, C("#ff5da2")); p.R(4, 8, 5, 9, INK); p.R(8, 8, 9, 9, INK)
    return outline(p.im)


def coin():
    p = Pen(11, 11); p.E(0, 0, 10, 10, C("#ffb52e")); p.E(1, 1, 9, 9, C("#ffe08a")); p.P([(5, 2), (9, 5), (5, 9), (2, 5)], C("#d8782e")); p.R(3, 2, 4, 2, WHITE)
    return outline(p.im)


def whistle():
    p = Pen(13, 9); p.E(0, 1, 8, 8, C("#ffd65c")); p.R(6, 1, 12, 3, C("#ffd65c")); p.R(3, 4, 5, 5, INK)
    return outline(p.im)


def banknote():
    p = Pen(14, 9); g = C("#2f7a43"); p.R(0, 0, 13, 8, C("#8fdc86")); p.R(1, 1, 12, 1, g); p.R(1, 7, 12, 7, g); p.R(1, 1, 1, 7, g); p.R(12, 1, 12, 7, g)
    p.RR(5, 2, 8, 6, 1, WHITE); p.R(6, 3, 7, 5, C("#ffb52e"))
    return outline(p.im)


def bottle():
    p = Pen(6, 13); p.R(2, 0, 3, 1, C("#ffd65c")); p.R(2, 2, 3, 4, C("#3fae5a")); p.RR(0, 5, 5, 12, 1, C("#3fae5a")); p.R(0, 7, 5, 10, WHITE); p.R(2, 8, 3, 9, C("#d8463c")); p.R(1, 5, 1, 6, C("#a8f0b4"))
    return outline(p.im)


def choir_note(body, edge):
    """A single note with a bright edge, so it never looks like one of Leo's double notes."""
    p = Pen(9, 13)
    for grow, k in ((1, C(edge)), (0, C(body))):
        for x0, y0, x1, y1 in ((4, 1, 5, 10), (5, 1, 7, 3), (6, 3, 7, 5), (1, 8, 5, 11)):
            p.R(x0 - grow, y0 - grow, x1 + grow, y1 + grow, k)
    return outline(p.im)


def bug():
    p = Pen(11, 9); k = C("#59ffc4"); p.RR(2, 1, 8, 8, 2, k)
    for y in (2, 5, 7):
        p.R(0, y, 1, y, k); p.R(9, y, 10, y, k)
    p.R(3, 3, 4, 4, INK); p.R(6, 3, 7, 4, INK); p.R(4, 6, 6, 6, INK)
    return outline(p.im)


def espresso():
    p = Pen(12, 11); p.R(1, 3, 8, 8, WHITE); p.R(2, 3, 7, 4, C("#6c3f24")); p.R(9, 4, 10, 6, WHITE); p.R(0, 9, 9, 10, C("#c9c2d4")); p.R(3, 0, 3, 1, C("#c9c2d4")); p.R(6, 0, 6, 1, C("#c9c2d4"))
    return outline(p.im)


def pick():
    p = Pen(9, 10); p.P([(0, 1), (9, 1), (9, 4), (5, 10), (4, 10), (0, 4)], C("#ffb52e")); p.R(1, 1, 3, 2, C("#ffe08a"))
    return outline(p.im)


def star(color="#ffe08a"):
    p = Pen(7, 7); c = C(color); p.R(3, 0, 3, 6, c); p.R(0, 3, 6, 3, c); p.R(2, 2, 4, 4, c)
    return outline(p.im)


def snowboard(scale=1):
    p = Pen(40, 9, scale); r = C("#ff5da2")
    p.RR(0, 2, 39, 6, 2, r); p.R(0, 0, 3, 3, r); p.R(36, 0, 39, 3, r); p.R(5, 3, 34, 3, C("#ffd0e0")); p.R(12, 1, 15, 2, INK); p.R(24, 1, 27, 2, INK); p.R(17, 5, 22, 5, C("#ffe08a"))
    return outline(p.im)


MEME_CELL = 30


def meme(kind):
    """Our own silly pictures, shown as stickers with a white frame."""
    colors = {"cool": "#59d0ff", "pigeon": "#ffe08a", "cat": "#ff9ac4", "strong": "#7ee06a", "coffee": "#c9b3ff", "pizza": "#ff7a59"}
    p = Pen(26, 26, 1, 2, 2); p.R(-2, -2, 23, 23, WHITE); p.R(0, 0, 21, 21, C(colors[kind]))
    if kind == "cool":  # a tortellino that knows it looks good
        p.E(6, 4, 15, 11, C("#ffd65c")); p.E(2, 8, 19, 18, C("#ffd65c")); p.R(3, 9, 18, 10, INK); p.R(4, 10, 9, 13, INK); p.R(12, 10, 17, 13, INK); p.R(5, 11, 6, 11, WHITE); p.R(13, 11, 14, 11, WHITE); p.L(8, 16, 14, 15, INK)
    elif kind == "pigeon":  # a pigeon with a job
        g = C("#8a86a0"); p.E(7, 2, 15, 10, g); p.RR(5, 9, 17, 21, 3, C("#2d2a3e")); p.P([(9, 9), (14, 9), (11.6, 15)], WHITE); p.R(11, 10, 11, 17, C("#d8463c")); p.R(8, 5, 9, 6, C("#ff9a3c")); p.R(8, 5, 8, 5, INK); p.R(13, 5, 14, 6, C("#ff9a3c")); p.R(13, 5, 13, 5, INK); p.P([(10, 7), (13, 7), (11.5, 10)], C("#ffd65c")); p.R(6, 9, 16, 9, C("#59b88a"))
    elif kind == "cat":  # the cat has seen the electricity bill
        o = C("#f0a04a"); p.P([(3, 1), (9, 6), (3, 9)], o); p.P([(19, 1), (13, 6), (19, 9)], o); p.E(2, 4, 19, 19, o); p.E(5, 7, 9, 11, WHITE); p.E(12, 7, 16, 11, WHITE); p.R(7, 9, 7, 9, INK); p.R(14, 9, 14, 9, INK); p.E(7, 12, 14, 19, C("#7a2836")); p.R(8, 13, 13, 13, WHITE)
    elif kind == "strong":  # mortadella that goes to the gym
        m = C("#f28fa8"); p.E(6, 2, 15, 11, m); p.RR(6, 11, 15, 21, 2, m); p.L(5, 13, 1, 9, m, 3); p.L(16, 13, 20, 9, m, 3); p.R(0, 3, 3, 8, m); p.R(18, 3, 21, 8, m); p.R(8, 6, 9, 7, INK); p.R(12, 6, 13, 7, INK); p.R(9, 9, 12, 9, INK); p.R(8, 13, 8, 13, WHITE); p.R(13, 16, 13, 16, WHITE); p.R(7, 4, 8, 4, WHITE)
    elif kind == "coffee":  # an espresso that had too much espresso
        p.RR(4, 7, 15, 18, 3, WHITE); p.R(4, 7, 15, 9, C("#6c3f24")); p.R(16, 9, 18, 14, WHITE); p.R(16, 11, 16, 12, C("#c9b3ff")); p.E(5, 10, 9, 14, C("#ffe08a")); p.E(10, 10, 14, 14, C("#ffe08a")); p.R(7, 12, 7, 12, INK); p.R(12, 12, 12, 12, INK); p.R(7, 16, 12, 16, INK); p.L(7, 5, 6, 1, WHITE); p.L(12, 5, 13, 1, WHITE)
    else:  # pineapple on pizza, crying
        p.P([(1, 4), (21, 4), (11, 21)], C("#ffd98a")); p.R(0, 1, 21, 4, C("#c9742a")); p.R(7, 7, 8, 9, INK); p.R(13, 7, 14, 9, INK); p.R(7, 10, 7, 13, C("#59d0ff")); p.R(14, 10, 14, 13, C("#59d0ff")); p.R(9, 12, 12, 12, INK); p.R(4, 5, 6, 6, C("#fff06a")); p.R(16, 5, 17, 7, C("#fff06a")); p.R(10, 16, 11, 17, C("#fff06a"))
    return outline(p.im)


def stamp():
    """The big rubber stamp that falls on whoever is not allowed to be here."""
    p = Pen(34, 38); w = C("#8a5528"); p.E(9, 0, 24, 13, w); p.R(13, 10, 20, 24, w); p.R(12, 3, 14, 6, C("#c9874a")); p.RR(3, 23, 30, 30, 2, C("#5b3522")); p.RR(0, 31, 33, 37, 1, C("#d8463c")); p.R(2, 32, 12, 32, C("#ff8a7a"))
    return outline(p.im)


def balcony():
    p = Pen(116, 46); s, s2 = C("#e9d9b8"), C("#b89f7c")
    p.R(0, 0, 115, 5, s); p.R(0, 5, 115, 6, s2); p.R(4, 40, 111, 45, s2)
    for x in range(4, 110, 9):
        p.RR(x, 7, x + 4, 39, 2, s)
    p.P([(34, 2), (82, 2), (82, 38), (58, 46), (34, 38)], C("#ff5da2")); p.R(34, 2, 81, 4, C("#ffd65c"))
    h = WHITE; p.R(50, 14, 54, 14, h); p.R(61, 14, 65, 14, h); p.R(48, 15, 67, 20, h); p.R(50, 21, 65, 23, h); p.R(53, 24, 62, 26, h); p.R(56, 27, 59, 29, h)
    return outline(p.im)


def flag(frame):
    p = Pen(38, 74); p.R(0, 0, 2, 73, C("#ffd65c")); d = frame * 2
    p.P([(3, 4), (20, 4 + d), (36, 4 - d + 2), (36, 28 - d + 2), (20, 28 + d), (3, 28)], C("#ff5da2")); h = WHITE; y = 11 + d // 2
    p.R(13, y, 16, y, h); p.R(20, y, 23, y, h); p.R(12, y + 1, 24, y + 4, h); p.R(14, y + 5, 22, y + 7, h); p.R(17, y + 8, 19, y + 9, h)
    return outline(p.im)


def hoop():
    p = Pen(46, 112); g = C("#6b5f88"); p.R(36, 20, 40, 111, g); p.R(18, 0, 41, 32, WHITE); p.R(20, 2, 39, 30, C("#e9e4f0")); p.R(22, 14, 32, 24, C("#d8463c")); p.R(24, 16, 30, 24, C("#e9e4f0"))
    p.R(0, 27, 20, 29, C("#ff7a2e"))
    for x in (1, 6, 11, 16):
        p.L(x, 30, 4 + x // 2, 42, WHITE); p.L(x + 3, 30, 1 + x // 2, 42, WHITE)
    return outline(p.im)


# ---------- places ----------
def floor_tile():
    w, h = 112, 64
    im = new(w, h, C(FLOOR[0])); d = ImageDraw.Draw(im); r = random.Random(11)
    for j in range(4):
        for i in range(-1, 4):
            x = i * 28 + (14 if j % 2 else 0)
            c = C(FLOOR[2] if (i * 5 + j * 3) % 7 == 0 else FLOOR[1])
            for xx in (x, x + w if x < 0 else x):
                d.rectangle((xx, j * 16, xx + 26, j * 16 + 14), fill=c)
                if (i + j) % 3 == 0:
                    d.point((xx + r.randrange(4, 22), j * 16 + r.randrange(3, 12)), fill=C(FLOOR[0]))
    return im


def portico(arches=3):
    n = 34; w, h = arches * n + 6, 74
    im = new(w, h, WALL); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, w, 5), fill=WALL2); d.rectangle((0, 6, w, 6), fill=C("#c9694f")); d.rectangle((0, h - 3, w, h), fill=WALL2)
    for i in range(arches):
        x = 5 + i * n
        d.ellipse((x, 26, x + 27, 53), fill=ARCH); d.rectangle((x, 39, x + 27, h - 4), fill=ARCH)
        d.arc((x - 1, 25, x + 28, 54), 180, 360, fill=C("#c9694f"))
        d.rectangle((x + 9, 10, x + 18, 20), fill=C("#4f7f6a")); d.rectangle((x + 13, 10, x + 14, 20), fill=ARCH); d.rectangle((x + 8, 21, x + 19, 21), fill=C("#c9c2d4"))
        if i % 2 == 0:
            d.rectangle((x + 10, 11, x + 12, 19), fill=C("#ffe08a")); d.rectangle((x + 15, 11, x + 17, 19), fill=C("#ffe08a"))
    for i in range(arches + 1):
        x = i * n
        d.rectangle((x, 38, x + 4, h - 1), fill=C("#c9a58f")); d.rectangle((x + 4, 38, x + 4, h - 1), fill=C("#96705f")); d.rectangle((x - 1, 36, x + 5, 38), fill=C("#e0c3ad")); d.rectangle((x - 1, h - 4, x + 5, h), fill=C("#e0c3ad"))
    return outline(im)


def lamp():
    p = Pen(13, 46); g = C("#3b2d52"); p.R(6, 12, 7, 43, g); p.R(4, 43, 9, 45, g); p.R(3, 11, 10, 12, g); p.R(3, 3, 10, 10, C("#ffe9a0")); p.R(5, 5, 8, 8, WHITE); p.R(2, 1, 11, 2, g); p.R(5, 0, 8, 0, g)
    return outline(p.im)


def fountain():
    p = Pen(74, 78); s, s2, w, b = C("#b3acc2"), C("#8a83a0"), C("#4fb4d8"), C("#5f8a72")
    p.E(0, 46, 73, 77, s2); p.E(0, 43, 73, 73, s); p.E(6, 47, 67, 69, w); p.E(14, 50, 40, 58, C("#7fd3ee"))
    p.R(26, 34, 47, 59, s); p.R(26, 34, 29, 59, WHITE); p.R(23, 57, 50, 61, s2); p.R(24, 31, 49, 34, s2)
    # Neptune, arm out, trident in hand
    p.R(32, 22, 35, 31, b); p.R(38, 22, 41, 31, b); p.R(31, 10, 42, 22, b); p.RR(32, 1, 41, 10, 2, b); p.R(33, 6, 40, 9, C("#476a57")); p.R(43, 11, 52, 13, b); p.R(27, 11, 30, 20, b)
    p.R(53, 0, 53, 31, C("#8fb8a0")); p.R(50, 0, 50, 5, C("#8fb8a0")); p.R(56, 0, 56, 5, C("#8fb8a0")); p.R(50, 5, 56, 5, C("#8fb8a0")); p.R(34, 4, 34, 4, INK); p.R(38, 4, 38, 4, INK)
    for x in (18, 54):
        p.R(x, 40, x + 1, 52, C("#c5eefa"))
    return outline(p.im)


def table():
    p = Pen(38, 26); wd = C("#8a5528")
    for x in (0, 30):
        p.R(x, 6, x + 7, 9, wd); p.R(x, 10, x, 18, wd); p.R(x + 7, 10, x + 7, 18, wd); p.R(x if x == 0 else x + 6, 0, (x if x == 0 else x + 6) + 1, 9, wd)
    p.R(18, 13, 19, 23, C("#c9c2d4")); p.R(14, 23, 23, 24, C("#c9c2d4")); p.E(8, 5, 29, 15, C("#e9e4f0")); p.E(10, 6, 27, 13, C("#d8463c"))
    p.R(13, 5, 15, 9, C("#ff9a3c")); p.R(13, 4, 15, 4, WHITE); p.R(21, 6, 24, 9, WHITE); p.R(22, 6, 23, 6, C("#6c3f24"))
    return outline(p.im)


def tower(h, w, lean=0):
    p = Pen(w + 14, h + 4); r, r2 = C("#a8583e"), C("#85412f")
    for y in range(h):
        x = 6 + round(lean * (h - y) / h)
        p.R(x, y + 2, x + w, y + 2, r); p.R(x + w - 2, y + 2, x + w, y + 2, r2)
        if y % 5 == 0:
            p.R(x + 2 + (y * 7) % max(w - 6, 1), y + 2, x + 3 + (y * 7) % max(w - 6, 1), y + 2, r2)
    x = 6 + lean
    for i in range(0, w + 3, 4):
        p.R(x - 1 + i, 0, x + i, 3, r2)
    p.R(x - 1, 3, x + w + 1, 6, r2)
    for y in range(16, h - 20, 20):
        xx = 6 + round(lean * (h - y) / h) + w // 2
        p.R(xx, y, xx + 1, y + 4, INK)
    p.R(6 + w // 2 - 2, h - 9, 6 + w // 2 + 3, h + 1, ARCH)
    return outline(p.im)


def plant():
    p = Pen(16, 24); g, g2 = C("#4f9a5c"), C("#357044"); p.E(1, 0, 14, 14, g); p.E(3, 2, 7, 6, C("#7fc47a")); p.R(9, 8, 12, 11, g2); p.P([(2, 14), (14, 14), (12, 24), (4, 24)], C("#c9694f")); p.R(1, 13, 14, 15, C("#e08a68"))
    return outline(p.im)


def glow(r, color="#ffc45c", steps=((1.0, 16), (0.72, 20), (0.44, 26))):
    im = new(r * 2, r * 2)
    for k, a in steps:
        layer = new(r * 2, r * 2); rr = r * k
        ImageDraw.Draw(layer).ellipse((r - rr, r - rr * .8, r + rr - 1, r + rr * .8 - 1), fill=C(color, a)); im.alpha_composite(layer)
    return im


def cake(lit=True):
    p = Pen(56, 50); pk, cr, wh = C("#ff9ab5"), C("#fff0d0"), C("#e9e4f0")
    p.E(0, 38, 55, 49, wh); p.R(4, 24, 51, 42, cr); p.E(4, 36, 51, 46, cr); p.R(4, 30, 51, 32, C("#d8463c")); p.E(4, 18, 51, 30, pk)
    for x in range(4, 50, 6):
        p.R(x, 25, x + 3, 28 + (x // 6) % 3, pk)
    p.R(14, 13, 41, 21, cr); p.E(14, 8, 41, 17, pk)
    for i, x in enumerate((18, 24, 30, 36)):
        p.R(x, 2, x + 1, 11, C(("#59d0ff", "#ffe08a", "#59d0ff", "#ffe08a")[i]))
        if lit:
            p.R(x, -1, x + 1, 1, C("#ff9a3c"))
    return outline(p.im)


# ---------- card icons (28 x 28) ----------
def _icon(im):
    out = new(28, 28); out.alpha_composite(im, ((28 - im.size[0]) // 2, (28 - im.size[1]) // 2)); return out


def big_guitar():
    p = Pen(24, 24); g, w = C("#e8952e"), C("#8a5528"); p.L(8, 15, 20, 3, w, 3); p.R(19, 0, 23, 4, C("#5b3522")); p.E(0, 11, 12, 23, g); p.E(6, 8, 15, 17, g); p.E(4, 14, 8, 18, INK); p.R(2, 13, 3, 15, C("#ffc87a"))
    return _icon(outline(p.im))


def amp():
    p = Pen(22, 22); p.RR(0, 2, 21, 21, 2, C("#3b3350")); p.R(2, 4, 19, 7, C("#c9c2d4"))
    for x, c in ((4, "#ff5da2"), (8, "#59d0ff"), (12, "#ffe08a")):
        p.R(x, 5, x + 1, 6, C(c))
    p.E(4, 9, 17, 20, C("#6b5f88")); p.E(8, 12, 13, 17, INK)
    return _icon(outline(p.im))


def wave():
    im = new(26, 26); d = ImageDraw.Draw(im)
    for r, c in ((12, "#ff5da2"), (8, "#ffe08a"), (4, "#59d0ff")):
        d.ellipse((13 - r, 13 - r, 12 + r, 12 + r), outline=C(c), width=2)
    return _icon(im)


def strings():
    p = Pen(22, 22)
    for i, c in enumerate(("#ffe08a", "#ff9a3c", "#ff5da2", "#59d0ff")):
        p.L(2 + i * 5, 0, 2 + i * 5, 21, C(c)); p.R(1 + i * 5, 4 + i * 4, 3 + i * 5, 6 + i * 4, WHITE)
    return _icon(outline(p.im))


def shoes():
    p = Pen(24, 18); a = C("#3fae9a"); p.RR(0, 2, 10, 14, 3, a); p.R(6, 8, 21, 14, a); p.E(15, 7, 23, 14, a); p.R(0, 14, 23, 16, C("#ffe08a")); p.R(2, 4, 8, 5, WHITE); p.R(11, 9, 13, 10, WHITE); p.R(15, 9, 17, 10, WHITE)
    return _icon(outline(p.im))


def chalk():
    p = Pen(20, 22); a = C("#59b88a"); p.RR(1, 6, 18, 21, 3, a); p.R(0, 4, 19, 7, WHITE); p.E(3, 0, 9, 5, WHITE); p.E(9, 0, 16, 5, C("#e9e4f0")); p.R(4, 13, 15, 14, C("#357a5c"))
    return _icon(outline(p.im))


def feedback():
    p = Pen(24, 24); o, y = C("#ff7a2e"), C("#ffe08a")
    p.P([(12, 0), (15, 7), (23, 4), (18, 11), (24, 16), (16, 16), (14, 24), (10, 17), (2, 21), (6, 13), (0, 8), (8, 8)], o); p.E(6, 6, 17, 17, y)
    out = _icon(outline(p.im)); out.alpha_composite(note("#ff5da2"), (8, 8)); return out


def encore():
    out = wave(); p = Pen(13, 11); w = WHITE
    p.L(0, 4, 4, 10, w, 2); p.L(4, 4, 0, 10, w, 2); p.R(7, 3, 11, 4, w); p.R(10, 5, 11, 6, w); p.R(7, 7, 9, 8, w); p.R(7, 9, 11, 10, w)
    out.alpha_composite(outline(p.im), (13, 14)); return out


def solo():
    out = big_guitar()
    for x, y, c in ((1, 1, "#ff5da2"), (8, 3, "#59d0ff"), (19, 15, "#ffe08a"), (16, 20, "#ff5da2")):
        out.alpha_composite(star(c), (x, y))
    return out


def scaled_icon(im):
    if max(im.size) <= 14:
        im = im.resize((im.size[0] * 2, im.size[1] * 2), 0)
    return _icon(im)


def lasagna():
    p = Pen(24, 20); p.P([(2, 6), (18, 6), (23, 11), (7, 11)], C("#ffd98a")); p.R(7, 11, 22, 18, C("#e8952e"))
    for y, c in ((12, "#d8463c"), (14, "#fff0d0"), (16, "#d8463c")):
        p.R(7, y, 22, y, C(c))
    p.P([(2, 6), (7, 11), (7, 18), (2, 13)], C("#c9742a")); p.R(8, 7, 9, 7, C("#d8463c")); p.R(14, 8, 16, 8, C("#d8463c")); p.R(9, 1, 9, 3, WHITE); p.R(14, 0, 14, 3, WHITE)
    return _icon(outline(p.im))


def moon():
    p = Pen(30, 30); p.E(0, 0, 29, 29, C("#ffe9a0")); p.E(4, 3, 27, 26, C("#fff6cf"))
    for x, y, r in ((9, 9, 3), (19, 16, 4), (11, 20, 2), (21, 7, 2)):
        p.E(x - r, y - r, x + r, y + r, C("#f0d487"))
    return p.im

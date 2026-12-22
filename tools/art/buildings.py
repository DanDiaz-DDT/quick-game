"""The buildings and the floor of Piazza Maggiore."""
import random

from PIL import Image, ImageDraw

from pixel import C, INK, Pen, new, outline

WHITE = C("#ffffff")
STONE = ("#7d5a70", "#875f74", "#74536b", "#80566a")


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


def floor_tile():
    """Seamless stone slabs with pale bands. Its size is PiazzaFloor.TILE."""
    return slabs("", STONE, "#a88c9c", "#5a3f58")

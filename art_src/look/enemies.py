"""Mock-ups of three new crowds. Run: python art_src/look/enemies.py <folder>"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import piazzas as pz
import crowd as cr
from piazzas import dark, light, pe, th
from pixel import C, INK, Pen, new, outline
from make_sprites import text_image

WHITE = C("#ffffff")


def legs(p, x0, x1, y, c=INK, foot=2):
    for x in (x0, x1):
        p.R(x, y, x, y + 3, c); p.R(x - 1, y + 3, x - 2 + foot, y + 3, c)


def face(p, x, y, gap=6, mouth=True, ink=INK):
    """Two angry eyes; x is the left one."""
    for a in (x, x + gap):
        p.R(a, y, a + 1, y + 1, ink)
    p.L(x - 2, y - 2, x + 1, y - 1, ink); p.L(x + gap + 3, y - 2, x + gap, y - 1, ink)
    if mouth:
        p.L(x + 2, y + 4, x + gap - 1, y + 4, ink)


def sugar(p, spots, c=WHITE):
    for x, y in spots:
        p.R(x, y, x, y, c)


def done(p, s):
    im = outline(p.im)
    return outline(im) if s > 1 else im


# ---------- 1: Swedish pick and mix ----------
def raspberry(s=1):
    p = Pen(20, 20, s); a, b, c = C("#e8375a"), C("#b3204a"), C("#ff7a90")
    legs(p, 6, 13, 16); p.RR(2, 6, 17, 16, 4, a); p.E(4, 0, 15, 10, a)
    for x, y in ((3, 7), (7, 5), (12, 5), (15, 8), (6, 1), (11, 1), (4, 13), (14, 13), (9, 14)):
        p.E(x - 1, y - 1, x + 2, y + 2, b); p.E(x - 1, y - 1, x + 1, y + 1, a); p.R(x - 1, y - 1, x, y - 1, c)
    p.RR(4, 7, 15, 13, 2, a); face(p, 6, 9); sugar(p, ((2, 10), (17, 11), (9, 1), (13, 3), (5, 4), (3, 15), (16, 15)))
    return done(p, s)


def fish(s=1):
    p = Pen(24, 18, s); a, b, c = C("#4fc46a"), C("#2f8f4c"), C("#a4ee9c")
    legs(p, 8, 14, 13); p.P([(17, 7), (23, 1), (23, 15)], a); p.R(21, 4, 22, 5, b); p.R(21, 10, 22, 11, b); p.E(0, 1, 19, 14, a); p.P([(7, 2), (12, -1), (14, 3)], a)
    p.R(4, 2, 10, 2, c); p.R(2, 4, 3, 4, c)
    for x, y in ((14, 5), (16, 8), (13, 10)):
        p.L(x, y - 1, x + 1, y, b); p.L(x + 1, y, x, y + 1, b)
    face(p, 4, 6, 5)
    return done(p, s)


def skull(s=1):
    p = Pen(20, 21, s); a, a2, b = C("#ffd84f"), C("#ff6fae"), C("#c23f7c")
    legs(p, 7, 12, 17); p.RR(1, 0, 18, 12, 5, a2); p.R(5, 11, 14, 17, a2); half = new(20 * s, 21 * s); q = Pen(20, 21, s); q.RR(1, 0, 18, 12, 5, a); q.R(5, 11, 14, 17, a)
    half.alpha_composite(q.im.crop((0, 0, 10 * s, 21 * s))); p.im.alpha_composite(half); p.d = ImageDraw.Draw(p.im)
    p.E(3, 5, 8, 10, INK); p.E(11, 5, 16, 10, INK); p.R(6, 7, 7, 8, WHITE); p.R(12, 7, 13, 8, WHITE); p.L(3, 3, 8, 5, INK); p.L(16, 3, 11, 5, INK); p.R(9, 11, 10, 12, INK)
    for x in (7, 9, 12):
        p.R(x, 15, x, 17, b if x > 9 else C("#b8861e"))
    sugar(p, ((4, 1), (8, 2), (13, 1), (16, 4), (2, 8), (17, 10), (6, 13), (13, 13), (11, 3)))
    return done(p, s)


def liquorice(s=2):
    p = Pen(20, 21, s); a, b = C("#2f2740"), C("#6d5f8c")
    legs(p, 6, 13, 17, C("#2f2740")); p.E(0, 0, 19, 18, a)
    for i in range(300):   # The rolled-up liquorice string.
        t = i / 300 * 5 * math.pi; r = 1.2 + t * .50; x, y = 9.5 + r * math.cos(t), 9 + r * math.sin(t) * .95
        q = p.s; x, y = round(x * q), round(y * q); p.d.rectangle((x, y, x + q - 1, y + q - 1), fill=b)
    p.E(6, 6, 13, 12, C("#ff6fae")); p.R(7, 7, 8, 7, C("#ffc2da"))
    for x0, x1 in ((2, 7), (12, 17)):
        p.E(x0, 4, x1, 9, WHITE); p.L(x0, 3, x1, 5, a) if x0 == 2 else p.L(x1, 3, x0, 5, a)
    p.R(5, 6, 6, 8, INK); p.R(13, 6, 14, 8, INK); p.R(6, 14, 13, 15, INK); p.R(7, 14, 7, 14, WHITE); p.R(12, 14, 12, 14, WHITE)
    return done(p, s)


# ---------- 3: Erasmus nightmares ----------
def exam(s=1):
    p = Pen(20, 22, s); a = C("#fbf3e2"); red = C("#e0364a")
    legs(p, 6, 12, 18); p.P([(2, 1), (13, 1), (17, 5), (17, 19), (2, 19)], a); p.P([(13, 1), (17, 5), (13, 5)], C("#c9bca8")); p.R(16, 6, 16, 18, C("#d9ccb8"))
    p.R(5, 2, 5, 6, red); p.R(4, 3, 4, 3, red); p.R(8, 2, 10, 2, red); p.R(10, 3, 10, 4, red); p.R(9, 5, 9, 6, red); p.R(4, 7, 11, 7, red)   # 17: failed by one point
    face(p, 5, 11); p.R(4, 17, 8, 17, C("#a8b4d8")); p.R(10, 17, 13, 17, C("#a8b4d8"))
    return done(p, s)


def alarm(s=1):
    p = Pen(20, 21, s); a, b = C("#59b8f0"), C("#2f7ab8")
    legs(p, 5, 14, 17); p.E(1, 0, 7, 6, C("#ffd65c")); p.E(12, 0, 18, 6, C("#ffd65c")); p.R(9, 0, 10, 4, b); p.R(8, 0, 11, 1, b)
    p.E(1, 3, 18, 19, a); p.R(5, 4, 9, 4, light(a, .5)); p.E(3, 5, 16, 17, WHITE); face(p, 6, 10, 6, False); p.R(9, 6, 10, 7, b); p.R(8, 14, 11, 15, INK); p.R(9, 14, 10, 14, C("#ff7a90"))
    return done(p, s)


def moka(s=1):
    p = Pen(22, 23, s); a, b, c = C("#c5cad8"), C("#868da4"), C("#eef1f8")
    legs(p, 6, 13, 19); p.P([(3, 2), (16, 2), (14, 11), (5, 11)], a); p.P([(5, 12), (14, 12), (17, 20), (2, 20)], a); p.R(4, 11, 15, 12, b); p.P([(13, 2), (16, 2), (14, 11), (12, 11)], b); p.P([(13, 13), (14, 13), (17, 20), (14, 20)], b)
    p.R(5, 3, 5, 9, c); p.P([(0, 3), (4, 2), (4, 6)], a); p.R(8, 0, 10, 1, INK); p.R(16, 4, 19, 5, INK); p.R(18, 5, 19, 10, INK); p.R(16, 10, 18, 10, INK)
    face(p, 6, 15, 5); p.R(5, 13, 5, 18, c)
    return done(p, s)


def book(s=2):
    p = Pen(22, 23, s); a, b, pg = C("#8a4fc0"), C("#5f3390"), C("#fbf3e2")
    legs(p, 6, 14, 19); p.RR(1, 1, 19, 20, 1, a); p.R(1, 1, 3, 20, b); p.R(17, 3, 19, 19, pg)
    for y in range(4, 19, 2):
        p.R(17, y, 19, y, C("#c9bca8"))
    p.R(4, 2, 16, 2, light(a, .3)); p.R(6, 3, 14, 5, C("#ffd65c")); p.R(7, 4, 13, 4, b)
    p.E(4, 7, 9, 12, WHITE); p.E(11, 7, 16, 12, WHITE); p.R(7, 9, 8, 11, INK); p.R(12, 9, 13, 11, INK); p.L(4, 6, 9, 8, INK); p.L(16, 6, 11, 8, INK)
    p.R(4, 14, 16, 18, INK)
    for x in (4, 7, 10, 13):
        p.P([(x, 14), (x + 3, 14), (x + 1.5, 16.5)], WHITE)
    p.R(8, 17, 12, 18, C("#e0364a"))
    return done(p, s)


SETS = [
    ("A", "SWEDISH CANDY", [("RASPBERRY", raspberry), ("GUMMY FISH", fish), ("SOUR SKULL", skull), ("LIQUORICE", liquorice)]),
    ("B", "PIAZZA PIGEONS", [("PIGEON", cr.pigeon), ("DIVER", cr.diver), ("BREAD THIEF", cr.bread_thief), ("PIZZA KING", cr.pizza_king)]),
    ("C", "ERASMUS NIGHTMARES", [("FAILED EXAM", exam), ("ALARM CLOCK", alarm), ("ANGRY MOKA", moka), ("TEXTBOOK", book)]),
]
FIKA = ("", "SWEDISH FIKA", [("KANELBULLE", cr.kanelbulle), ("CHOKLADBOLL", cr.chokladboll), ("SEMLA", cr.semla), ("PRINSESSTÅRTA", cr.prinsesstarta)])
ROLES = ("NORMAL", "FAST", "TOUGH", "GIANT")


def label(im, text, cx, y, color, k=2):
    t = text_image(text.replace("Å", "A"), color, k)
    if "Å" in text:   # The game font has no Å, so it gets its ring here.
        left = text_image(text.split("Å")[0], color, k).width; x = round(cx - t.width / 2) + left + 2 * k
        ImageDraw.Draw(im).rectangle((x - k, y - 2 * k, x + k, y - k), fill=C(color))
    im.alpha_composite(t, (round(cx - t.width / 2), y))


def sheet(letter, title, kinds):
    w, h = 1080, 760; im = new(w, h, C("#2b1f45")); d = ImageDraw.Draw(im)
    label(im, f"{letter}  {title}", w // 2, 18, "#ffe08a", 5)
    for i, (name, make) in enumerate(kinds):
        x = 20 + i * 262; d.rectangle((x, 76, x + 252, 370), fill=C("#574569")); s = make(); k = 8 if i < 3 else 4
        big = s.resize((s.width * k, s.height * k), 0); im.alpha_composite(big, (x + 126 - big.width // 2, 292 - big.height)); label(im, name, x + 126, 312, "#ffffff", 3); label(im, ROLES[i], x + 126, 342, "#59d0ff", 2)
    # The same crowd at game size, on two different floors.
    for j, floor in enumerate((pz.slabs("", ("#7d5a70", "#875f74", "#74536b", "#80566a"), "#a88c9c", "#5a3f58"), pz.meadow())):
        old = pz.W, pz.H; pz.W, pz.H = 172, 122; sc = pz.Scene(floor); r = random.Random(4); pos = [(18, 40), (48, 28), (28, 72), (58, 100), (118, 26), (148, 44), (120, 98), (24, 112), (152, 82), (90, 34)]
        for n, (x, y) in enumerate(pos):
            sc.add(kinds[(0, 1, 2, 0, 1, 0, 2, 1, 3, 0)[n]][1](), x, y + (10 if n == 8 else 0))
        sc.add(pe.person(pe.LEO, 0), 88, 88); part = sc.done(); pz.W, pz.H = old
        im.alpha_composite(part.resize((516, 366), 0), (20 + j * 524, 382))
    return im.convert("RGB")


def chosen():
    """Daniel's pick: Piazza Maggiore with pigeons and fika."""
    pigeons, fika = [m for _, m in SETS[1][2]], [m for _, m in FIKA[2]]
    crowd = [(pigeons[0], 30, 292), (fika[0], 186, 292), (pigeons[1], 146, 292), (fika[1], 18, 322), (pigeons[2], 34, 352), (fika[2], 152, 340), (pigeons[3], 184, 388), (fika[3], 54, 406),
             (fika[1], 132, 366), (pigeons[0], 104, 394), (fika[0], 126, 426), (pigeons[0], 204, 326)]
    phone = pz.maggiore([(make(), x, y) for make, x, y in crowd])
    im = new(648 + 1080, 1404, C("#2b1f45")); im.alpha_composite(phone.resize((648, 1404), 0), (0, 0))
    for i, (_, title, kinds) in enumerate((SETS[1], FIKA)):
        part = sheet("", title, kinds).convert("RGBA").crop((0, 0, 1080, 376)); im.alpha_composite(part, (648, i * 392))
    old = pz.W, pz.H; pz.W, pz.H = 260, 148; sc = pz.Scene(pz.slabs("", pz.STONE, "#a88c9c", "#5a3f58"))
    for make, x, y in ((pigeons[0], 26, 36), (fika[0], 62, 30), (pigeons[1], 100, 34), (fika[1], 140, 30), (pigeons[2], 176, 40), (fika[2], 222, 34), (fika[1], 24, 76), (pigeons[0], 64, 84), (fika[0], 24, 122), (pigeons[3], 84, 140), (fika[3], 178, 138), (pigeons[1], 226, 80), (fika[0], 232, 126), (fika[2], 172, 84)):
        sc.add(make(), x, y)
    sc.add(pe.person(pe.LEO, 0), 126, 98); im.alpha_composite(sc.done().resize((1040, 592), 0), (668, 796)); pz.W, pz.H = old
    return im.convert("RGB")


if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    pics = [sheet(*s) for s in SETS]
    for (letter, title, _), im in zip(SETS, pics):
        im.save(out / f"enemies_{letter}.png")
    everything = Image.new("RGB", (1080, 760 * 3))
    for i, im in enumerate(pics):
        everything.paste(im, (0, 760 * i))
    everything.save(out / "enemies.png")
    chosen().save(out / "chosen.png")

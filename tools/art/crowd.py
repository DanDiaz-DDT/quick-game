"""The crowd: the pigeons of the piazza and Swedish fika. Every kind has four walking frames."""
import math

from PIL import ImageOps

from buildings import dark, light
from pixel import C, INK, Pen, outline

WHITE = C("#ffffff")
# How far the left and the right foot are lifted in each frame.
STEPS = ((0, 0), (2, 0), (0, 0), (0, 2))


def bob(frame):
    return frame % 2


def legs(p, x0, x1, y, frame=0):
    for x, up in zip((x0, x1), STEPS[frame]):
        p.R(x, y, x, y + 3 - up, INK); p.R(x - 1, y + 3 - up, x, y + 3 - up, INK)


def face(p, x, y, gap=6, mouth=True):
    """Two angry eyes; x is the left one."""
    for a in (x, x + gap):
        p.R(a, y, a + 1, y + 1, INK)
    p.L(x - 2, y - 2, x + 1, y - 1, INK); p.L(x + gap + 3, y - 2, x + gap, y - 1, INK)
    if mouth:
        p.L(x + 2, y + 4, x + gap - 1, y + 4, INK)


def dots(p, spots, c=WHITE):
    for x, y in spots:
        p.R(x, y, x, y, c)


def done(p):
    im = outline(p.im)
    return outline(im) if p.s > 1 else im


# ---------- pigeons ----------
def pigeon(s=1, frame=0, body="#8f97b0", wing="#6b7290", fat=0, neck="#5fae9a", prop=None):
    p = Pen(26, 25, s, 2, 2); a, w = C(body), C(wing); leg = C("#ff8a7a")
    for x, up in zip((8, 13), STEPS[frame]):
        p.R(x, 18, x, 21 - up, leg); p.R(x - 2, 21 - up, x + 1, 21 - up, leg)
    p.oy = 2 - bob(frame)
    p.P([(15, 10), (23, 13), (22, 17), (13, 18)], w); p.R(20, 15, 22, 16, dark(w)); p.E(2 - fat, 7, 18 + fat, 19, a); p.E(8, 9, 18 + fat, 17, w)
    p.L(10, 14, 16 + fat, 15, dark(w)); p.L(11, 11, 17 + fat, 12, light(w))
    if prop == "suit":
        p.E(2 - fat, 9, 15 + fat, 19, C("#23202e")); p.P([(3, 10), (9, 10), (6, 15)], WHITE); p.R(5, 11, 6, 14, C("#d8463c"))
    p.ox = 2 - (1 if frame == 1 else 0)   # The famous nodding head.
    p.E(1, 0, 11, 10, a); p.R(3, 0, 9, 1, a); p.R(2, 8, 10, 10, C(neck)); p.R(3, 9, 8, 9, C("#a77ac8")); p.R(3, 1, 7, 1, light(a, .4))
    if prop == "suit":
        p.R(1, 3, 11, 3, INK); p.R(2, 3, 5, 5, INK); p.R(7, 3, 10, 5, INK); p.R(3, 4, 3, 4, C("#8a83a8")); p.R(8, 4, 8, 4, C("#8a83a8")); p.R(11, 4, 11, 8, WHITE)
    else:
        p.R(3, 4, 4, 5, INK); p.R(8, 4, 9, 5, INK); p.R(2, 2, 3, 2, INK); p.R(4, 3, 4, 3, INK); p.R(9, 2, 10, 2, INK); p.R(8, 3, 8, 3, INK)
    p.R(5, 5, 7, 6, C("#ffb84f")); p.R(5, 7, 6, 7, C("#d9803a"))
    if prop == "bread":
        p.RR(-1, 9, 8, 13, 1, C("#d99a52")); p.R(0, 9, 6, 9, C("#f2c98a"))
        for x in (1, 4, 7):
            p.R(x, 10, x, 11, C("#a8682f"))
    if prop == "king":
        p.R(2, -1, 10, 1, C("#ffd65c")); p.R(6, 0, 6, 0, C("#e8375a"))
        p.P([(-1, 10), (10, 10), (4, 19)], C("#ffd65c")); p.R(-1, 9, 10, 10, C("#c9803f"))
        for x, y in ((1, 12), (5, 12), (3, 15)):
            p.R(x, y, x + 1, y + 1, C("#d8463c"))
    return ImageOps.mirror(done(p))   # Everyone looks to the right in the game's pictures.


def bread_thief(s=1, frame=0):
    return pigeon(s, frame, "#b08a72", "#8a6550", 2, "#d9a07a", "bread")


def pizza_king(s=2, frame=0):
    return pigeon(s, frame, "#79809c", "#555c7a", 2, "#5fae9a", "king")


def security(s=2, frame=0):
    """Shuvro's bodyguard: a suit, sunglasses and no sense of humour."""
    return pigeon(s, frame, "#79809c", "#23202e", 0, "#5fae9a", "suit")


def diver(s=1, frame=0):
    """Flaps a little above the ground."""
    p = Pen(28, 25, s, 1, 3 - bob(frame)); a, w = C("#f1ecf4"), C("#c3bcd4"); tip = (-2, 5, 12, 5)[frame]
    p.P([(9, 7), (0, tip), (1, tip + 6), (8, 14)], w); p.P([(16, 7), (25, tip), (24, tip + 6), (17, 14)], w)
    p.L(2, tip + 3, 7, 10, dark(w)); p.L(23, tip + 3, 18, 10, dark(w))
    p.E(6, 5, 19, 17, a); p.RR(7, 1, 18, 10, 4, a); p.R(9, 10, 16, 11, C("#7ac0a8")); face(p, 9, 5, 5, False); p.R(11, 7, 14, 8, C("#ffb84f")); p.R(12, 9, 13, 9, C("#d9803a"))
    for x in (9, 16):
        p.R(x, 17, x, 18, C("#ff8a7a"))
    return done(p)


# ---------- Swedish fika ----------
def kanelbulle(s=1, frame=0):
    """Cinnamon bun: the swirl and the pearl sugar on top, the face on the side."""
    p = Pen(24, 25, s, 0, 1); a, b, c = C("#eab268"), C("#8a4a20"), C("#f9d79a")
    legs(p, 8, 15, 20, frame); p.oy = 1 - bob(frame)
    p.RR(1, 6, 22, 20, 5, C("#cf8a44")); p.R(4, 19, 19, 20, C("#a8662f")); p.E(0, 0, 23, 13, a)
    for i in range(500):
        k = i / 500 * 5.4 * math.pi; r = .6 + k * .56
        x, y = round((11.5 + r * math.cos(k)) * s), round((6.5 + p.oy + r * .56 * math.sin(k)) * s)
        p.d.rectangle((x, y, x + s - 1, y + s - 1), fill=b)
    dots(p, ((4, 3), (8, 1), (13, 2), (18, 3), (20, 7), (3, 8), (15, 6), (8, 7), (12, 10), (17, 10), (6, 11))); p.R(9, 0, 13, 0, c)
    face(p, 7, 15, 7)
    return done(p)


def chokladboll(s=1, frame=0):
    """A chocolate ball rolled in pearl sugar."""
    p = Pen(18, 20, s, 0, 1); a = C("#6b3d2a")
    legs(p, 5, 12, 15, frame); p.oy = 1 - bob(frame)
    p.E(0, 0, 17, 16, a); p.E(9, 6, 17, 16, C("#54301f")); p.E(1, 1, 14, 13, a); p.R(5, 1, 8, 1, C("#9a6246"))
    dots(p, ((3, 4), (7, 3), (11, 1), (14, 4), (1, 7), (16, 8), (2, 11), (15, 12), (5, 14), (9, 15), (12, 14), (10, 4), (5, 2)), C("#fff6e6"))
    for x in (4, 10):
        p.R(x, 7, x + 2, 9, WHITE); p.R(x + 1, 8, x + 1, 9, INK)
    p.L(3, 5, 6, 6, INK); p.L(13, 5, 10, 6, INK); p.R(7, 12, 10, 12, C("#ffb0a0"))
    return done(p)


def semla(s=1, frame=0):
    """Bun with almond paste, a lot of cream and a sugared lid."""
    p = Pen(22, 24, s, 0, 1); a, b = C("#d9964e"), C("#a8662f")
    legs(p, 7, 14, 19, frame); p.oy = 1 - bob(frame)
    p.RR(1, 11, 20, 19, 4, a); p.R(3, 18, 18, 19, b)
    for x in (0, 5, 10, 15):
        p.E(x, 6, x + 6, 12, C("#fff8ea"))
    p.R(2, 11, 19, 11, C("#e3d2b8")); p.P([(4, 7), (10.5, 0), (18, 7)], a); p.R(7, 3, 14, 6, a); p.R(5, 6, 16, 6, b)
    dots(p, ((10, 1), (8, 3), (12, 3), (10, 4), (14, 5), (6, 5), (13, 2))); face(p, 6, 14, 7)
    return done(p)


def prinsesstarta(s=2, frame=0):
    """Princess cake: a green marzipan dome with a pink rose."""
    p = Pen(26, 26, s, 0, 4); a, b, c = C("#93cf6a"), C("#5f9a48"), C("#c8ee9c")
    legs(p, 8, 16, 18, frame); p.oy = 4 - bob(frame)
    p.RR(0, 3, 24, 17, 8, a); p.R(0, 11, 24, 16, a); p.R(21, 9, 24, 16, b); p.R(5, 4, 10, 4, c); p.R(3, 6, 4, 7, c)
    for x in range(0, 24, 4):
        p.E(x, 15, x + 4, 19, C("#fff8ea"))
    p.E(8, -3, 16, 4, C("#ff7fae")); p.E(10, -2, 15, 2, C("#ffb6d0")); p.R(12, -1, 13, 0, C("#d94f86")); p.P([(5, 3), (9, 1), (9, 4)], b); p.P([(20, 3), (16, 1), (16, 4)], b)
    p.E(4, 6, 10, 11, WHITE); p.E(14, 6, 20, 11, WHITE); p.L(4, 5, 10, 7, INK); p.L(20, 5, 14, 7, INK)
    p.R(8, 8, 9, 10, INK); p.R(15, 8, 16, 10, INK); p.R(8, 13, 16, 14, INK); p.R(9, 13, 10, 13, WHITE); p.R(14, 13, 15, 13, WHITE)
    dots(p, ((2, 9), (12, 5), (18, 4), (22, 12), (6, 13)))
    return done(p)


# Row order here is the row number in data/enemies/*.tres; the number is the size.
KINDS = [(pigeon, 1), (diver, 1), (bread_thief, 1), (pizza_king, 2), (security, 2), (kanelbulle, 1), (chokladboll, 1), (semla, 1), (prinsesstarta, 2)]
CELL_W, CELL_H, FOOT = 64, 60, 57

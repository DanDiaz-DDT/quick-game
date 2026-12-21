"""Big-head people. Everyone is one spec: hair, top, face and a prop. Leo is drawn from his photo;
the others are placeholders until Daniel sends pictures (same skin tone on purpose)."""
from pixel import C, INK, Pen, new, outline

SKIN, SKIN2, WHITE, SHOE = C("#f2b98c"), C("#dc9a72"), C("#ffffff"), C("#e9e4f0")
W, H = 44, 56

LEO = dict(hair="#4f3223", hair2="#7d5133", style="shaggy", top="#3c4a70", top2="#2c3654", accent="#d8463c", wear="fleece", legs="#7486b8", moustache="#3a2217", prop="guitar")
# A comedy dictator: big cap with a pink heart, far too many medals. No real symbols, on purpose.
MATI = dict(hair="#33202e", hair2="#5a3a50", style="dictator", hat="#4d6b4a", top="#4d6b4a", top2="#38503a", accent="#ff5da2", wear="uniform", legs="#38503a", prop=None)
FILIPPO = dict(hair="#2f2622", hair2="#5b4a40", style="short", top="#3fae5a", top2="#2c8044", accent="#ffffff", wear="jersey", legs="#f4f4f4", band="#ffffff", prop="ball")
GARY = dict(hair="#c8793a", hair2="#e8a15c", style="beanie", hat="#f08c3a", top="#7a55c7", top2="#5a3c9c", accent="#ffe08a", wear="tee", legs="#4a4a5e", prop="meme")
DAVIDE = dict(hair="#3a2a22", hair2="#5b4636", style="helmet", hat="#f2f2f2", top="#4aa3d8", top2="#3279a6", accent="#d8463c", wear="jacket", legs="#3a3f55", goggles=True, prop=None)
NICK = dict(hair="#d9b45a", hair2="#f0d487", style="cap", hat="#d8463c", top="#f2c14e", top2="#c9962c", accent="#1d1230", wear="tee", legs="#5a5f78", angry=True, prop="board")
KRATHING = dict(hair="#241c2e", hair2="#453858", style="hood", hat="#7a55c7", top="#7a55c7", top2="#5a3c9c", accent="#c9b3ff", wear="hoodie", legs="#33304a", angry=True, prop="papers")
HANNAH = dict(hair="#b5562e", hair2="#dd7d4c", style="party", hat="#59d0ff", top="#ff7a59", top2="#d3553a", accent="#ffe08a", wear="tee", legs="#5a3c6e", angry=True, prop="megaphone")
PAUL = dict(hair="#6e4a2c", hair2="#93683f", style="short", top="#3d8f6a", top2="#2a694c", accent="#ffe08a", wear="jacket", legs="#6a5a48", sunglasses=True, angry=True, prop="suitcase")
ASPEN = dict(hair="#e8d8a8", hair2="#fff3cc", style="pompom", hat="#59b8e8", top="#a8dcf5", top2="#6fb4d8", accent="#ffffff", wear="puffer", legs="#3f5a86", angry=True, prop="snowball")
SHUVRO = dict(hair="#201a28", hair2="#40364e", style="slick", top="#2d2a3e", top2="#1f1c2c", accent="#d8463c", wear="suit", legs="#2d2a3e", glasses=True, angry=True, cape="#a3283c", prop="clock")
DANIEL = dict(hair="#3a281e", hair2="#61463a", style="crown", hat="#ffd65c", top="#23202e", top2="#15131d", accent="#59ffc4", wear="hoodie", legs="#3a3f55", glasses=True, angry=True, prop="laptop")


def _back(p, s):
    hair = C(s["hair"])
    if s.get("cape"):
        p.P([(8, 24), (26, 24), (32, 41), (2, 41)], C(s["cape"]))
    if s["style"] == "shaggy":
        for a in ((5, 9, 8, 23), (25, 9, 28, 23), (4, 22, 6, 24), (27, 22, 29, 24)):
            p.R(*a, hair)
    elif s["style"] in ("long", "party", "pompom", "dictator"):
        p.RR(4, 4, 29, 28, 4, hair)
    elif s["style"] == "hood":
        p.RR(3, -1, 30, 26, 8, C(s["top2"]))


def _legs(p, s, f, base_oy):
    keep, p.oy = p.oy, base_oy
    lift = {1: (3, 0), 3: (0, 3)}.get(f, (0, 0))
    for x, up in ((12, lift[0]), (18, lift[1])):
        p.R(x, 34 - up, x + 3, 40 - up, C(s["legs"]))
        p.R(x - 1, 41 - up, x + 3, 42 - up, SHOE)
    p.oy = keep


def _top(p, s):
    top, top2, acc = C(s["top"]), C(s["top2"]), C(s["accent"])
    p.RR(10, 23, 23, 35, 2, top)
    p.R(6, 25, 9, 32, top); p.R(24, 25, 27, 32, top)
    p.R(6, 33, 9, 34, SKIN); p.R(24, 33, 27, 34, SKIN)
    p.R(10, 34, 23, 35, top2)
    wear = s["wear"]
    if wear == "fleece":
        p.R(6, 24, 12, 26, acc); p.R(21, 24, 27, 26, acc); p.R(10, 29, 23, 30, acc)
        p.R(12, 22, 21, 25, top2); p.R(16, 23, 16, 28, C("#c9c2d4"))
    elif wear == "heart":
        p.R(14, 27, 15, 28, acc); p.R(18, 27, 19, 28, acc); p.R(13, 28, 20, 29, acc); p.R(15, 30, 18, 31, acc)
    elif wear == "uniform":
        gold = C("#ffd65c")
        p.L(12, 25, 22, 34, acc, 2)
        p.R(5, 23, 11, 24, gold); p.R(22, 23, 28, 24, gold); p.R(6, 31, 9, 31, gold); p.R(24, 31, 27, 31, gold)
        for x, y, c in ((18, 26, "#ff5d5d"), (20, 26, "#59d0ff"), (22, 26, "#7ee06a"), (12, 31, "#ffe08a"), (14, 32, "#59d0ff")):
            p.R(x, y, x, y + 1, C(c)); p.R(x, y + 2, x, y + 2, gold)
    elif wear == "jersey":
        p.R(16, 26, 18, 26, acc); p.R(18, 27, 18, 31, acc); p.R(6, 31, 9, 32, acc); p.R(24, 31, 27, 32, acc)
    elif wear == "apron":
        p.R(12, 27, 21, 38, acc); p.R(13, 24, 13, 27, acc); p.R(20, 24, 20, 27, acc)
    elif wear == "jacket":
        p.R(16, 24, 17, 34, top2); p.R(6, 28, 9, 29, acc); p.R(24, 28, 27, 29, acc)
    elif wear == "hoodie":
        p.R(13, 30, 20, 33, top2); p.R(14, 24, 14, 28, acc); p.R(19, 24, 19, 28, acc)
    elif wear == "puffer":
        for y in (26, 29, 32):
            p.R(6, y, 27, y, top2)
        p.R(12, 22, 21, 24, acc)
    elif wear == "suit":
        p.P([(13, 24), (21, 24), (17, 32)], WHITE); p.R(16, 25, 17, 31, acc)


def _head(p, s):
    hair, hair2 = C(s["hair"]), C(s["hair2"])
    hat = C(s.get("hat", "#ffffff"))
    p.RR(7, 4, 26, 22, 5, SKIN); p.R(6, 14, 6, 16, SKIN); p.R(27, 14, 27, 16, SKIN)
    st = s["style"]
    if st == "shaggy":
        p.RR(5, 0, 28, 8, 5, hair); p.R(5, 6, 7, 15, hair); p.R(26, 6, 28, 15, hair)
        for i, y in enumerate([12, 12, 11, 11, 10, 10, 9, 8, 9, 10, 10, 9, 10, 11, 11, 12, 12, 12]):
            p.R(8 + i, 5, 8 + i, y - (1 if i % 3 == 1 else 0), hair)
        for a in ((9, 2, 7, 8), (13, 1, 11, 7), (18, 1, 20, 7), (23, 2, 25, 8)):
            p.L(*a, hair2)
    elif st in ("long", "party", "pompom", "dictator"):
        p.RR(5, 0, 28, 9, 5, hair); p.R(5, 6, 7, 20, hair); p.R(26, 6, 28, 20, hair)
        for i in range(18):
            p.R(8 + i, 6, 8 + i, 11 - abs(i - 6) // 3, hair)
        p.L(10, 2, 9, 8, hair2); p.L(22, 2, 24, 8, hair2)
    elif st in ("short", "slick", "crown"):
        p.RR(6, 0, 27, 7, 4, hair); p.R(6, 5, 7, 12, hair); p.R(26, 5, 27, 12, hair)
        if st != "slick":
            for x in (9, 13, 18, 22):
                p.R(x, 7, x + 1, 9, hair)
        p.R(10, 2, 13, 2, hair2); p.R(18, 3, 22, 3, hair2)
    if st == "beanie":
        p.RR(5, -2, 28, 9, 6, hat); p.R(5, 7, 28, 10, C("#d06f22")); p.R(6, 11, 7, 14, hair); p.R(26, 11, 27, 14, hair)
    elif st == "helmet":
        p.RR(4, -2, 29, 15, 8, hat); p.RR(8, 9, 25, 21, 4, SKIN); p.R(15, -2, 18, 8, C(s["accent"])); p.R(6, 15, 7, 21, C("#3a3f55")); p.R(26, 15, 27, 21, C("#3a3f55"))
    elif st == "cap":
        p.R(6, 8, 7, 14, hair); p.R(26, 8, 27, 14, hair); p.RR(5, -1, 28, 8, 5, hat); p.R(8, 7, 25, 9, hair); p.R(2, 6, 6, 8, hat)
    elif st == "hood":
        p.RR(5, 0, 28, 8, 6, C(s["top"])); p.R(4, 6, 6, 20, C(s["top"])); p.R(27, 6, 29, 20, C(s["top"])); p.R(8, 6, 25, 9, hair)
    elif st == "dictator":
        gold = C("#ffd65c")
        p.P([(1, -7), (33, -7), (29, 3), (5, 3)], hat); p.R(2, -8, 31, -7, C(s["top2"])); p.R(5, 2, 28, 4, gold); p.RR(7, 5, 26, 7, 1, INK)
        h = C(s["accent"]); p.R(14, -5, 15, -5, h); p.R(18, -5, 19, -5, h); p.R(13, -4, 20, -2, h); p.R(14, -1, 19, -1, h); p.R(15, 0, 18, 0, h); p.R(16, 1, 17, 1, h)
    elif st == "party":
        p.P([(17, -9), (24, 3), (10, 3)], hat); p.R(16, -10, 18, -8, C("#ffe08a")); p.R(13, -1, 21, 0, C("#ff5da2"))
    elif st == "pompom":
        p.RR(5, -3, 28, 7, 6, hat); p.R(5, 5, 28, 8, WHITE); p.E(14, -8, 19, -3, WHITE)
    elif st == "crown":
        p.R(9, -3, 24, 1, hat)
        for x in (9, 16, 23):
            p.R(x, -6, x + 1, -3, hat)
        p.R(12, -2, 13, -1, C("#ff5da2")); p.R(20, -2, 21, -1, C("#59d0ff"))
    if s.get("band"):
        p.R(6, 8, 27, 10, C(s["band"])); p.R(6, 9, 27, 9, C(s["top"]))
    if s.get("goggles"):
        p.R(6, 9, 27, 10, INK); p.RR(8, 7, 25, 12, 2, INK); p.RR(9, 8, 24, 11, 1, C("#ff9a3c")); p.R(11, 9, 14, 9, C("#ffe08a"))
    _face(p, s)


def _face(p, s):
    brow = C(s.get("moustache") or s["hair"])
    if s.get("angry"):
        p.L(11, 11, 14, 13, INK); p.L(22, 11, 19, 13, INK)
    else:
        p.R(11, 12, 13, 12, brow); p.R(20, 12, 22, 12, brow)
    for x in (12, 20):
        p.R(x, 14, x + 1, 16, INK); p.R(x, 14, x, 14, WHITE)
    p.R(16, 15, 17, 17, SKIN2)
    if s.get("glasses"):
        for x in (10, 18):
            for a in ((x, 13, x + 5, 13), (x, 17, x + 5, 17), (x, 13, x, 17), (x + 5, 13, x + 5, 17)):
                p.R(*a, C("#1d1230"))
        p.R(16, 14, 17, 14, INK)
    if s.get("sunglasses"):
        p.R(9, 13, 24, 14, INK); p.R(10, 14, 15, 17, INK); p.R(18, 14, 23, 17, INK); p.R(11, 14, 12, 14, C("#8a83a8")); p.R(19, 14, 20, 14, C("#8a83a8"))
    if s.get("moustache"):
        p.R(13, 18, 20, 19, brow); p.R(16, 18, 17, 18, SKIN2); p.R(13, 20, 20, 20, WHITE); p.R(14, 21, 19, 21, C("#b5503c"))
    elif s.get("angry"):
        p.R(13, 19, 20, 20, C("#7a2836")); p.R(14, 19, 19, 19, WHITE)
    else:
        p.R(13, 18, 20, 19, WHITE); p.R(14, 20, 19, 20, C("#b5503c"))
        p.R(9, 17, 10, 17, C("#ec8f78")); p.R(23, 17, 24, 17, C("#ec8f78"))


def _prop(p, s):
    prop = s["prop"]
    if prop == "guitar":
        g, w = C("#e8952e"), C("#8a5528")
        p.L(19, 34, 33, 23, w, 2); p.R(32, 20, 35, 23, C("#5b3522"))
        p.E(9, 32, 19, 41, g); p.E(15, 30, 22, 37, g); p.E(13, 34, 16, 37, INK); p.R(27, 28, 29, 30, SKIN)
    elif prop == "ball":
        o = C("#f08c3a"); k = C("#7a3a1a"); p.E(23, 33, 33, 43, o); p.R(28, 33, 28, 43, k); p.R(23, 38, 33, 38, k); p.R(25, 35, 26, 36, C("#ffc87a"))
    elif prop == "meme":
        p.R(23, 25, 35, 37, WHITE); p.R(24, 26, 34, 36, C("#59d0ff")); p.E(26, 29, 32, 35, C("#ffd65c")); p.R(27, 31, 31, 31, INK); p.R(28, 33, 30, 33, INK)
    elif prop == "board":
        p.R(7, 43, 26, 44, C("#d8463c")); p.R(9, 45, 11, 46, WHITE); p.R(22, 45, 24, 46, WHITE)
    elif prop == "papers":
        p.R(25, 27, 32, 36, WHITE)
        for y in (29, 31, 33):
            p.R(27, y, 30, y, C("#8a83a8"))
        p.R(27, 34, 28, 35, C("#d8463c"))
    elif prop == "megaphone":
        p.P([(24, 29), (34, 23), (34, 38), (24, 33)], C("#ffe08a")); p.R(34, 23, 35, 37, C("#d8463c"))
    elif prop == "suitcase":
        p.RR(24, 31, 35, 42, 1, C("#a35a34")); p.R(27, 28, 32, 30, INK); p.R(24, 35, 35, 36, C("#ffe08a"))
    elif prop == "snowball":
        p.E(25, 26, 33, 34, WHITE); p.R(27, 32, 30, 33, C("#a8dcf5"))
    elif prop == "clock":
        p.E(23, 26, 35, 38, C("#ffe08a")); p.E(25, 28, 33, 36, WHITE); p.L(29, 32, 29, 29, INK); p.L(29, 32, 31, 32, INK)
    elif prop == "laptop":
        p.R(22, 27, 34, 34, C("#8a86a0")); p.R(23, 28, 33, 33, C("#59ffc4")); p.R(25, 30, 27, 30, INK); p.R(29, 31, 31, 31, INK); p.R(20, 35, 35, 36, C("#c9c2d4"))


def person(spec, frame=0, scale=1):
    bob = 1 if frame in (1, 3) else 0
    p = Pen(W, H, scale, 5, 12 - bob)
    _back(p, spec)
    _legs(p, spec, frame, 12)
    _top(p, spec)
    _head(p, spec)
    if spec["prop"]:
        if spec["prop"] == "board":
            p.oy = 10
        _prop(p, spec)
    im = outline(p.im)
    return outline(im) if scale > 1 else im


def head_icon(spec):
    """Head crop for the level-up cards."""
    im = person(spec)
    crop = im.crop((9, 9, 37, 37))
    out = new(28, 28)
    out.alpha_composite(crop)
    return out

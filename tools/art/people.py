"""Big-head people. Everyone is one spec: hair, top, face and a prop. Drawn from photos that
Daniel showed in chat (never kept in the repo). Aspen is drawn from a description."""
from pixel import C, INK, Pen, new, outline

SKIN, SKIN2, WHITE, SHOE = C("#f2b98c"), C("#dc9a72"), C("#ffffff"), C("#e9e4f0")
W, H = 44, 56

LEO = dict(hair="#4f3223", hair2="#7d5133", style="shaggy", top="#3c4a70", top2="#2c3654", accent="#d8463c", wear="fleece", legs="#7486b8", moustache="#3a2217", prop="guitar")
# A comedy dictator: big cap with a pink heart, far too many medals. No real symbols, on purpose.
MATI = dict(skin="#f6c9a6", hair="#4a2f22", hair2="#7a5238", style="sidecap", hat="#7d7440", top="#7d7440", top2="#5c552c", accent="#ff5da2", wear="uniform", legs="#5c552c", round_glasses="#7a2030", prop=None)
FILIPPO = dict(skin="#f3bd94", hair="#3a261b", hair2="#6b4833", style="curly", top="#2b2a38", top2="#1b1a26", accent="#b9b6c4", wear="hooded_puffer", legs="#3d4a70", prop="ball")
GARY = dict(skin="#f3c4a2", hair="#17131f", hair2="#3d3752", style="bangs", top="#2a2433", top2="#17131f", accent="#8a83a8", wear="tee", legs="#3a3448", lips="#8a3a4a", liner=True, hoops=True, prop="meme")
DAVIDE = dict(skin="#f6c6a2", hair="#8a5f3c", hair2="#b98a5c", style="crop", top="#24222e", top2="#17151f", accent="#3355a8", wear="open_jacket", legs="#ff7a1f", beard="#c08758", goggles=True, prop=None)
NICK = dict(skin="#f3bd98", hair="#6b452c", hair2="#93683f", style="tallbeanie", hat="#23202c", top="#f4f1ea", top2="#cfc9c0", accent="#ffd65c", wear="tee", legs="#5c6448", beard="#b87a4c", paint=True, angry=True, prop=None)
KRATHING = dict(skin="#dfa070", hair="#17131a", hair2="#3f3845", style="spiky", top="#f4f1ea", top2="#cfc9c0", accent="#c9b3ff", wear="towel", legs="#dfa070", barefoot=True, goatee=True, tongue=True, angry=True, prop="bottle")
HANNAH = dict(skin="#f8cdb0", hair="#b08348", hair2="#dcb673", style="waves", top="#a9c4ea", top2="#7f9fcd", accent="#3a2f6e", wear="shirt_tie", legs="#2a2736", lips="#d9707a", angry=True, prop="megaphone")
PAUL = dict(skin="#f4c39c", hair="#4a3224", hair2="#80593c", style="swept", top="#a98d68", top2="#87704f", accent="#cdb48c", wear="cardigan", legs="#4a4658", round_glasses="#a8783c", angry=True, sings=True, prop="score")
ASPEN = dict(skin="#fadcc8", hair="#ecd28a", hair2="#fff0bd", style="brim", hat="#1e1926", top="#28222f", top2="#17131f", accent="#6d5f86", wear="goth", legs="#17131f", lips="#7a2a48", angry=True, sings=True, dark_shoes=True, prop="cane")
SHUVRO = dict(skin="#d39a66", hair="#1a1618", hair2="#453b3e", style="curly", top="#9a8f9e", top2="#7c7282", accent="#ffd65c", wear="open_shirt", legs="#2a2736", shades="#a7a1b5", smug=True, angry=True, dark_shoes=True, prop="cash")
DANIEL = dict(skin="#eab084", hair="#1f191c", hair2="#4b4045", style="crown", hat="#ffd65c", top="#23202e", top2="#15131d", accent="#d9d6e6", wear="henley", legs="#3a3f55", brows=True, angry=True, prop="laptop")


def _skin(s):
    return C(s["skin"]) if "skin" in s else SKIN


def _shade(s):
    return tuple(int(c * k) for c, k in zip(_skin(s)[:3], (.88, .8, .76))) + (255,) if "skin" in s else SKIN2


def _back(p, s):
    hair = C(s["hair"])
    if s["style"] == "shaggy":
        for a in ((5, 9, 8, 23), (25, 9, 28, 23), (4, 22, 6, 24), (27, 22, 29, 24)):
            p.R(*a, hair)
    elif s["style"] in ("bangs", "waves", "sidecap"):
        p.RR(3, 3, 30, 30, 5, hair); p.R(4, 29, 7, 32, hair); p.R(26, 29, 29, 32, hair)


def _legs(p, s, f, base_oy):
    keep, p.oy = p.oy, base_oy
    lift = {1: (3, 0), 3: (0, 3)}.get(f, (0, 0))
    for x, up in ((12, lift[0]), (18, lift[1])):
        p.R(x, 34 - up, x + 3, 40 - up, C(s["legs"]))
        p.R(x - 1, 41 - up, x + 3, 42 - up, _skin(s) if s.get("barefoot") else INK if s.get("dark_shoes") else SHOE)
    p.oy = keep


def _top(p, s):
    top, top2, acc = C(s["top"]), C(s["top2"]), C(s["accent"])
    p.RR(10, 23, 23, 35, 2, top)
    p.R(6, 25, 9, 32, top); p.R(24, 25, 27, 32, top)
    p.R(6, 33, 9, 34, _skin(s)); p.R(24, 33, 27, 34, _skin(s))
    p.R(10, 34, 23, 35, top2)
    wear = s["wear"]
    if wear == "fleece":
        p.R(6, 24, 12, 26, acc); p.R(21, 24, 27, 26, acc); p.R(10, 29, 23, 30, acc)
        p.R(12, 22, 21, 25, top2); p.R(16, 23, 16, 28, C("#c9c2d4"))
    elif wear == "hooded_puffer":
        for y in (28, 31):
            p.R(6, y, 27, y, C("#45435a"))
        p.RR(9, 22, 24, 26, 2, acc); p.R(15, 25, 18, 27, C("#dedbe6")); p.R(16, 28, 17, 34, top2); p.R(20, 29, 23, 29, WHITE)
    elif wear == "open_jacket":
        for x in (6, 22):
            p.R(x, 24, x + 5, 35, acc)
        p.R(11, 24, 11, 35, C("#7f9be0")); p.R(22, 24, 22, 35, C("#7f9be0")); p.R(16, 24, 17, 34, C("#5a5670")); p.R(13, 22, 20, 24, top2)
    elif wear == "towel":
        p.R(6, 28, 9, 32, _skin(s)); p.R(24, 28, 27, 32, _skin(s)); p.R(14, 23, 19, 24, _skin(s))
        p.R(9, 31, 24, 39, C("#dcebf5")); p.R(9, 31, 24, 32, WHITE); p.R(19, 32, 20, 39, C("#a9c0d2"))
    elif wear == "shirt_tie":
        p.P([(12, 23), (21, 23), (17, 27)], _skin(s)); p.L(12, 23, 15, 27, WHITE); p.L(21, 23, 18, 27, WHITE)
        p.P([(15, 26), (18, 26), (20, 34), (17, 36), (15, 34)], acc)
        for x, y in ((16, 28), (18, 30), (16, 32), (18, 34)):
            p.R(x, y, x, y, C("#b8a8f0"))
    elif wear == "henley":
        p.P([(13, 23), (20, 23), (17, 26)], _skin(s)); p.L(13, 23, 16, 26, acc); p.L(20, 23, 17, 26, acc)
        for y in (28, 30, 32):
            p.R(17, y, 17, y, C("#8a86a0"))
    elif wear == "uniform":
        gold = C("#ffd65c")
        p.L(12, 25, 22, 34, acc, 2)
        p.R(5, 23, 11, 24, gold); p.R(22, 23, 28, 24, gold); p.R(6, 31, 9, 31, gold); p.R(24, 31, 27, 31, gold)
        for x, y, c in ((18, 26, "#ff5d5d"), (20, 26, "#59d0ff"), (22, 26, "#7ee06a"), (12, 31, "#ffe08a"), (14, 32, "#59d0ff")):
            p.R(x, y, x, y + 1, C(c)); p.R(x, y + 2, x, y + 2, gold)
    elif wear == "cardigan":
        for x in (11, 14, 19, 22):
            p.R(x, 27, x, 33, top2)
        p.P([(12, 22), (21, 22), (17, 28)], C("#d6d3dc")); p.L(12, 22, 16, 28, acc, 2); p.L(21, 22, 18, 28, acc, 2); p.R(17, 28, 17, 35, C("#e8dcc4"))
    elif wear == "goth":
        p.R(14, 22, 19, 22, INK); p.R(16, 23, 17, 23, C("#d9d6e6")); p.R(13, 25, 13, 34, acc); p.R(20, 25, 20, 34, acc)
        for y in (26, 29, 32):
            p.R(16, y, 17, y, C("#d9d6e6"))
        p.R(9, 34, 24, 37, top2)
    elif wear == "open_shirt":
        for y in range(25, 34, 2):
            for x in range(7 + (y // 2) % 2, 27, 2):
                p.R(x, y, x, y, C("#d9c8c4"))
        p.P([(12, 22), (21, 22), (17, 30)], _skin(s)); p.L(11, 23, 15, 29, top2); p.L(22, 23, 18, 29, top2); p.R(17, 30, 17, 34, top2)
        p.L(13, 24, 16, 27, acc); p.L(20, 24, 17, 27, acc); p.R(16, 27, 17, 28, acc)


def _head(p, s):
    hair, hair2 = C(s["hair"]), C(s["hair2"])
    hat, skin = C(s.get("hat", "#ffffff")), _skin(s)
    p.RR(7, 4, 26, 22, 5, skin); p.R(6, 14, 6, 16, skin); p.R(27, 14, 27, 16, skin)
    if s.get("beard"):
        p.RR(7, 16, 26, 22, 4, C(s["beard"])); p.R(9, 14, 24, 17, skin); p.R(12, 17, 21, 17, skin)
    _face(p, s)
    st = s["style"]
    if st == "shaggy":
        p.RR(5, 0, 28, 8, 5, hair); p.R(5, 6, 7, 15, hair); p.R(26, 6, 28, 15, hair)
        for i, y in enumerate([12, 12, 11, 11, 10, 10, 9, 8, 9, 10, 10, 9, 10, 11, 11, 12, 12, 12]):
            p.R(8 + i, 5, 8 + i, y - (1 if i % 3 == 1 else 0), hair)
        for a in ((9, 2, 7, 8), (13, 1, 11, 7), (18, 1, 20, 7), (23, 2, 25, 8)):
            p.L(*a, hair2)
    elif st == "swept":
        p.RR(6, -1, 27, 6, 4, hair); p.R(6, 5, 7, 11, hair); p.R(26, 5, 27, 11, hair)
        p.P([(8, 0), (12, -4), (21, -5), (27, -1), (26, 5), (9, 5)], hair); p.R(8, 6, 11, 7, hair); p.R(23, 6, 25, 7, hair)
        for a in ((10, 2, 15, -2), (15, 2, 20, -3), (20, 2, 24, -1)):
            p.L(*a, hair2)
    elif st == "brim":
        # Short blonde hair with a fringe under a black hat.
        p.R(4, 4, 7, 19, hair); p.R(26, 4, 29, 19, hair); p.R(5, 20, 6, 20, hair); p.R(27, 20, 28, 20, hair)
        for i, y in enumerate([11, 11, 10, 10, 11, 10, 10, 9, 10, 10, 9, 10, 10, 11, 10, 10, 11, 11]):
            p.R(8 + i, 4, 8 + i, y, hair)
        for a in ((10, 5, 9, 10), (15, 5, 15, 9), (21, 5, 22, 9), (5, 8, 5, 17), (28, 8, 28, 16)):
            p.L(*a, hair2)
        p.RR(8, -7, 25, 4, 3, hat); p.R(8, 1, 25, 2, C(s["accent"])); p.RR(0, 3, 33, 5, 1, hat); p.R(3, 3, 30, 3, C("#3b3348")); p.L(11, -5, 11, -1, C("#3b3348"))
    elif st == "curly":
        # A lot of it: high, wide and full of curls.
        for x, y in ((4, 0), (8, -4), (14, -5), (19, -4), (23, -1), (3, 4), (24, 4)):
            p.E(x, y, x + 7, y + 7, hair)
        p.R(8, 0, 25, 7, hair)
        for x, y in ((7, 4), (11, 5), (15, 4), (19, 5), (22, 4)):
            p.E(x, y, x + 4, y + 4, hair)
        p.R(5, 9, 6, 13, hair); p.R(27, 9, 28, 13, hair)
        for a in ((7, 1, 9, 0), (12, -2, 15, -3), (20, -2, 22, 0), (10, 4, 12, 3), (17, 2, 19, 3), (24, 4, 26, 6)):
            p.L(*a, hair2)
    elif st == "crop":
        for x, y in ((5, -2), (9, -5), (14, -6), (20, -4)):
            p.E(x, y, x + 7, y + 6, hair)
        p.R(7, 3, 26, 6, hair); p.R(6, 5, 7, 11, hair); p.R(26, 5, 27, 11, hair); p.R(8, 0, 25, 4, hair); p.R(8, 7, 25, 7, hair); p.R(9, 8, 12, 8, hair); p.R(17, 8, 20, 8, hair); p.R(23, 8, 24, 8, hair)
        for a in ((8, -1, 11, -3), (14, -4, 18, -4), (22, -2, 24, 0)):
            p.L(*a, hair2)
    elif st == "crown":
        p.RR(5, 0, 28, 7, 5, hair); p.R(5, 5, 7, 12, hair); p.R(26, 5, 28, 12, hair)
        for i, y in enumerate([10, 10, 9, 8, 9, 10, 9, 8, 7, 8, 10, 11, 10, 8, 9, 10, 10, 9]):
            p.R(8 + i, 5, 8 + i, y, hair)
        for a in ((8, 5, 10, 7), (14, 4, 13, 7), (19, 4, 20, 8), (24, 4, 25, 7)):
            p.L(*a, hair2)
    elif st == "spiky":
        p.RR(6, 0, 27, 5, 4, hair); p.R(6, 4, 7, 10, hair); p.R(26, 4, 27, 10, hair)
        for x in (8, 12, 16, 20, 24):
            p.P([(x - 2, 1), (x + 2, 1), (x + 1, -3)], hair)
        p.R(10, 1, 12, 1, hair2); p.R(18, 1, 21, 1, hair2); p.R(8, 6, 10, 6, hair); p.R(23, 6, 25, 6, hair)
    elif st == "tallbeanie":
        p.RR(6, -7, 27, 8, 5, hat); p.R(5, 4, 28, 9, hat); p.R(5, 8, 28, 8, C("#3b3748")); p.L(10, -5, 9, 3, C("#3b3748")); p.L(22, -6, 23, 1, C("#3b3748")); p.R(6, 10, 7, 13, hair); p.R(26, 10, 27, 13, hair)
    elif st == "bangs":
        # Straight and black, with a very short fringe.
        p.RR(4, -1, 29, 7, 6, hair); p.R(4, 5, 7, 28, hair); p.R(26, 5, 29, 28, hair)
        for i in range(18):
            p.R(8 + i, 5, 8 + i, 9 + (i % 3 == 0), hair)
        p.L(10, 1, 17, 0, hair2); p.L(5, 12, 5, 24, hair2); p.L(28, 14, 28, 25, hair2)
    elif st in ("waves", "sidecap"):
        p.RR(4, -1, 29, 6, 6, hair)
        for x, y in ((3, 4), (4, 9), (3, 15), (4, 21), (3, 26)):
            p.E(x, y, x + 4, y + 7, hair); p.E(29 - x, y, 33 - x, y + 7, hair)
        p.P([(8, 4), (20, 4), (8, 12)], hair); p.P([(19, 4), (26, 4), (26, 11)], hair)
        for a in ((18, 0, 10, 8), (5, 13, 5, 18), (6, 23, 5, 28), (28, 12, 28, 17), (27, 22, 28, 28), (22, 2, 26, 8)):
            p.L(*a, hair2)
    if st == "sidecap":
        p.P([(4, 3), (7, -5), (15, -8), (24, -5), (29, 3)], hat); p.L(7, -5, 15, -8, C("#a69a58")); p.L(15, -8, 24, -5, C("#a69a58")); p.R(4, 2, 29, 3, C(s["top2"]))
        h = C(s["accent"]); p.R(14, -4, 15, -4, h); p.R(18, -4, 19, -4, h); p.R(13, -3, 20, -2, h); p.R(14, -1, 19, -1, h); p.R(15, 0, 18, 0, h); p.R(16, 1, 17, 1, h)
    elif st == "crown":
        p.R(9, -3, 24, 1, hat)
        for x in (9, 16, 23):
            p.R(x, -6, x + 1, -3, hat)
        p.R(12, -2, 13, -1, C("#ff5da2")); p.R(20, -2, 21, -1, C("#59d0ff"))
    if s.get("goggles"):
        p.R(5, 3, 28, 4, INK); p.RR(9, 1, 24, 6, 2, INK); p.RR(10, 2, 23, 5, 1, C("#ff9a3c")); p.R(12, 3, 15, 3, C("#ffe08a"))
    if s.get("hoops"):
        for x in (4, 25):
            p.E(x, 18, x + 4, 25, C("#e4e2f0")); p.E(x + 1, 19, x + 3, 23, hair)


def _face(p, s):
    brow, skin2 = C(s.get("moustache") or s["hair"]), _shade(s)
    if s.get("angry"):
        for y in (0, 1) if s.get("brows") else (0,):
            p.L(11, 11 + y, 14, 13 + y, INK); p.L(22, 11 + y, 19, 13 + y, INK)
    else:
        for y in (11, 12) if s.get("brows") else (11,) if s.get("liner") else (12,):
            p.R(11, y, 13, y, brow); p.R(20, y, 22, y, brow)
    for x in (12, 20):
        p.R(x, 14, x + 1, 16, INK); p.R(x, 14, x, 14, WHITE)
    if s.get("liner"):
        p.R(11, 14, 11, 14, INK); p.R(22, 14, 22, 14, INK); p.R(10, 13, 10, 13, INK); p.R(23, 13, 23, 13, INK)
    p.R(16, 15, 17, 17, skin2)
    if s.get("liner"):
        p.R(18, 17, 18, 17, WHITE)
    if s.get("round_glasses"):
        c = C(s["round_glasses"])
        for x in (9, 18):
            p.R(x + 1, 12, x + 5, 12, c); p.R(x + 1, 18, x + 5, 18, c); p.R(x, 13, x, 17, c); p.R(x + 6, 13, x + 6, 17, c)
        p.R(16, 14, 17, 14, c)
    if s.get("shades"):
        # Round sunglasses with a silver frame.
        for x in (9, 18):
            p.RR(x, 12, x + 6, 17, 2, C("#3a2438")); p.R(x + 1, 12, x + 5, 12, C(s["shades"])); p.R(x + 2, 17, x + 4, 17, C(s["shades"])); p.R(x, 13, x, 15, C(s["shades"])); p.R(x + 6, 13, x + 6, 15, C(s["shades"])); p.R(x + 2, 14, x + 2, 14, C("#b48aa8"))
        p.R(16, 14, 17, 14, C(s["shades"]))
    if s.get("paint"):
        p.R(9, 16, 10, 18, C("#e0343f")); p.R(11, 17, 11, 17, C("#e0343f")); p.R(24, 16, 24, 17, C("#e0343f"))
    if s.get("moustache"):
        p.R(13, 18, 20, 19, brow); p.R(16, 18, 17, 18, skin2); p.R(13, 20, 20, 20, WHITE); p.R(14, 21, 19, 21, C("#b5503c"))
    elif s.get("smug"):
        # Moustache, one corner of the mouth up, and a short beard on the chin.
        p.R(13, 18, 20, 18, brow); p.R(12, 19, 14, 19, brow); p.R(19, 19, 21, 19, brow); p.R(16, 18, 17, 18, skin2)
        p.R(14, 20, 18, 20, C("#a8564e")); p.R(19, 20, 20, 20, C("#8a3f3c")); p.R(20, 19, 20, 19, C("#8a3f3c")); p.R(15, 22, 18, 22, brow); p.R(9, 21, 10, 21, skin2); p.R(23, 21, 24, 21, skin2)
    elif s.get("tongue"):
        p.R(12, 18, 21, 18, brow); p.R(16, 18, 17, 18, skin2)
        p.R(14, 19, 19, 21, C("#5a1a26")); p.R(14, 19, 19, 19, WHITE); p.R(15, 20, 18, 22, C("#ff7a94")); p.R(12, 19, 12, 20, brow); p.R(21, 19, 21, 20, brow)
        p.R(13, 22, 14, 22, brow); p.R(19, 22, 20, 22, brow); p.R(14, 23, 19, 24, brow)
    elif s.get("sings") and s.get("angry"):
        p.RR(14, 18, 19, 22, 2, C(s.get("lips", "#7a2836"))); p.R(15, 19, 18, 21, C("#4a1420")); p.R(15, 19, 18, 19, WHITE); p.R(16, 21, 17, 21, C("#ff7a94"))
    elif s.get("angry"):
        p.R(13, 19, 20, 20, C(s.get("lips", "#7a2836"))); p.R(14, 19, 19, 19, WHITE)
    else:
        p.R(13, 18 + bool(s.get("round_glasses")), 20, 19, WHITE); p.R(14, 20, 19, 20, C(s.get("lips", "#b5503c")))
        if s.get("lips"):
            p.R(13, 18, 20, 18, C(s["lips"])); p.R(13, 19, 13, 19, C(s["lips"])); p.R(20, 19, 20, 19, C(s["lips"]))
        if not s.get("paint"):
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
    elif prop == "bottle":
        g = C("#3fae5a"); p.R(28, 20, 29, 21, C("#ffd65c")); p.R(28, 22, 29, 26, g); p.RR(26, 26, 31, 37, 1, g); p.R(26, 29, 31, 34, WHITE); p.R(28, 31, 29, 32, C("#d8463c")); p.R(27, 26, 27, 28, C("#a8f0b4"))
    elif prop == "megaphone":
        p.P([(24, 29), (34, 23), (34, 38), (24, 33)], C("#ffe08a")); p.R(34, 23, 35, 37, C("#d8463c"))
    elif prop == "score":
        p.P([(20, 29), (28, 31), (28, 40), (20, 38)], C("#7a2836")); p.P([(28, 31), (36, 29), (36, 38), (28, 40)], C("#a3384a"))
        p.P([(21, 28), (28, 30), (28, 38), (21, 36)], WHITE); p.P([(28, 30), (35, 28), (35, 36), (28, 38)], C("#e9e4f0"))
        for x, y in ((23, 31), (26, 33), (30, 33), (33, 31)):
            p.R(x, y, x, y + 2, INK); p.R(x - 1, y + 2, x, y + 2, INK)
    elif prop == "cane":
        p.R(29, 27, 30, 42, C("#5b4030")); p.R(29, 41, 30, 42, C("#d9d6e6")); p.R(27, 25, 31, 26, C("#d9d6e6")); p.R(26, 26, 27, 28, C("#d9d6e6"))
        p.R(24, 28, 29, 31, C(s["top"])); p.R(28, 29, 31, 31, _skin(s))
    elif prop == "cash":
        for pts in ([(26, 32), (23, 23), (27, 21), (30, 31)], [(27, 32), (28, 20), (32, 20), (31, 32)], [(28, 32), (33, 22), (37, 24), (32, 33)]):
            p.P(pts, C("#8fdc86")); p.L(*pts[0], *pts[1], C("#2f7a43")); p.L(*pts[3], *pts[2], C("#2f7a43"))
        p.R(25, 24, 26, 25, C("#2f7a43")); p.R(30, 23, 30, 24, C("#2f7a43")); p.R(34, 25, 35, 26, C("#2f7a43")); p.R(26, 31, 31, 34, _skin(s))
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
        _prop(p, spec)
    im = outline(p.im)
    return outline(im) if scale > 1 else im


def fist(spec):
    """An arm stretched out for a punch, pointing right."""
    p = Pen(20, 12, 1, 1, 1)
    p.R(0, 3, 5, 7, C(spec["top"])); p.R(5, 3, 5, 7, C(spec["top2"])); p.R(6, 3, 10, 6, _skin(spec)); p.RR(10, 1, 17, 9, 2, _skin(spec))
    for y in (3, 5, 7):
        p.R(15, y, 17, y, _shade(spec))
    return outline(p.im)


def head_icon(spec):
    """Head crop for the level-up cards."""
    im = person(spec)
    crop = im.crop((9, 9, 37, 37))
    out = new(28, 28)
    out.alpha_composite(crop)
    return out

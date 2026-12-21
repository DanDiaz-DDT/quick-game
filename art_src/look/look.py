import random, sys
from PIL import Image, ImageDraw, ImageFont
INK = (29, 18, 48, 255)
def C(h, a=255): h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)
def new(w, h, c=(0, 0, 0, 0)): return Image.new("RGBA", (w, h), c)
def outline(im, ink=INK):
    w, h = im.size; o = new(w+2, h+2); o.alpha_composite(im, (1, 1)); s = o.load(); r = o.copy(); d = r.load()
    for y in range(h+2):
        for x in range(w+2):
            if s[x, y][3] == 0 and any(0 <= x+a < w+2 and 0 <= y+b < h+2 and s[x+a, y+b][3] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))): d[x, y] = ink
    return r
def guitar(d, x, y):
    d.line((x+4, y+3, x+15, y-8), fill=C('#8a5528'), width=2); d.rectangle((x+14, y-10, x+16, y-8), fill=C('#5b3522'))
    d.ellipse((x-4, y+1, x+4, y+9), fill=C('#e8952e')); d.ellipse((x+1, y-2, x+7, y+4), fill=C('#e8952e')); d.rectangle((x+1, y+2, x+2, y+3), fill=INK)
def big(hair, shirt, long=False, g=False):
    im = new(34, 34); d = ImageDraw.Draw(im); sk = C('#f2b98c'); hc = C(hair)
    if long: d.rectangle((5, 5, 24, 22), fill=hc)
    d.rectangle((10, 26, 13, 31), fill=C('#3f62c0')); d.rectangle((16, 26, 19, 31), fill=C('#3f62c0')); d.rectangle((9, 31, 13, 32), fill=C('#e9e4f0')); d.rectangle((16, 31, 20, 32), fill=C('#e9e4f0'))
    d.rectangle((9, 18, 20, 26), fill=C(shirt)); d.rectangle((7, 19, 8, 24), fill=C(shirt)); d.rectangle((21, 19, 22, 24), fill=C(shirt)); d.rectangle((7, 24, 8, 25), fill=sk); d.rectangle((21, 24, 22, 25), fill=sk)
    d.rounded_rectangle((6, 3, 23, 18), 4, fill=sk); d.rounded_rectangle((6, 0, 23, 7), 4, fill=hc); d.rectangle((6, 5, 7, 11), fill=hc); d.rectangle((22, 5, 23, 11), fill=hc)
    for x in ((9, 14, 18) if not long else (8, 20)): d.rectangle((x, 7, x+1, 8), fill=hc)
    d.rectangle((10, 10, 11, 12), fill=INK); d.rectangle((18, 10, 19, 12), fill=INK); d.rectangle((12, 15, 17, 16), fill=C('#ffffff')); d.rectangle((8, 13, 9, 13), fill=C('#ec8f78')); d.rectangle((20, 13, 21, 13), fill=C('#ec8f78'))
    if g: guitar(d, 13, 20)
    return outline(im)
def tall(hair, shirt, long=False, g=False):
    im = new(32, 44); d = ImageDraw.Draw(im); sk = C('#f2b98c'); hc = C(hair)
    if long: d.rectangle((8, 2, 19, 17), fill=hc)
    d.rectangle((9, 27, 12, 41), fill=C('#3f62c0')); d.rectangle((15, 27, 18, 41), fill=C('#3f62c0')); d.rectangle((8, 41, 12, 42), fill=C('#e9e4f0')); d.rectangle((15, 41, 19, 42), fill=C('#e9e4f0'))
    d.rectangle((8, 13, 19, 27), fill=C(shirt)); d.rectangle((5, 14, 7, 24), fill=C(shirt)); d.rectangle((20, 14, 22, 24), fill=C(shirt)); d.rectangle((5, 25, 7, 26), fill=sk); d.rectangle((20, 25, 22, 26), fill=sk)
    d.rounded_rectangle((9, 2, 18, 12), 2, fill=sk); d.rectangle((9, 0, 18, 4), fill=hc); d.rectangle((9, 4, 9, 7), fill=hc)
    d.rectangle((11, 6, 11, 7), fill=INK); d.rectangle((16, 6, 16, 7), fill=INK); d.rectangle((12, 10, 15, 10), fill=C('#ffffff'))
    if g: guitar(d, 12, 20)
    return outline(im)
def tiny(hair, shirt, long=False, g=False):
    im = new(20, 18); d = ImageDraw.Draw(im); sk = C('#f2b98c'); hc = C(hair)
    if long: d.rectangle((2, 1, 11, 10), fill=hc)
    d.rectangle((4, 13, 5, 16), fill=C('#3f62c0')); d.rectangle((8, 13, 9, 16), fill=C('#3f62c0')); d.rectangle((3, 8, 10, 13), fill=C(shirt)); d.rectangle((3, 2, 10, 8), fill=sk); d.rectangle((3, 0, 10, 3), fill=hc); d.point((3, 4), fill=hc)
    d.point((5, 5), fill=INK); d.point((8, 5), fill=INK)
    if g: d.line((7, 11, 14, 4), fill=C('#8a5528')); d.rectangle((4, 10, 8, 13), fill=C('#e8952e')); d.point((6, 11), fill=INK)
    return outline(im)
def food(kind):
    im = new(20, 17); d = ImageDraw.Draw(im)
    if kind == 't':
        y = C('#ffd65c'); d.ellipse((5, 0, 14, 8), fill=y); d.ellipse((0, 4, 19, 14), fill=y); d.line((6, 5, 13, 5), fill=C('#b8641e'))
    else:
        d.ellipse((2, 0, 17, 14), fill=C('#f28fa8'))
        for x, y in ((5, 4), (12, 2), (14, 10), (4, 9)): d.rectangle((x, y, x+1, y+1), fill=C('#ffffff'))
    for x in (6, 12): d.rectangle((x, 14, x, 16), fill=INK); d.rectangle((x, 8, x+1, 9), fill=INK)
    d.line((4, 6, 7, 7), fill=INK); d.line((15, 6, 12, 7), fill=INK); d.line((8, 12, 11, 12), fill=INK)
    return outline(im)
def note(c='#ff5da2'):
    im = new(10, 10); d = ImageDraw.Draw(im); k = C(c); d.rectangle((2, 0, 9, 1), fill=k); d.line((2, 0, 2, 8), fill=k); d.line((9, 0, 9, 7), fill=k); d.rectangle((0, 7, 2, 9), fill=k); d.rectangle((7, 6, 9, 8), fill=k); return outline(im)
def gem():
    im = new(5, 5); ImageDraw.Draw(im).polygon(((2, 0), (4, 2), (2, 4), (0, 2)), fill=C('#59d0ff')); return outline(im)
LEO = ('#6b4026', '#2fa39a', False, True); FR = ('#2b2030', '#d6528a', True, False)

T = dict(night=dict(f=('#4b3a5c', '#574569', '#61507a'), w='#a8483a', w2='#7d3340', a='#221534', sh=(20, 10, 35, 120), dx=0),
         sunset=dict(f=('#a8604c', '#c67b57', '#d68d62'), w='#e0683a', w2='#9c3f36', a='#4f1f3d', sh=(80, 25, 60, 130), dx=9),
         day=dict(f=('#c3ad84', '#dccaa2', '#e8d9b6'), w='#e8924e', w2='#b7663a', a='#6d4038', sh=(70, 60, 90, 90), dx=2))
def floor(w, h, t, seed=3, y0=0):
    r = random.Random(seed); im = new(w, h, C(t['f'][0])); d = ImageDraw.Draw(im)
    for j, y in enumerate(range(y0, h, 16)):
        for x in range(-(16 if j % 2 else 0), w, 28): d.rectangle((x, y, x+26, y+14), fill=C(t['f'][2] if r.random() < .22 else t['f'][1]))
    return im
def portico(w, t, h=52, n=30):
    im = new(w, h, C(t['w'])); d = ImageDraw.Draw(im); d.rectangle((0, 0, w, 3), fill=C(t['w2'])); d.rectangle((0, h-3, w, h), fill=C(t['w2']))
    for x in range(5, w, n): d.ellipse((x, 12, x+n-9, 12+n-9), fill=C(t['a'])); d.rectangle((x, 12+(n-9)//2, x+n-9, h-4), fill=C(t['a'])); d.rectangle((x+n-7, 20, x+n-4, h-4), fill=C(t['f'][2])) 
    return im
def put(im, s, cx, by, t, k=1.0):
    w, h = s.size; sh = new(*im.size); ImageDraw.Draw(sh).ellipse((cx-w*.36+t['dx'], by-3, cx+w*.36+t['dx']*2, by+2), fill=t['sh']); im.alpha_composite(sh); im.alpha_composite(s, (int(cx-w/2), int(by-h)))
def scene(name):
    t = T[name]; W, H = 190, 230; im = floor(W, H, t, y0=52); im.alpha_composite(portico(W, t))
    if name == 'night':
        for x in (32, 92, 152):
            for r, a in ((34, 26), (24, 32), (14, 44)): g = new(W, H); ImageDraw.Draw(g).ellipse((x-r, 44-r//2, x+r, 44+r), fill=(255, 196, 92, a)); im.alpha_composite(g)
            ImageDraw.Draw(im).rectangle((x-1, 26, x+1, 30), fill=C('#ffe9a0'))
        for r, a in ((52, 20), (38, 22)): g = new(W, H); ImageDraw.Draw(g).ellipse((95-r, 142-r, 95+r, 142+r), fill=(255, 196, 120, a)); im.alpha_composite(g)
    if name == 'sunset': im.alpha_composite(new(W, H, (255, 120, 40, 26)))
    for k, x, y in (('t', 28, 92), ('m', 84, 84), ('t', 156, 100), ('m', 24, 150), ('t', 168, 160), ('m', 150, 206), ('t', 48, 212), ('t', 104, 220)): put(im, food(k), x, y, t)
    for x, y in ((60, 104), (118, 96), (138, 134), (44, 118)): im.alpha_composite(note(), (x, y))
    for x, y in ((74, 192), (124, 186), (136, 172), (30, 180)): im.alpha_composite(gem(), (x, y))
    put(im, big(*FR), 72, 166, t); put(im, big(*LEO), 106, 164, t); return im
def fountain(im, x, y):
    d = ImageDraw.Draw(im); d.ellipse((x-19, y-9, x+19, y+11), fill=C('#9b94a8'), outline=INK); d.ellipse((x-14, y-6, x+14, y+7), fill=C('#4fb4d8')); d.rectangle((x-4, y-8, x+4, y+2), fill=C('#c9c2d4'), outline=INK); d.rectangle((x-2, y-20, x+2, y-8), fill=C('#5f8a72'), outline=INK); d.line((x+5, y-22, x+5, y-8), fill=C('#5f8a72'))
def tower(im, x, y, h, w=10):
    d = ImageDraw.Draw(im); d.rectangle((x, y-h, x+w, y), fill=C('#a8583e'), outline=INK); d.rectangle((x-1, y-h, x+w+1, y-h+4), fill=C('#7d3340'), outline=INK)
    for yy in range(y-h+9, y-4, 9): d.rectangle((x+w//2-1, yy, x+w//2, yy+2), fill=INK)
def maps(k):
    t = T['night']; W, H = 190, 190; im = floor(W, H, t, 5); d = ImageDraw.Draw(im)
    def table(x, y): d.ellipse((x-6, y-4, x+6, y+4), fill=C('#e9e4f0'), outline=INK); d.rectangle((x-10, y-2, x-8, y+2), fill=C('#8a5528')); d.rectangle((x+8, y-2, x+10, y+2), fill=C('#8a5528'))
    if k == 0:
        p = portico(65, t, 36, 20); im.alpha_composite(p, (0, 22)); im.alpha_composite(p, (125, 128)); fountain(im, 138, 56); table(40, 132); table(64, 146); table(168, 100)
        for pts in (((95, 4), (90, 10), (100, 10)), ((95, 185), (90, 179), (100, 179)), ((4, 95), (10, 90), (10, 100)), ((185, 95), (179, 90), (179, 100))): d.polygon(pts, fill=C('#ffe08a'))
    if k == 1:
        im.alpha_composite(portico(W, t, 40, 24)); side = portico(H, t, 26, 22).rotate(90, expand=True); im.alpha_composite(side); im.alpha_composite(side.transpose(Image.FLIP_LEFT_RIGHT), (W-26, 0)); im.alpha_composite(portico(W, t, 24, 24), (0, H-24)); tower(im, 142, 44, 42, 9); tower(im, 156, 44, 30, 9); fountain(im, 95, 84)
    if k == 2:
        side = portico(H, t, 48, 26).rotate(90, expand=True); im.alpha_composite(side); im.alpha_composite(side.transpose(Image.FLIP_LEFT_RIGHT), (W-48, 0)); d.rectangle((49, 0, W-49, 26), fill=C('#2a1c3d')); tower(im, 80, 30, 28, 9); tower(im, 98, 30, 20, 9); d.polygon(((95, 40), (89, 48), (101, 48)), fill=C('#ffe08a')); d.polygon(((95, 185), (89, 177), (101, 177)), fill=C('#ffe08a'))
    s = tiny(*LEO); put(im, s, 95, 136, t)
    for kk, x, y in (('t', 72, 116), ('m', 120, 150), ('t', 78, 164)): put(im, food(kk), x, y, t)
    return im
def prop(f):
    t = T['night']; im = floor(190, 84, t, 8); y = 70
    put(im, f(*FR), 52, y, t); put(im, f(*LEO), 88, y, t); put(im, food('t'), 128, y, t); put(im, food('m'), 160, y, t); return im
Z = 2; M = 28; G = 22; PW = 190*Z
F = lambda s, b=True: ImageFont.truetype("C:/Windows/Fonts/segoeui" + ("b" if b else "") + ".ttf", s)
rows = [("1. Light and mood", [("A. Night with warm lamps", scene('night')), ("B. Golden sunset", scene('sunset')), ("C. Bright sunny day", scene('day'))]),
        ("2. The place", [("A. Endless piazza", maps(0)), ("B. Closed Piazza Maggiore", maps(1)), ("C. Long portico street", maps(2))]),
        ("3. The characters", [("A. Big heads", prop(big)), ("B. Tall and thin", prop(tall)), ("C. Tiny", prop(tiny))])]
HH = M + sum(44 + 30 + r[1][0][1].size[1]*Z + 26 for r in rows); out = Image.new("RGB", (M*2+PW*3+G*2, HH), (243, 241, 236)); d = ImageDraw.Draw(out); y = M
for title, ps in rows:
    d.text((M, y), title, font=F(26), fill=(34, 30, 40)); y += 44
    for i, (lab, im) in enumerate(ps):
        x = M+i*(PW+G); d.text((x, y-2), lab, font=F(18, False), fill=(60, 54, 70)); out.paste(im.resize((im.size[0]*Z, im.size[1]*Z), Image.NEAREST).convert("RGB"), (x, y+28))
    y += 30 + ps[0][1].size[1]*Z + 26
out.save(sys.argv[1]); print(out.size)

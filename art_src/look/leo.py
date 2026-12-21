import math, sys
src = open("look.py", encoding="utf-8").read().split("Z = 2; M = 28")[0]; exec(src)
HAIR, HAIR2, SKIN, SK2, NAVY, NAVY2, RED, JEAN, STA = map(C, ('#4f3223', '#7d5133', '#f2b98c', '#dc9a72', '#3c4a70', '#2c3654', '#d8463c', '#7486b8', '#3a2217'))
def leo(var):
    im = new(40, 46); d = ImageDraw.Draw(im); p = lambda pts, c: [d.point(q, fill=c) for q in pts]
    B = var != 'a'                                   # exaggerated hair and moustache
    ox = 3
    R = lambda x0, y0, x1, y1, c: d.rectangle((x0+ox, y0, x1+ox, y1), fill=c)
    # long hair at the back, flicking out at the neck
    R(5, 9, 8, 25 if B else 23, HAIR); R(25, 9, 28, 25 if B else 23, HAIR); R(4, 23, 6, 26 if B else 24, HAIR); R(27, 23, 29, 26 if B else 24, HAIR)
    # legs and shoes
    R(12, 35, 15, 40, JEAN); R(18, 35, 21, 40, JEAN); R(11, 41, 15, 42, C('#e9e4f0')); R(18, 41, 22, 42, C('#e9e4f0'))
    # fleece: navy, red shoulders, red chest stripe, zip
    R(10, 24, 23, 35, NAVY); R(6, 25, 9, 32, NAVY); R(24, 25, 27, 32, NAVY); R(6, 24, 12, 26, RED); R(21, 24, 27, 26, RED); R(10, 29, 23, 30, RED); R(10, 34, 23, 35, NAVY2)
    R(12, 22, 21, 25, NAVY2); R(16, 23, 16, 28, C('#c9c2d4'))
    R(6, 33, 9, 34, SKIN); R(24, 31, 27, 32, SKIN)
    # head
    d.rounded_rectangle((7+ox, 5, 26+ox, 22), 5, fill=SKIN); R(6, 14, 6, 16, SKIN); R(27, 14, 27, 16, SKIN)
    d.rounded_rectangle((5+ox, 0, 28+ox, 8), 5, fill=HAIR); R(5, 6, 7, 15, HAIR); R(26, 6, 28, 15, HAIR)
    fr = [12, 12, 11, 11, 10, 10, 9, 8, 9, 10, 10, 9, 10, 11, 11, 12, 12, 12]
    for i, y in enumerate(fr): R(8+i, 5, 8+i, y - (1 if i % 3 == 1 else 0), HAIR)
    for x0, y0, x1, y1 in ((9, 2, 7, 8), (13, 1, 11, 7), (18, 1, 20, 7), (23, 2, 25, 8)): d.line((x0+ox, y0, x1+ox, y1), fill=HAIR2)
    if B: R(9, -1, 11, 0, HAIR); R(16, -1, 18, 0, HAIR); R(3, 10, 4, 14, HAIR); R(29, 10, 30, 14, HAIR)
    # face
    R(11, 12, 13, 12, STA); R(20, 12, 22, 12, STA); R(12, 14, 13, 16, INK); R(20, 14, 21, 16, INK); R(12, 14, 12, 14, C('#ffffff')); R(20, 14, 20, 14, C('#ffffff')); R(16, 15, 17, 17, SK2)
    if B: R(11, 18, 22, 19, STA); R(9, 17, 10, 18, STA); R(23, 17, 24, 18, STA); R(9, 16, 9, 16, STA); R(24, 16, 24, 16, STA); R(16, 18, 17, 18, SK2); R(14, 20, 19, 20, C('#ffffff')); R(15, 21, 18, 21, C('#b5503c'))
    else: R(13, 18, 20, 19, STA); R(16, 18, 17, 18, SK2); R(13, 20, 20, 20, C('#ffffff')); R(14, 21, 19, 21, C('#b5503c'))
    if var == 'c':                                   # climbing harness and chalk bag
        R(10, 34, 23, 34, C('#ffd65c')); R(12, 37, 15, 37, C('#ffd65c')); R(18, 37, 21, 37, C('#ffd65c')); R(24, 34, 28, 39, C('#59b88a')); R(24, 33, 28, 34, C('#ffffff'))
    # guitar at the hip, so the stripe stays visible
    gx, gy = 13+ox, 34
    d.line((gx+3, gy, gx+17, gy-11), fill=C('#8a5528'), width=2); d.rectangle((gx+16, gy-14, gx+19, gy-11), fill=C('#5b3522'))
    d.ellipse((gx-7, gy-2, gx+3, gy+7), fill=C('#e8952e')); d.ellipse((gx-1, gy-4, gx+6, gy+3), fill=C('#e8952e')); d.ellipse((gx-3, gy, gx, gy+3), fill=INK); R(24, 30, 26, 31, SKIN)
    return outline(im)
t = T['night']
def close(v):
    im = floor(63, 52, t, 8); s = leo(v); put(im, s, 32, 50, t); return im
def glow(im, x, y, r, c):
    g = new(*im.size); ImageDraw.Draw(g).ellipse((x-r, y-r, x+r, y+r), fill=c); im.alpha_composite(g)
def ground():
    im = floor(190, 170, t, 4); glow(im, 95, 88, 58, (255, 196, 120, 20)); glow(im, 95, 88, 42, (255, 196, 120, 22)); return im
def crowd(im, pos):
    for k, x, y in pos: put(im, food(k), x, y, t)
POS = (('t', 26, 40), ('m', 92, 30), ('t', 164, 44), ('m', 20, 104), ('t', 172, 112), ('m', 150, 158), ('t', 40, 160))
def attack(k):
    im = ground(); d = ImageDraw.Draw(im)
    if k in (1, 2):
        for r, a in (((34, 255), (50, 200), (66, 130)) if k == 1 else ((44, 200), (60, 120))):
            g = new(*im.size); gd = ImageDraw.Draw(g)
            for w in (0, 1, 2): gd.ellipse((95-r-w, 90-(r+w)*.8, 95+r+w, 90+(r+w)*.8), outline=(255, 93, 162, a) if w != 1 else (255, 214, 92, a))
            im.alpha_composite(g)
    crowd(im, POS); put(im, leo('b'), 95, 112, t)
    if k in (0, 2):
        for a, r in ((-150, 48), (-90, 52), (-35, 50), (170, 50), (20, 54), (60, 62), (125, 58)):
            x, y = 95+math.cos(math.radians(a))*r, 90+math.sin(math.radians(a))*r*.85; im.alpha_composite(note('#ff5da2' if k == 0 else ('#59d0ff' if r % 4 else '#ffd65c')), (int(x-6), int(y-6)))
    return im
M = 28; G = 22; PW = 380
F = lambda s, b=True: ImageFont.truetype("C:/Windows/Fonts/segoeui" + ("b" if b else "") + ".ttf", s)
def ingame(v):
    im = floor(190, 70, t, 6); put(im, food('t'), 30, 60, t); put(im, food('m'), 158, 58, t); put(im, big(*FR), 74, 62, t); put(im, leo(v), 112, 62, t); return im
rows = [("1. Leo", 6, [("A. True to the photo", close('a')), ("B. Bigger hair and moustache", close('b')), ("C. Like B, with climbing gear", close('c'))]),
        ("    ...and at game size", 2, [("A", ingame('a')), ("B", ingame('b')), ("C", ingame('c'))]),
        ("2. How the guitar attacks", 2, [("A. Flying notes", attack(0)), ("B. Sound waves", attack(1)), ("C. Notes first, waves as an upgrade", attack(2))])]
HH = M + sum(44+30+r[2][0][1].size[1]*r[1]+22 for r in rows); out = Image.new("RGB", (M*2+PW*3+G*2, HH), (243, 241, 236)); d = ImageDraw.Draw(out); y = M
for title, z, ps in rows:
    d.text((M, y), title, font=F(26), fill=(34, 30, 40)); y += 44
    for i, (lab, im) in enumerate(ps):
        x = M+i*(PW+G); d.text((x, y-2), lab, font=F(18, False), fill=(60, 54, 70)); out.paste(im.resize((im.size[0]*z, im.size[1]*z), Image.NEAREST).convert("RGB"), (x, y+28))
    y += 30 + ps[0][1].size[1]*z + 22
out.save(sys.argv[1]); print(out.size)

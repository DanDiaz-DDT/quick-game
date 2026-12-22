"""Draws every sprite of the game. Run from the repo root: python tools/art/make_sprites.py [preview.png]"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import buildings as bu  # noqa: E402
import crowd as cr  # noqa: E402
import map_icons as mi  # noqa: E402
import people as pe  # noqa: E402
import things as th  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402
from pixel import new  # noqa: E402

OUT = pathlib.Path("assets/sprites")
FRAMES = 4
SHADOW = (20, 10, 35, 110)
# Row order here is the row number used by the game's .tres files.
PEOPLE = [pe.LEO, pe.MATI, pe.FILIPPO, pe.GARY, pe.DAVIDE, pe.NICK, pe.KRATHING, pe.HANNAH, pe.PAUL, pe.ASPEN, pe.SHUVRO, pe.DANIEL]
BOSSES = [pe.PAUL, pe.ASPEN, pe.SHUVRO, pe.DANIEL]
ITEMS = [th.note("#ff5da2"), th.note("#59d0ff"), th.note("#ffe08a"), th.heart(), th.ball(), th.banknote(), th.choir_note("#ffffff", "#e0384c"), th.choir_note("#f0d8ff", "#9a3cf0"),
         th.bug(), th.gem("#59d0ff", "#d8f6ff"), th.gem("#7ee06a", "#dcffd2", 3), th.gem("#ff7ad0", "#ffdcf3", 4), th.espresso(), th.pick(), th.star(), th.star("#ff5da2"),
         th.big_note("#ff5da2"), th.big_note("#59d0ff"), th.big_note("#ffe08a"), th.spritz(), th.amp_item(), th.guard(), th.coin(), th.whistle(), th.bottle()]
MEMES = ["cool", "pigeon", "cat", "strong", "coffee", "pizza"]
# Double-size friends for their introductions.
FRIENDS = [pe.MATI, {**pe.FILIPPO, "prop": None}, pe.GARY, pe.DAVIDE]
ICONS = [th.big_guitar(), th.strings(), th.amp(), th.wave(), th._icon(th.note("#ff5da2").resize((24, 24), 0)), th.shoes(), th.chalk(), th.scaled_icon(th.espresso()),
         th.scaled_icon(th.pick()), pe.head_icon(pe.MATI), pe.head_icon(pe.FILIPPO), pe.head_icon(pe.GARY), pe.head_icon(pe.DAVIDE), th.lasagna(), th.feedback(), th.encore(), th.solo()]


def sheet(rows, cw, ch, foot, shadow):
    """rows: list of lists of images. Each is centred with its feet on the line `foot`."""
    im = new(cw * max(map(len, rows)), ch * len(rows))
    d_rows = []
    for j, row in enumerate(rows):
        for i, s in enumerate(row):
            cell = new(cw, ch)
            w = min(s.size[0], cw) * shadow
            ImageDraw.Draw(cell).ellipse((cw / 2 - w / 2, foot - 4 * max(1, w / 26), cw / 2 + w / 2, foot + 1), fill=SHADOW)
            cell.alpha_composite(s, (max((cw - s.size[0]) // 2, 0), foot - s.size[1] + 1))
            im.paste(cell, (i * cw, j * ch)); d_rows.append(s.size)
    return im


def grid(images, cell):
    im = new(cell * len(images), cell)
    for i, s in enumerate(images):
        im.alpha_composite(s, (i * cell + (cell - s.size[0]) // 2, (cell - s.size[1]) // 2))
    return im


def text_image(text, color, k):
    """Writes a line with the game's own font (see make_font.py), k times enlarged."""
    import make_font as mf
    cols = []
    for ch in text:
        cols += [0, 0, 0] if ch == " " else mf.columns(ch) + [0]
    im = new(len(cols), 8)
    for x, bits in enumerate(cols):
        for y in range(8):
            if bits >> y & 1:
                im.putpixel((x, y), th.C(color))
    return im.resize((im.size[0] * k, im.size[1] * k), 0)


def strip(images):
    """Animation frames of the same size next to each other."""
    w, h = images[0].size
    im = new(w * len(images), h)
    for i, s in enumerate(images):
        im.paste(s, (i * w, 0))
    return im


def decree():
    """The red print a stamp leaves on the floor."""
    word = text_image("VIETATO!", "#ff5d5d", 1)
    im = new(word.size[0] + 9, 17)
    ImageDraw.Draw(im).rectangle((0, 0, im.size[0] - 1, 16), outline=th.C("#ff5d5d"), width=2)
    im.alpha_composite(word, (5, 5))
    return im


def splash():
    """The picture shown while the game loads."""
    im = new(220, 150, th.C("#221534"))
    im.alpha_composite(pe.person(pe.LEO, 0, 1), ((220 - pe.person(pe.LEO).size[0]) // 2, 0))
    for text, color, k, y in (("BOLOGNA", "#ffe08a", 3, 66), ("SURVIVORS", "#ff6b5c", 3, 92), ("un momento...", "#b8f2ff", 1, 130)):
        line = text_image(text, color, k)
        im.alpha_composite(line, ((220 - line.size[0]) // 2, y))
    return im.resize((660, 450), 0)


def icon():
    im = new(32, 32, th.C("#d8463c"))
    im.alpha_composite(pe.head_icon(pe.LEO), (2, 3))
    return im.resize((256, 256), 0)


def build():
    frames = range(FRAMES)
    return {
        "people": sheet([[pe.person(s, f) for f in frames] for s in PEOPLE], 48, 60, 57, .55),
        # At the party nobody is angry any more.
        "guests": sheet([[pe.person({**s, "angry": False}, f) for f in frames] for s in PEOPLE], 48, 60, 57, .55),
        "bosses": sheet([[pe.person(s, f, 2) for f in frames] for s in BOSSES], 96, 120, 116, .55),
        "friends_big": sheet([[pe.person(s, f, 2) for f in frames] for s in FRIENDS], 96, 120, 116, .55),
        "memes": grid([th.meme(k) for k in MEMES], th.MEME_CELL), "decree": decree(), "stamp": th.stamp(), "snowboard": th.snowboard(), "snowboard_big": th.snowboard(2),
        "ball_big": th.ball(2), "balcony": th.balcony(), "flag": strip([th.flag(0), th.flag(1)]), "hoop": th.hoop(), "fist": pe.fist(pe.NICK),
        "crowd": sheet([[make(size, f) for f in frames] for make, size in cr.KINDS], cr.CELL_W, cr.CELL_H, cr.FOOT, .8),
        "items": grid(ITEMS, 16), "icons": grid(ICONS, 28),
        "floor": bu.floor_tile(), "portico": bu.arcade(3, "#b0583f", 2), "portico_long": bu.arcade(5, "#cf8a4a", 3), "palace": bu.arcade(4, "#a8503c", 3, 26, merlons=True, clock=True),
        "cathedral": bu.cathedral(), "fountain": bu.neptune(), "lamp": th.lamp(), "table": th.table(),
        "tower_tall": bu.tower(156, 24, 3, 4), "tower_short": bu.tower(96, 26, -9, 8, "#a55f3e", 3), "plant": th.plant(), "cake": th.cake(), "cake_out": th.cake(False), "moon": th.moon(),
        "map_icons": mi.strip(), "glow_lamp": th.glow(44), "glow_leo": th.glow(64, "#ffc478", ((1.0, 14), (0.74, 16), (0.5, 16))),
    }


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    made = build()
    for name, im in made.items():
        im.save(OUT / f"{name}.png", optimize=True)
    splash().convert("RGB").save("assets/ui/splash.png", optimize=True)
    icon().convert("RGB").save("icon.png", optimize=True)
    print(f"{len(made)} images, {sum(p.stat().st_size for p in OUT.glob('*.png')) / 1024:.0f} KB")
    if len(sys.argv) > 1:
        bg = Image.new("RGBA", (1500, 1500), (87, 69, 105, 255)); x = y = 8; line = 0
        for name, im in made.items():
            if name == "people":
                im = im.crop((0, 0, 96, im.size[1]))
                parts = [im.crop((0, r * 60, 96, r * 60 + 60)) for r in range(12)]
                im = new(96 * 6, 120)
                for r, q in enumerate(parts):
                    im.paste(q, ((r % 6) * 96, (r // 6) * 60))
            if name == "bosses":
                q = [im.crop((0, r * 120, 96, r * 120 + 120)) for r in range(4)]; im = new(384, 120)
                for r, a in enumerate(q):
                    im.paste(a, (r * 96, 0))
            im = im.resize((im.size[0] * 2, im.size[1] * 2), 0)
            if x + im.size[0] > 1490:
                x, y, line = 8, y + line + 8, 0
            bg.alpha_composite(im, (x, y)); x += im.size[0] + 10; line = max(line, im.size[1])
        bg.crop((0, 0, 1500, min(y + line + 8, 1500))).save(sys.argv[1])

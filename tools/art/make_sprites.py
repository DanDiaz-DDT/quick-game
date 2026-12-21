"""Draws every sprite of the game. Run from the repo root: python tools/art/make_sprites.py [preview.png]"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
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
CROWD = [("tortellino", 1), ("spinach", 1), ("mortadella", 1), ("giant", 2)]
ITEMS = [th.note("#ff5da2"), th.note("#59d0ff"), th.note("#ffe08a"), th.heart(), th.ball(), th.paper(), th.snowball(), th.suitcase(),
         th.bug(), th.gem("#59d0ff", "#d8f6ff"), th.gem("#7ee06a", "#dcffd2", 3), th.gem("#ff7ad0", "#ffdcf3", 4), th.espresso(), th.pick(), th.star(), th.star("#ff5da2")]
ICONS = [th.big_guitar(), th.strings(), th.amp(), th.wave(), th._icon(th.note("#ff5da2").resize((24, 24), 0)), th.shoes(), th.chalk(), th.scaled_icon(th.espresso()),
         th.scaled_icon(th.pick()), pe.head_icon(pe.MATI), pe.head_icon(pe.FILIPPO), pe.head_icon(pe.GARY), pe.head_icon(pe.DAVIDE), th.lasagna()]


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


def build():
    frames = range(FRAMES)
    return {
        "people": sheet([[pe.person(s, f) for f in frames] for s in PEOPLE], 48, 60, 57, .55),
        # At the party nobody is angry any more.
        "guests": sheet([[pe.person({**s, "angry": False}, f) for f in frames] for s in PEOPLE], 48, 60, 57, .55),
        "bosses": sheet([[pe.person(s, f, 2) for f in frames] for s in BOSSES], 96, 120, 116, .55),
        "crowd": sheet([[th.food(k, f, s) for f in frames] for k, s in CROWD], 48, 44, 41, .8),
        "items": grid(ITEMS, 16), "icons": grid(ICONS, 28),
        "floor": th.floor_tile(), "portico": th.portico(3), "portico_long": th.portico(5), "lamp": th.lamp(), "fountain": th.fountain(), "table": th.table(),
        "tower_tall": th.tower(150, 26, 4), "tower_short": th.tower(84, 28, -7), "plant": th.plant(), "scooter": th.scooter(), "moka": th.moka(), "cake": th.cake(), "cake_out": th.cake(False), "moon": th.moon(),
        "glow_lamp": th.glow(44), "glow_leo": th.glow(64, "#ffc478", ((1.0, 14), (0.74, 16), (0.5, 16))),
    }


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    made = build()
    for name, im in made.items():
        im.save(OUT / f"{name}.png", optimize=True)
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

"""Small pixel-drawing helpers shared by the art scripts."""
from PIL import Image, ImageDraw

INK = (29, 18, 48, 255)


def C(value, alpha=255):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4)) + (alpha,)


def new(w, h, color=(0, 0, 0, 0)):
    return Image.new("RGBA", (w, h), color)


def outline(im, ink=INK):
    """Adds a 1 px outline around everything opaque. The image grows by 1 px on each side."""
    w, h = im.size
    out = new(w + 2, h + 2)
    out.alpha_composite(im, (1, 1))
    src, dst = out.copy().load(), out.load()
    for y in range(h + 2):
        for x in range(w + 2):
            if src[x, y][3] == 0 and any(
                0 <= x + a < w + 2 and 0 <= y + b < h + 2 and src[x + a, y + b][3] > 200
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))
            ):
                dst[x, y] = ink
    return out


class Pen:
    """Draws in unscaled units; S multiplies the size, so bosses get real pixels, not blown-up ones."""

    def __init__(self, w, h, scale=1, ox=0, oy=0):
        self.im = new(w * scale, h * scale)
        self.d = ImageDraw.Draw(self.im)
        self.s, self.ox, self.oy = scale, ox, oy

    def _box(self, x0, y0, x1, y1):
        s = self.s
        return ((x0 + self.ox) * s, (y0 + self.oy) * s, (x1 + self.ox + 1) * s - 1, (y1 + self.oy + 1) * s - 1)

    def R(self, x0, y0, x1, y1, c):
        self.d.rectangle(self._box(x0, y0, x1, y1), fill=c)

    def RR(self, x0, y0, x1, y1, r, c):
        self.d.rounded_rectangle(self._box(x0, y0, x1, y1), r * self.s, fill=c)

    def E(self, x0, y0, x1, y1, c):
        self.d.ellipse(self._box(x0, y0, x1, y1), fill=c)

    def L(self, x0, y0, x1, y1, c, w=1):
        s = self.s
        h = s // 2
        self.d.line(((x0 + self.ox) * s + h, (y0 + self.oy) * s + h, (x1 + self.ox) * s + h, (y1 + self.oy) * s + h), fill=c, width=w * s)

    def P(self, pts, c):
        s = self.s
        self.d.polygon([((x + self.ox) * s, (y + self.oy) * s) for x, y in pts], fill=c)

"""Vehicle airlock of FB_BarrierAirlock: two barriers, one light each, loops, beams, badge readers."""
import math
import os
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from isoscene import Scene

GREY, DARK, POST, LIGHT = 0x59636F, 0x2B323C, 0x3C4653, 0xD9DEE5
SIDES = {"A": -6.0, "B": 6.0}
FONT = os.environ.get("ISO_FONT", "DejaVuSans-Bold.ttf")


def ground():
    s, w, h = 64, 28 * 64, 48 * 64
    im = Image.new("RGB", (w, h), (112, 122, 132))
    d = ImageDraw.Draw(im)
    p = lambda x, y: (int(round((x + 14) * s)), int(round((y + 24) * s)))
    r = lambda a, b, c, e, f: d.rectangle([p(a, b), p(c, e)], fill=f)
    r(-14, -24, -4.6, 24, (70, 84, 82))                         # grass
    r(4.9, -24, 14, 24, (70, 84, 82))
    for y in np.arange(-24, 24, 1.0):                           # paving
        d.line([p(-4.6, y), p(4.9, y)], fill=(94, 103, 113), width=2)
    for x in (-3.6, -2.8, 2.8, 3.8, 4.86):
        d.line([p(x, -24), p(x, 24)], fill=(94, 103, 113), width=2)
    r(-1.95, -24, 1.95, 24, (58, 64, 74))                       # road
    r(-1.95, -6, 1.95, 6, (66, 74, 88))
    white = (226, 230, 236)
    for x in (-1.75, 1.75):
        r(x - .06, -24, x + .06, 24, white)
    r(-5.9, .75, -4.55, 1.95, (112, 122, 132))                  # path to the booth
    for y in (-7.55, 7.55):
        r(-1.6, y - .17, 1.6, y + .17, white)
    r(-1.6, 4.15, 1.6, 4.35, white)
    r(-1.6, -4.35, 1.6, -4.15, white)
    for yc in SIDES.values():                                   # hatching under the arms
        m, c = Image.new("L", (w, h), 0), Image.new("L", (w, h), 0)
        for k in np.arange(-4, 4, .62):
            ImageDraw.Draw(m).polygon([p(k - 1.12, yc - .5), p(k - .88, yc - .5), p(k + .12, yc + .5), p(k - .12, yc + .5)], fill=255)
        ImageDraw.Draw(c).rectangle([p(-1.62, yc - .5), p(1.62, yc + .5)], fill=255)
        im.paste((222, 170, 60), (0, 0), Image.fromarray(np.minimum(np.array(m), np.array(c))))
    for a, b in ((-6.95, -5.05), (5.05, 6.95), (-3.2, 3.2)):    # saw cuts of the loops
        d.rounded_rectangle([p(-1.15, a), p(1.15, b)], radius=18, outline=(30, 34, 42), width=5)
    for t, y in (("A", -10.6), ("B", 10.6)):
        f = ImageFont.truetype(FONT, int(1.9 * s))
        b = f.getbbox(t)
        m = Image.new("L", (b[2] - b[0] + 20, b[3] - b[1] + 20), 0)
        ImageDraw.Draw(m).text((10 - b[0], 10 - b[1]), t, font=f, fill=235)
        m = Image.fromarray(np.array(m).T)
        im.paste(white, (p(0, y)[0] - m.width // 2, p(0, y)[1] - m.height // 2), m)
    rng = np.random.default_rng(3)
    a = np.array(im).astype(np.float32)
    n = cv2.GaussianBlur(rng.normal(0, 1, (h, w)).astype(np.float32), (0, 0), 1.0)
    big = cv2.GaussianBlur(cv2.resize(rng.normal(0, 1, (h // 32, w // 32)).astype(np.float32), (w, h), interpolation=cv2.INTER_CUBIC), (0, 0), 14) * 1.6
    a *= (1 + .06 * n + .035 * big)[..., None]
    a *= 1 - (np.exp(-((np.abs(np.arange(w) / s - 14) - .78) / .22) ** 2) * .13)[None, :, None]
    return np.clip(a, 0, 255).astype(np.uint8)


def fence(s, axis, at, a, b, h):
    n = math.ceil((b - a) / 1.5)
    box = lambda u, z, hu, hz, c, r: s.box(at, u, z, .022 if hu > .1 else hu, hu, hz, c, r=r) if axis == 1 else s.box(u, at, z, hu, .022 if hu > .1 else hu, hz, c, r=r)
    for i in range(n + 1):
        box(a + i * (b - a) / n, h / 2, .035, h / 2, POST, .01)
    for z in (.12, .12 + h - .18):
        box((a + b) / 2, z, (b - a) / 2, .022, POST, .008)
    u = a + .15
    while u < b:
        box(u, h / 2, .009, h / 2 - .08, 0x4B5664, .002)
        u += .15


def tree(s, x, y, k, c):
    s.cyl(x, y, .55 * k, 2, .07 * k, .55 * k, 0x6B5443)
    for dx, dy, z, r in ((0, 0, 1.75, .85), (.42, .30, 1.40, .55), (-.40, .32, 1.45, .58), (.2, -.38, 1.5, .56), (-.05, .1, 2.25, .55)):
        s.ball(x + dx * k, y + dy * k, z * k, r * k, c)


def arm(s, y, deg):
    k = dict(turn=-deg, about=(0, 1, 0), pivot=(-2.75, y + .24, 1.02))
    s.cyl(-2.75, y + .24, 1.02, 1, .15, .06, DARK)
    s.box(-3.05, y + .24, 1.02, .36, .05, .10, 0x3A424E, r=.03, **k)
    s.box(-.13, y + .24, 1.02, 2.48, .04, .075, 0xEEF1F4, r=.03, stripe=.42, color2=0xC8222B, spec=.3, **k)


def make(out, spp=48, centre=(742, 506), scale=50., size=(1920, 1080)):
    s = Scene(out, size=size, centre=centre, scale=scale, spp=spp)
    s.sun((.55, -.62, .62), (2.05, 1.62, 1.20))
    s.ground(ground(), -14, -24, 64)
    s.id = 1
    for x in (-2.03, 2.03):
        s.box(x, 0, .06, .09, 26, .06, 0x9AA4B0, r=.03)
    for y in SIDES.values():
        s.id = 2
        s.box(-2.75, y, .05, .34, .28, .05, GREY, r=.02)
        s.box(-2.75, y, .62, .24, .19, .56, LIGHT, r=.06, spec=.3)
        s.box(-2.75, y, 1.19, .27, .22, .03, DARK, r=.02)
        s.box(-2.505, y, .62, .008, .12, .30, DARK, r=.004)
        s.box(2.32, y, .45, .05, .05, .45, GREY, r=.015)
        for e in (-.09, .09):
            s.box(2.32, y + e, .93, .05, .02, .10, GREY)
    for y in (-6.62, 6.62):
        s.id = 4
        for x in (-2.2, 2.2):
            s.box(x, y, .40, .055, .055, .40, DARK, r=.02)
            s.box(x, y, .80, .065, .065, .02, GREY)
    for k, y in enumerate((-7.45, 7.45)):
        s.id = 3
        s.box(-2.72, y, .04, .20, .20, .04, GREY, r=.02)
        s.cyl(-2.72, y, 1.05, 2, .075, 1.0, DARK)
        s.cyl(-2.72, y, 2.62, 2, .17, .62, 0x1E242C)
        s.cyl(-2.72, y, 3.26, 2, .19, .03, GREY)
        s.id = 20 + k
        s.cyl(-2.72, y, 2.92, 2, .178, .19, 0x4A1A1E)
        s.id = 30 + k
        s.cyl(-2.72, y, 2.36, 2, .178, .19, 0x16402C)
    s.id = 5
    for x, y in ((-2.4, -9.55), (2.4, 9.55)):
        s.box(x, y, .55, .05, .05, .55, GREY, r=.02)
        s.box(x, y, 1.18, .13, .09, .20, DARK, r=.04)
        s.box(x + (.131 if x < 0 else -.131), y, 1.24, .004, .05, .06, 0x38BDF8, emit=1.4, r=.003)
        s.box(x, y + .091, 1.24, .07, .004, .07, 0x38BDF8, emit=1.1, r=.003)
    s.id = 6
    fence(s, 1, -4.4, -6, .75, 1.9)
    fence(s, 1, -4.4, 1.95, 6, 1.9)
    fence(s, 1, 4.5, -6, 6, 1.15)
    for y in SIDES.values():
        fence(s, 0, y, -13, -3.25, 1.9)
        fence(s, 0, y, 2.75, 13, 1.15)
    s.id = 13                                                   # gate in front of the booth
    for y in (.80, 1.90):
        s.box(-4.4, y, 1.0, .05, .05, 1.0, GREY)
    s.box(-4.4, 1.35, 1.02, .02, .48, .90, 0x5F7F9E)
    s.box(-4.36, 1.0, 1.05, .03, .05, .04, LIGHT)
    s.id = 8
    for y in (-2.9, 3.4):
        s.cyl(-3.7, y, 2.6, 2, .05, 2.6, POST)
        s.box(-3.15, y, 5.2, .60, .05, .03, POST, r=.02)
        s.box(-2.75, y, 5.155, .26, .10, .015, 0xFFFFFF, emit=6.0, glow=0xFFE8C8, r=.005)
        s.lamp(-2.75, y, 4.95, (7.6, 5.6, 3.3))
    s.id = 9                                                    # guard booth
    s.box(-7.2, 0, .08, 1.45, 2.3, .08, 0x8A94A0, r=.03)
    s.box(-7.2, 0, .55, 1.25, 2.1, .42, 0xB9C2CC, r=.03)
    s.box(-7.2, 0, 2.62, 1.55, 2.45, .10, DARK, r=.05)
    s.box(-7.2, 0, 2.76, 1.2, 2.05, .06, GREY, r=.03)
    for i in (-1, 1):
        for j in (-1, 0, 1):
            s.box(-7.2 + i * 1.17, j * 1.99, 1.72, .065, .065, .80, DARK)
    s.box(-7.2, 0, 1.72, 1.17, 1.99, .78, 0x2A3B4D, spec=1.4, emit=1.25, glow=0xFFCFA0, r=.02)
    s.box(-5.94, 1.35, 1.25, .02, .45, 1.13, 0x3A424E)
    s.box(-7.0, .55, 2.95, .42, .55, .16, 0xB8C0CA, r=.05)
    s.box(-6.4, -1.0, 2.9, .03, .03, .45, POST)
    s.id = 11
    for k in range(4):
        s.cyl(2.75, -3.3 + k * 2.2, .35, 2, .07, .35, GREY)
        s.cyl(2.75, -3.3 + k * 2.2, .62, 2, .073, .05, 0xE8B23C)
    s.id = 7
    a, b, c, d = 0x4A7468, 0x5A8576, 0x436A62, 0x507C6E
    for t in ((-10.3, -9.4, 1.5, a), (-8.4, -12.2, 1.2, b), (-6.6, -8.8, 1.05, c), (-10.8, 3.6, 1.45, d), (-9.6, 9.6, 1.5, a), (-7.0, 11.6, 1.15, b),
              (-11, -3.6, 1.6, c), (-6.7, 8.2, .95, d), (7.6, -10.4, .95, b), (8.6, -2.2, 1.0, a), (7.4, 3.4, .85, d), (8.2, 10.2, 1.0, c)):
        tree(s, *t)
    s.box(6.2, 0, .18, .45, 2.6, .18, 0x8A94A0, r=.05)
    for i in range(9):
        s.ball(6.2 + (.12 if i % 2 else -.12), -2.2 + i * .55, .48, .26, b if i % 3 else 0x6E9684)

    def fog(x, y):
        dx = np.maximum(np.maximum(-9.6 - x, x - 5.4), 0) / 4.6
        return np.hypot(dx, np.maximum(np.abs(y) - 11.8, 0) / 4.6)
    s.fog(fog)
    return s


def pictures(s):
    s.background()
    s.id = 50
    for n, y in SIDES.items():                                  # arms, one picture every 5 degrees
        px, py = s.at(-2.75, y, 1.02)
        box, wo = (int(px) - 215, int(py) - 265, 300, 440), None
        for k in range(19):
            wo = s.sprite("arm%s_%02d" % (n, k), s.parts(lambda: arm(s, y, k * 5)), box, wo, ids=(50, 50))
    # vehicles, drawn in the dark end of the road where the ground is plain, moved by the visualization
    px, py = s.at(0, -17)
    box = (int(round(px)) - 230, int(round(py)) - 190, 460, 330)
    fog, s.fog_fn = s.fog_fn, None
    wo = s.render(box, spp=2 * s.spp)
    for van, n, l, col in ((0, "car", 2.4, 0x2F78E0), (1, "van", 2.9, 0xE9EDF1)):
        for t, d in (("ab", 1), ("ba", -1)):
            x = s.parts(lambda: s.vehicle(van, -17., d, col))
            for e in (-.62, .62):                               # head lights
                x.append(s.lamp(e, -17 + d * (l + 1.0), .55, (1.5, 1.35, 1.05)))
                s.lamps.pop()
            s.sprite("%s_%s" % (n, t), x, box, wo, ids=(50, 50), spp=2 * s.spp)
            ox, oy = s.at(0, 0)
            s.meta["%s_%s" % (n, t)] = (int(round(ox)) - 230, int(round(oy)) - 190, 460, 330)    # place for y = 0
    s.fog_fn = fog
    for k, n in enumerate(SIDES):
        px, py = s.at(-2.72, -7.45 if n == "A" else 7.45, 2.64)
        box = (int(px) - 75, int(py) - 85, 150, 170)
        s.glow("light%s_r" % n, 0xFF3B3D, mask=s.ids(box, 20 + k), near=(5, .75), far=(20, 1.0), core=.35)
        s.glow("light%s_g" % n, 0x29F285, mask=s.ids(box, 30 + k), near=(5, .75), far=(20, 1.0), core=.35)
        y = SIDES[n]
        s.glow("badge%s" % n, 0x29F285, point=(-2.4 if n == "A" else 2.4, -9.55 if n == "A" else 9.55, 1.2), size=(7, 10), far=(15, 1.2))
        s.glow("beacon%s_move" % n, 0xFFB32E, point=(-2.75, y, 1.32), far=(16, 1.2), core=.45)
        s.glow("beacon%s_fault" % n, 0xFF3B3D, point=(-2.75, y, 1.32), far=(16, 1.2), core=.45)
        b = -6.62 if n == "A" else 6.62
        for t, c in (("ok", 0xFF4D52), ("cut", 0xFFB32E)):
            s.outline("beam%s_%s" % (n, t), [(-2.13, b, .66), (2.13, b, .66)], c, closed=False, width=2, pad=14)

    def loop(a, b, x=1.15, r=.28):
        return [(cx + r * math.cos(t), cy + r * math.sin(t)) for cx, cy, t0 in ((x - r, b - r, 0), (-x + r, b - r, 90), (-x + r, a + r, 180), (x - r, a + r, 270)) for t in [math.radians(t0 + 15 * q) for q in range(7)]]
    s.outline("loopA", loop(-6.95, -5.05), 0x38C7FF)
    s.outline("loopB", loop(5.05, 6.95), 0x38C7FF)
    s.outline("loopIn", loop(-3.2, 3.2), 0x38C7FF)
    s.veil("fogA", (0, 72, 600, 388))
    s.veil("fogB", (890, 505, 600, 375))
    return s.finish()


if __name__ == "__main__":
    pictures(make(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 8))

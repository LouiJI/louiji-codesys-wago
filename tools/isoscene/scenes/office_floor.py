"""Office floor of FB_LightZone and FB_Shutter: three zones along a facade, roof removed."""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from isoscene import Scene

DARK, WHITE = 0x2B323C, 0xE4E8EC
ZONES = {1: (-7.0, -2.6), 2: (-2.6, 2.4), 3: (2.4, 7.0)}      # meeting room, open space, office
WINDOWS = {1: (-5.9, -3.7), 2: (-1.5, 1.3), 3: (3.6, 5.8)}
WX, WH = .85, (.95, 2.45)                                    # half width, bottom and top
LAMPS = {1: [(-2.4, -4.8)], 2: [(-3.2, -1.4), (-3.2, 1.2), (-.6, -1.4), (-.6, 1.2)], 3: [(-2.4, 4.7)]}


def floor():
    s = 64
    im = Image.new("RGB", (14 * s, 18 * s), (112, 100, 86))
    d = ImageDraw.Draw(im)
    p = lambda x, y: (int((x + 7) * s), int((y + 9) * s))
    rng = np.random.default_rng(6)
    for i, x in enumerate(np.arange(-7, 7, .22)):              # wooden floor
        y = -9 + rng.uniform(0, 1.6)
        while y < 9:
            c = int(rng.uniform(-9, 9))
            d.rectangle([p(x, y - 1.6), p(x + .22, y)], fill=(118 + c, 105 + c, 90 + c), outline=(98, 87, 74))
            y += 1.6
    d.rectangle([p(-5, -7), p(3, -2.6)], fill=(74, 88, 104))   # carpet of the meeting room
    for k in np.arange(-5, 3, .5):
        d.line([p(k, -7), p(k, -2.6)], fill=(68, 82, 97))
    d.rounded_rectangle([p(-3.9, 3.5), p(-.9, 6.1)], radius=20, fill=(92, 104, 112))
    return np.array(im)


def table(s, x, y, hx, hy, top=0xC9A97C):
    s.box(x, y, .73, hx, hy, .025, top, r=.02)
    for a in (-1, 1):
        for b in (-1, 1):
            s.box(x + a * (hx - .08), y + b * (hy - .08), .35, .025, .025, .35, DARK)


def chair(s, x, y, dx, dy, c=0x3E5872):
    s.box(x, y, .45, .21, .21, .035, c, r=.03)
    s.box(x + dx * .20, y + dy * .20, .72, .21 if dy else .03, .21 if dx else .03, .22, c, r=.03)
    s.cyl(x, y, .22, 2, .03, .22, DARK)
    s.cyl(x, y, .03, 2, .20, .02, DARK)


def screen(s, x, y):
    """Monitor and keyboard, the user sits at x+."""
    s.box(x - .12, y, 1.05, .015, .28, .17, DARK, r=.01)
    s.box(x - .10, y, 1.05, .006, .26, .15, 0x3C6E9E, emit=.35)
    s.cyl(x - .13, y, .82, 2, .02, .08, DARK)
    s.box(x + .15, y, .765, .07, .20, .008, 0x59636F)


def person(s, x, y, c, sit=True):
    h = 0 if sit else .38
    s.box(x, y, .78 + h, .13, .19, .28, c, r=.10)
    s.ball(x, y, 1.24 + h, .125, 0xE2B79A)
    s.ball(x + .02, y, 1.28 + h, .128, 0x4A3728 if c != 0xC8743A else 0x20242A)
    if sit:
        s.box(x - .18, y, .54, .20, .15, .07, 0x2B3646, r=.06)
    else:
        s.box(x, y, .45, .10, .14, .45, 0x2B3646, r=.06)


PEOPLE = {1: [(-3.55, -4.8, 0x4A78B5), (-1.25, -4.8, 0xC8743A)], 2: [(-1.95, -1.3, 0x5A8576), (-1.95, 1.1, 0x8A5A9E), (.95, -1.3, 0xB03A34)], 3: [(-3.3, 4.8, 0x4A78B5)]}


def luminaire(s, x, y, emit=0.):
    s.box(x, y, 2.42, .62, .07, .022, 0xFFF1D8 if emit else 0xC9D0D8, r=.01, emit=emit, glow=0xFFE2B4 if emit else None)


def shutter(s, y, down):
    """down: 0 up .. 1 closed, slats in front of the glass."""
    z = WH[1]
    n = int(round(down * 15))
    for k in range(n):
        s.box(-4.93, y, z - .05 - k * .10, .015, WX - .02, .044, 0x9AA7B6 if k % 2 else 0x8C99A9, r=.005)


def make(out, spp=32, centre=(700, 650), scale=80., size=(1920, 1080)):
    s = Scene(out, size=size, centre=centre, scale=scale, spp=spp)
    s.sun((.5, .4, .8), (.36, .38, .48))
    s.sky(.34)
    s.ground(floor(), -7, -9, 64)
    s.id = 1
    # facade with openings, end wall, low inner walls
    ys = [-7.0] + [v for z in WINDOWS.values() for w in z for v in (w - WX, w + WX)] + [7.0]
    for a, b in zip(ys[::2], ys[1::2]):
        s.box(-5.1, (a + b) / 2, 1.45, .1, (b - a) / 2, 1.45, 0xAEB7C2)
    for z in WINDOWS.values():
        for w in z:
            s.box(-5.1, w, WH[0] / 2, .1, WX, WH[0] / 2, 0xAEB7C2)
            s.box(-5.1, w, (WH[1] + 2.9) / 2, .1, WX, (2.9 - WH[1]) / 2, 0xAEB7C2)
    s.box(-5.1, 0, 2.93, .13, 7.15, .035, 0x3C4653)
    s.box(-1.2, -7.1, 1.45, 4.0, .1, 1.45, 0x9AA4B0)
    s.box(-1.2, -7.1, 2.93, 4.0, .13, .035, 0x3C4653)
    s.id = 2
    for z in WINDOWS.values():
        for w in z:
            s.box(-5.06, w, sum(WH) / 2, .02, WX, .75, 0x32506E, emit=.55)
            for a in (-WX, 0, WX):
                s.box(-4.98, w + a, sum(WH) / 2, .035, .03, .75, WHITE)
            for a in WH:
                s.box(-4.97, w, a, .05, WX + .03, .03, WHITE)
            s.box(-4.90, w, WH[0] - .05, .14, WX + .06, .02, WHITE)
            s.box(-4.92, w, WH[1] + .10, .07, WX + .05, .07, 0x7C8794, r=.02)
            s.box(-4.90, w, .35, .06, .62, .22, WHITE, r=.02)
    # glass partitions
    s.id = 3
    for y in (-2.6, 2.4):
        s.box(-2.2, y, 1.15, 2.75, .02, 1.10, 0x9FC6E0, alpha=.16, spec=.8)
        s.box(-2.2, y, 2.27, 2.78, .035, .025, DARK)
        s.box(-2.2, y, .03, 2.78, .035, .03, DARK)
        for x in (-4.95, -2.2, .55):
            s.box(x, y, 1.15, .03, .035, 1.12, DARK)
    # luminaires, off
    s.id = 4
    for z in LAMPS.values():
        for x, y in z:
            luminaire(s, x, y)
            for a in (-.5, .5):
                s.box(x + a, y, 2.65, .004, .004, .21, DARK)
    # meeting room
    s.id = 5
    table(s, -2.4, -4.8, .95, .62, 0xD9DEE5)
    for x in (-3.0, -2.4, -1.8):
        chair(s, x, -5.75, 0, -1)
        chair(s, x, -3.85, 0, 1)
    chair(s, -3.6, -4.8, -1, 0)
    chair(s, -1.2, -4.8, 1, 0)
    s.box(-1.9, -6.97, 1.75, .95, .03, .55, DARK, r=.02)
    s.box(-1.9, -6.935, 1.75, .90, .006, .50, 0x274B72, emit=.35)
    # open space: two rows of desks
    for x in (-2.6, .3):
        for y in (-1.3, 1.1):
            table(s, x, y, .42, .85)
            screen(s, x - .05, y)
            chair(s, x + .68, y, 1, 0, 0x46586C)
        s.box(x - .44, -.1, .95, .02, 1.95, .24, 0x5A7A8C, r=.02)
    # office
    table(s, -2.6, 4.8, .45, .95, 0x9A7450)
    s.box(-2.45, 4.8, 1.05, .015, .28, .17, DARK, r=.01)
    s.box(-2.60, 4.8, .765, .07, .20, .008, 0x59636F)
    chair(s, -3.35, 4.8, -1, 0, 0x2B3646)
    chair(s, -1.7, 4.4, 1, 0)
    chair(s, -1.7, 5.3, 1, 0)
    s.box(-4.72, 6.6, .95, .20, .32, .95, 0x9A7450, r=.01)
    # plants, coffee corner, control cabinet, sensors
    def plant(x, y, k=1.):
        s.cyl(x, y, .2 * k, 2, .17 * k, .2 * k, 0xDCE2E8)
        rng = np.random.default_rng(int(abs(x * 10 + y * 100)))
        for _ in range(9):
            s.ball(x + rng.uniform(-.2, .2) * k, y + rng.uniform(-.2, .2) * k, (.62 + rng.uniform(-.12, .35)) * k, rng.uniform(.10, .18) * k, (0x4A7468, 0x5A8576, 0x3F6A58)[int(rng.integers(3))])
    plant(-4.55, -6.5, 1.25)
    plant(-4.55, 2.85, 1.1)
    plant(1.6, -6.4, 1.2)
    plant(-4.5, -.1, 1.0)
    s.box(.4, -6.83, .45, .8, .17, .45, WHITE, r=.01)
    s.box(.4, -6.83, .92, .84, .20, .02, 0x9A7450)
    s.box(.15, -6.85, 1.10, .14, .12, .16, DARK, r=.02)
    s.id = 30
    for y, z in ((-4.8, 1), (-.1, 2), (4.7, 3)):
        s.cyl(-4.93, WINDOWS[z][1] + 1.06, 1.35, 0, .045, .02, WHITE)

    def fog(x, y):
        dx, dy = np.maximum(x - 1.6, 0) / 1.1, np.maximum(y - 6.4, 0) / 1.1
        return np.where((x < -5.0) | (y < -7.0), 1, np.hypot(dx, dy))
    s.fog(fog, floor_only=True)
    return s


def pictures(s):
    s.background()
    s.id = 60
    roof = s.parts(lambda: s.box(-1.5, 0, 3.05, 3.7, 7.4, .05, 0x808080, alpha=-1.))     # stops the sun, not seen
    for z, (a, b) in ZONES.items():
        box = s.around([(-5, a - 1.2, 0), (2.4, a - 1.2, 0), (-5, b + 1.2, 0), (2.4, b + 1.2, 0), (-5, a, 2.7), (-5, b, 2.7)], 20)
        # electric light, 4 strengths
        wo = None
        for k in range(4):
            f = (k + 1) / 4
            s.id = 50
            x = s.parts(lambda: [luminaire(s, u, v, .8 + 2.2 * f) for u, v in LAMPS[z]])
            for u, v in LAMPS[z]:
                x.append(s.lamp(u, v, 2.25, (1.0, .80, .54), (5.6 if len(LAMPS[z]) == 1 else 3.2) * f ** 1.2))
                s.lamps.pop()
            wo = s.overlay("light%d_%d" % (z, k + 1), x, box, wo, half=True)
        # sun through the windows, 3 strengths
        for k in range(3):
            f = (k + 1) / 3
            keep = s.head
            s.head = s.head + ["sun -0.62 -0.20 0.60 %f %f %f" % (2.6 * f + .1, 2.2 * f + .1, 1.6 * f + .13)]
            glass = [o for o in s.objs if o.startswith("obj 0 2 ") and " 32506e " in o]
            others = [g for g in glass if not a < float(g.split()[4]) < b]
            wall = s.parts(lambda: [s.box(-5.06, float(g.split()[4]), 1.70, .021, WX, .75, 0x32506E, emit=.55) for g in others])
            sky = s.parts(lambda: [s.box(-5.20, w, 1.70, .01, WX, .75, 0xBFDDF5, emit=.4 + .9 * f, alpha=.999) for w in WINDOWS[z]])
            s.overlay("sun%d_%d" % (z, k + 1), wall + sky + roof, box, wo, hide=glass, half=True)
            s.head = keep
        # shutters, 11 positions
        wo, box2 = None, s.around([(-5, WINDOWS[z][0] - WX, WH[0]), (-5, WINDOWS[z][1] + WX, WH[0]), (-5, WINDOWS[z][0] - WX, WH[1]), (-5, WINDOWS[z][1] + WX, WH[1])], 12)
        for k in range(1, 11):
            s.id = 51
            wo = s.sprite("shutter%d_%02d" % (z, k), s.parts(lambda: [shutter(s, w, k / 10) for w in WINDOWS[z]]), box2, wo, ids=(51, 51), light=False)
        # people, drawn with the lights half on: they are shown over the light pictures
        s.id = 52
        keep = list(s.lamps)
        for u, v in LAMPS[z]:
            s.lamp(u, v, 2.25, (1.0, .80, .54), 2.6 if len(LAMPS[z]) == 1 else 1.5)
        p = s.parts(lambda: [person(s, x, y, c) for x, y, c in PEOPLE[z]])
        s.sprite("people%d" % z, p, s.around([(x + u, y + v, h) for x, y, _ in PEOPLE[z] for u in (-.6, .6) for v in (-.6, .6) for h in (0, 1.5)], 10), ids=(52, 52), light=False)
        s.lamps = keep
        s.glow("presence%d" % z, 0x34D399, point=(-4.9, WINDOWS[z][1] + 1.06, 1.35), size=(5, 5), near=(4, .8), far=(11, 1.0))
    return s.finish()


if __name__ == "__main__":
    pictures(make(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 8))

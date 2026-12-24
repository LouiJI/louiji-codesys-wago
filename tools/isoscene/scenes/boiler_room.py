"""Boiler room of FB_BoilerRoom: two boilers, pump, header, cabinet, window."""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from isoscene import Scene

BOILERS = {1: -3.6, 2: -0.7}
RED, BLUE, STEEL, DARK = 0xC2574A, 0x4A78B5, 0xAEB7C2, 0x2B323C


def floor():
    s = 64
    im = Image.new("RGB", (12 * s, 18 * s), (96, 106, 118))
    d = ImageDraw.Draw(im)
    p = lambda x, y: (int((x + 6) * s), int((y + 9) * s))
    for k in np.arange(-6, 6.1, 1.5):
        d.line([p(k, -9), p(k, 9)], fill=(84, 93, 104), width=2)
    for k in np.arange(-9, 9.1, 1.5):
        d.line([p(-6, k), p(6, k)], fill=(84, 93, 104), width=2)
    for a, b, c, e in ((-4.75, -4.75, -1.55, .45), (-3.75, 2.75, -1.55, 5.0)):
        d.rectangle([p(a, b), p(c, e)], outline=(214, 170, 70), width=5)
    d.rectangle([p(-1.1, -6.2), p(-.9, 6.2)], fill=(58, 66, 76))
    a = np.array(im).astype(np.float32) * (1 + .02 * np.random.default_rng(2).normal(0, 1, (18 * s, 12 * s, 1)))
    return np.clip(a, 0, 255).astype(np.uint8)


def supply():
    return [[(-3.0, y, 2.05), (-3.0, y, 2.42), (-3.0, 1.7, 2.42)] for y in BOILERS.values()], [(-3.0, 1.7, 2.42), (-3.0, 1.7, 1.15), (-3.0, 6.0, 1.15), (-4.95, 6.0, 1.15)]


def back():
    main = [(-4.95, 5.35, .5), (-2.2, 5.35, .5), (-2.2, 1.0, .5), (-2.2, -3.6, .5)]
    return main, [[(-2.2, y, .5), (-2.55, y, .5)] for y in BOILERS.values()]


def make(out, spp=32, centre=(662, 645), scale=80., size=(1920, 1080)):
    s = Scene(out, size=size, centre=centre, scale=scale, spp=spp)
    s.sun((.42, .30, .80), (.95, .84, .74))
    s.sky(.50)
    s.ground(floor(), -6, -9, 64)
    # room
    s.id = 1
    s.box(-5.1, 0, 1.55, .1, 7.1, 1.55, 0x8D99A6)
    s.box(-1.4, -7.1, 1.55, 3.7, .1, 1.55, 0x7F8B99)
    s.box(-5.1, 0, 3.13, .13, 7.15, .04, 0x3C4653)
    s.box(-1.4, -7.1, 3.13, 3.7, .13, .04, 0x3C4653)
    s.box(-4.97, 0, .08, .03, 7.0, .08, 0x59636F)
    s.box(-1.4, -6.97, .08, 3.6, .03, .08, 0x59636F)
    # boilers, front towards x+
    for n, y in BOILERS.items():
        s.id = 2
        s.box(-3.45, y, .08, .95, .78, .08, 0x59636F, r=.02)
        s.box(-3.45, y, 1.10, .85, .70, .94, 0xDCE2E8, r=.07, spec=.3)
        s.box(-3.45, y, 1.78, .862, .712, .035, 0x2F6FB5, r=.01)
        s.box(-2.59, y, .95, .02, .50, .52, 0x353D48, r=.01)
        s.box(-2.565, y, 1.93, .012, .26, .07, 0x161D27, r=.005, spec=.6)
        s.box(-2.45, y, 1.02, .13, .20, .20, 0x59636F, r=.04)
        s.cyl(-2.31, y, 1.02, 0, .115, .02, DARK)
        s.id = 20 + n
        s.cyl(-2.295, y, 1.02, 0, .085, .012, 0x14181F, spec=.5)
        s.id = 30 + n
        s.box(-2.55, y + .13, 1.93, .006, .07, .035, 0x1A3A2A)
    # flue
    s.id = 3
    for y in BOILERS.values():
        s.cyl(-3.75, y, 2.45, 2, .15, .42, STEEL, spec=.5)
        s.cyl(-3.75, y, 2.10, 2, .19, .05, 0x7C8794, spec=.5)
    s.cyl(-3.75, -3.8, 2.86, 1, .19, 3.2, STEEL, spec=.5)
    s.ball(-3.75, -.7, 2.86, .19, STEEL, spec=.5)
    for y in (-5.8, -2.1):
        s.cyl(-3.75, y, 2.86, 1, .205, .04, 0x7C8794, spec=.5)
    # gas line and solenoid valve
    s.id = 4
    s.pipe([(-4.88, -6.95, 2.62), (-4.88, -.7, 2.62)], .045, 0xD9B23C)
    for y in BOILERS.values():
        s.pipe([(-4.88, y, 2.62), (-4.88, y, 2.3), (-4.35, y, 2.3)], .04, 0xD9B23C)
    s.box(-4.85, -5.9, 2.62, .10, .15, .10, 0x3A424E, r=.02)
    s.id = 35
    s.box(-4.85, -5.9, 2.80, .07, .07, .08, 0x59636F, r=.02)
    # heating pipes
    s.id = 5
    branches, main = supply()
    for b in branches:
        s.pipe(b, .065, RED, spec=.2)
    s.pipe(main, .075, RED, spec=.2)
    m, br = back()
    s.id = 6
    s.pipe(m, .075, BLUE, spec=.2)
    for b in br:
        s.pipe(b, .06, BLUE, spec=.2)
    s.id = 7
    # valves, pump, separator, thermometer, vessel
    for y in BOILERS.values():
        s.cyl(-3.0, y, 2.24, 2, .10, .05, DARK)
        s.cyl(-2.88, y, 2.24, 0, .025, .12, 0xC8222B)
    s.cyl(-3.0, 1.7, 1.75, 2, .20, .42, 0x4A5663, spec=.3)
    s.cyl(-3.0, 1.7, 2.18, 2, .12, .03, STEEL)
    s.cyl(-3.0, 3.85, 1.15, 1, .19, .20, 0x2F6FB5, spec=.3)
    s.cyl(-2.72, 3.85, 1.15, 0, .15, .16, 0x39434F, spec=.3)
    s.cyl(-3.0, 3.55, 1.15, 1, .13, .025, STEEL)
    s.cyl(-3.0, 4.15, 1.15, 1, .13, .025, STEEL)
    s.box(-3.0, 3.85, .45, .10, .10, .45, 0x59636F)
    for y in (2.6, 5.0):
        s.cyl(-3.0, y, 1.15, 1, .12, .06, DARK)
        s.box(-3.0, y, 1.36, .02, .10, .02, 0xC8222B)
    s.cyl(-4.3, 3.6, .75, 2, .42, .48, 0xB03A34, spec=.35)
    s.ball(-4.3, 3.6, 1.23, .42, 0xB03A34, spec=.35)
    s.cyl(-4.3, 3.6, .14, 2, .30, .14, 0x59636F)
    s.pipe([(-4.3, 3.6, .5), (-4.3, 5.35, .5)], .035, BLUE)
    s.id = 36
    s.cyl(-2.545, 3.85, 1.15, 0, .07, .012, 0x20303C)
    # control cabinet on the wall y-
    s.id = 8
    s.box(-.25, -6.78, 1.25, .80, .20, 1.05, 0xB9C2CC, r=.02, spec=.2)
    s.box(-.25, -6.575, 1.25, .70, .008, .95, 0x1C2530, r=.004, spec=.7)
    for z in (1.85, 1.35, .80):
        s.box(-.25, -6.565, z - .14, .62, .006, .018, 0x8A94A0)
    s.box(.62 - 1.25, -6.56, 1.85, .16, .012, .11, 0x3E8E4E)
    for k in range(9):
        s.box(.86 - 1.25 + k * .075, -6.56, 1.85, .030, .010, .11, (0xE4E8EC, 0xE4E8EC, 0x4A78B5, 0xD98A2B)[k % 4])
    for k in range(8):
        s.box(.50 - 1.25 + k * .14, -6.56, 1.35, .055, .010, .09, 0xD4DAE0 if k % 3 else 0x39434F)
    for k in range(18):
        s.box(.44 - 1.25 + k * .066, -6.56, .80, .026, .010, .05, 0x8A94A0 if k % 2 else 0xD9B23C)
    s.id = 37
    s.box(.62 - 1.25, -6.545, 1.92, .10, .004, .012, 0x1A3A2A)
    # emergency stop, extinguisher, window, door
    s.id = 9
    s.box(-1.45, -6.95, 1.35, .13, .05, .17, 0xE2B93B, r=.02)
    s.id = 38
    s.cyl(-1.45, -6.87, 1.35, 1, .075, .05, 0xC8222B)
    s.id = 9
    s.cyl(-1.95, -6.75, .42, 2, .12, .32, 0xC8222B, spec=.4)
    s.cyl(-1.95, -6.75, .80, 2, .05, .07, DARK)
    s.box(1.42, -6.98, 1.75, .72, .03, .70, 0xE4E8EC)
    s.id = 40
    s.box(1.42, -6.945, 1.75, .65, .006, .62, 0x6E8CAE, emit=.55)
    s.id = 9
    s.box(1.42, -6.93, 1.75, .025, .02, .66, 0xE4E8EC)
    s.box(1.42, -6.91, 1.03, .78, .08, .03, 0xC9D0D8)
    # bench and toolbox
    s.box(1.15, -5.9, .82, .75, .35, .03, 0x8A6F52, r=.01)
    for a in (-.78, .78):
        for b in (-.28, .28):
            s.box(1.15 + a * .85, -5.9 + b, .40, .03, .03, .40, 0x3C4653)
    s.box(1.4, -5.9, .97, .26, .14, .11, 0xB03A34, r=.02)
    s.cyl(1.4, -5.9, 1.11, 0, .015, .16, DARK)
    # round lamps on the wall
    for x in (-3.0,):
        s.lamp(x, -6.3, 2.7, (1.0, .82, .6), 2.2)
    s.lamp(.6, 1.5, 3.4, (1.0, .86, .68), 3.6)
    s.lamp(-1.2, -2.5, 3.6, (1.0, .86, .68), 3.4)
    s.lamp(-2.0, 4.5, 3.4, (1.0, .86, .68), 3.0)

    def fog(x, y):
        dx, dy = np.maximum(x - 1.4, 0) / 1.0, np.maximum(y - 6.0, 0) / 1.1
        return np.where((x < -5.0) | (y < -7.0), 1, np.hypot(dx, dy))
    s.fog(fog, floor_only=True)
    return s


def pictures(s):
    """Everything that moves or lights up."""
    s.background()
    for n, y in BOILERS.items():
        # flame behind the sight glass, three pictures, with its light on the floor
        box = s.around([(-2.6, y - .9, 0), (-1.0, y + .9, 0), (-2.6, y, 2.0)], 30)
        wo = None
        for k, (f, r) in enumerate(((3.4, .075), (4.4, .085), (3.8, .070))):
            s.id = 50
            x = s.parts(lambda: s.cyl(-2.285, y, 1.02, 0, r, .012, 0xFF7A1E, emit=f))
            wo = s.overlay("flame%d_%d" % (n, k), x + [s.lamp(-2.0, y, 1.0, (1.0, .42, .10), 1.6 + .35 * (k % 2))], box, wo)
            s.lamps.pop()
        s.glow("run%d" % n, 0x34D399, point=(-2.54, y + .13, 1.93), size=(5, 4), near=(4, .8), far=(11, 1.0))
        s.glow("fault%d" % n, 0xF8545A, point=(-2.54, y + .13, 1.93), size=(6, 5), near=(5, .9), far=(18, 1.4))
    s.glow("gas_ok", 0x34D399, point=(-4.85, -5.9, 2.9), size=(6, 5))
    s.glow("gas_off", 0xF8545A, point=(-4.85, -5.9, 2.9), size=(7, 6), far=(20, 1.5))
    s.glow("stop", 0xF8545A, point=(-1.45, -6.80, 1.35), size=(9, 9), far=(22, 1.6))
    s.glow("pump", 0x34D399, point=(-2.52, 3.85, 1.15), size=(6, 7))
    s.glow("cabinet", 0x34D399, point=(-.63, -6.54, 1.92), size=(9, 3), near=(4, .8), far=(10, .9))
    # moving water: one set for each boiler branch, one for the common part
    whole = (0, 0) + s.size
    sup, ret = s.ids(whole, 5), s.ids(whole, 6)
    branches, main = supply()
    for n, b in zip(BOILERS, branches):
        s.flow("hot%d" % n, [b], 0xFFC27A, mask=sup, width=4)
    s.flow("hot", [main], 0xFFC27A, mask=sup, width=5)
    m, br = back()
    s.flow("cold", [m], 0x9ADBFF, mask=ret, width=5)
    # season behind the window
    box = s.around([(.7, -6.94, 1.1), (2.1, -6.94, 2.4)], 30)
    rng = np.random.default_rng(4)
    s.id = 60
    snow = s.parts(lambda: [s.box(1.42, -6.935, 1.75, .65, .004, .62, 0x9FB4CC, emit=.55)] + [s.ball(1.42 + rng.uniform(-.6, .6), -6.93, 1.75 + rng.uniform(-.57, .57), rng.uniform(.012, .026), 0xFFFFFF, emit=2.2) for _ in range(60)] + [s.box(1.42, -6.93, 1.20, .65, .008, .07, 0xFFFFFF, emit=.9)])
    s.sprite("snow", snow, box, ids=(60, 60), light=False)
    warm = s.parts(lambda: [s.box(1.42, -6.935, 1.75, .65, .004, .62, 0xBFE0F5, emit=1.0), s.cyl(1.75, -6.93, 2.12, 1, .11, .004, 0xFFE08A, emit=4.0), s.box(1.42, -6.93, 1.27, .65, .008, .14, 0x6FA36A, emit=.5)])
    s.sprite("summer", warm, box, ids=(60, 60), light=False)
    return s.finish()


if __name__ == "__main__":
    pictures(make(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 8))

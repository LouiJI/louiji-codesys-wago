"""Air handling unit of FB_AirHandling on a roof, side panels removed.
Lower deck: outside air (left) to the rooms (right). Upper deck: extract air (right) to the outside (left)."""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from isoscene import Scene

DARK, STEEL, PANEL = 0x2B323C, 0xAEB7C2, 0xC9D0D8
X0, X1 = -1.1, .75                 # depth of the casing
Z0, ZM, Z1 = .45, 1.80, 3.15       # floor, middle, top
YA, YB = -6.0, 6.0
XC, ZS, ZE = (X0 + X1) / 2, (Z0 + ZM) / 2, (ZM + Z1) / 2
WHEEL, HEAT, COOL, SFAN, EFAN, DAMP = -1.1, 1.0, 2.4, 4.5, -3.4, -5.55


def roof():
    s = 64
    im = Image.new("RGB", (16 * s, 22 * s), (84, 92, 102))
    d = ImageDraw.Draw(im)
    p = lambda x, y: (int((x + 8) * s), int((y + 11) * s))
    for k in np.arange(-11, 11.1, 1.1):
        d.line([p(-8, k), p(8, k)], fill=(74, 82, 92), width=2)
    for k in np.arange(-8, 8.1, 2.2):
        d.line([p(k, -11), p(k, 11)], fill=(74, 82, 92), width=2)
    d.rectangle([p(1.5, -7), p(3.0, 7.6)], fill=(104, 112, 122))
    for k in np.arange(-7, 7.6, .5):
        d.line([p(1.5, k), p(3.0, k)], fill=(92, 100, 110), width=2)
    rng = np.random.default_rng(5)
    a = np.array(im).astype(np.float32) * (1 + .035 * rng.normal(0, 1, (22 * s, 16 * s, 1)))
    return np.clip(a, 0, 255).astype(np.uint8)


def fan(s, y, z, turn):
    for k in range(7):
        s.box(XC, y, z + .32, .075, .05, .20, 0xE4E8EC if k else 0x4FB3E8, r=.02, spec=.3, turn=turn + k * 360 / 7, about=(0, 1, 0), pivot=(XC, y, z))
    s.cyl(XC, y + .03, z, 1, .13, .08, 0x59636F, spec=.4)


def wheel(s, turn):
    for k in range(12):
        s.box(XC, WHEEL + .13, ZM + .62, .018, .008, .52, 0x7C8FA6 if k % 3 else 0x2F6FB5, r=.004, turn=turn + k * 30, about=(0, 1, 0), pivot=(XC, WHEEL, ZM))


def damper(s, opening):
    """Five blades in each deck, 0 closed, 90 open."""
    for z0 in (Z0, ZM):
        for k in range(5):
            z = z0 + .17 + k * .25
            s.box(XC, DAMP, z, .84, .015, .118, 0x8FA0B4, r=.006, spec=.3, turn=opening, about=(1, 0, 0), pivot=(XC, DAMP, z))


def coil(s, y, color, emit=0.):
    for k in range(9):
        z = Z0 + .15 + k * .135
        s.box(X1 - .02, y, z, .05, .15, .028, color, r=.01, emit=emit, spec=.3)
    if emit == 0:
        s.box(XC, y, ZS, .86, .17, .60, 0x8A94A0, r=.01, spec=.2)


def make(out, spp=32, centre=(712, 600), scale=88., size=(1920, 1080)):
    s = Scene(out, size=size, centre=centre, scale=scale, spp=spp)
    s.sun((.62, -.45, .55), (1.25, .96, .72))
    s.sky(.60)
    s.ground(roof(), -8, -11, 64)
    s.id = 1
    # base frame, casing without its front panels
    s.box(XC, 0, .26, .98, 6.15, .07, 0x3C4653)
    for y in (-5.6, -2.0, 1.7, 5.6):
        for x in (X0, X1):
            s.box(x, y, .10, .10, .14, .10, DARK)
    s.box(XC, 0, Z0 - .04, .98, 6.05, .05, PANEL, spec=.2)
    s.box(XC, 0, ZM, .95, 6.0, .03, 0xB2BBC6)
    s.box(X0 - .03, 0, (Z0 + Z1) / 2, .03, 6.05, (Z1 - Z0) / 2, 0xB9C2CC)
    s.box(XC, 0, Z1 + .05, .99, 6.08, .05, 0x7C8794, r=.02, spec=.2)
    for y in (-4.6, -2.4, .2, 3.45):
        s.box(XC, y, Z1 + .11, .97, .03, .012, 0x59636F)
    for y in (YA, YB):
        for z in (ZS, ZE):
            for x in (X0 + .06, X1 - .02):
                s.box(x, y, z, .05, .05, .67, 0x59636F)
    for y in (-4.6, -2.4, .2, 3.45):
        s.box(X1, y, (Z0 + Z1) / 2, .035, .035, (Z1 - Z0) / 2, 0x59636F)
    for z in (Z0, ZM, Z1):
        s.box(X1, 0, z, .035, 6.05, .035, 0x59636F)
    # ducts and hoods
    s.id = 2
    s.box(XC, 6.9, ZS, .62, .88, .45, STEEL, r=.03, spec=.4)
    s.box(XC, 6.9, ZE, .62, .88, .45, STEEL, r=.03, spec=.4)
    for z in (ZS, ZE):
        s.box(XC, 6.08, z, .72, .05, .55, 0x7C8794)
        s.box(XC, 7.5, z, .66, .03, .49, 0x7C8794)
    for z in (ZS, ZE):
        s.box(XC, -6.45, z + .42, .86, .42, .03, 0x7C8794, turn=-22, about=(1, 0, 0), spec=.3)
        s.box(XC, -6.08, z, .82, .05, .60, 0x59636F)
    # filters: V shape
    s.id = 3
    for y, z in ((-4.05, ZS), (3.55, ZE)):
        for k in range(6):
            s.box(XC, y + (.10 if k % 2 else -.10), z - .55 + k * .22, .85, .20, .02, 0xE9E2CC, r=.01, turn=32 if k % 2 else -32, about=(1, 0, 0), pivot=(XC, y, z - .55 + k * .22))
        s.box(X1 - .02, y, z, .02, .24, .02, 0xC7BFA6)
    # recovery wheel in its frame, both decks
    s.id = 4
    s.cyl(XC, WHEEL, ZM, 1, 1.20, .10, 0x9DB0C6, spec=.3)
    s.cyl(XC, WHEEL, ZM, 1, .13, .17, DARK)
    for z, h in ((Z0 + .03, .06), (Z1 - .03, .06)):
        s.box(XC, WHEEL, z, .90, .16, h, 0x59636F)
    s.id = 5
    coil(s, HEAT, 0x9A5A50)
    coil(s, COOL, 0x54749E)
    # fan housings
    s.id = 6
    for y, z in ((SFAN, ZS), (EFAN, ZE)):
        s.box(XC, y - .20, z, .84, .03, .62, 0x7C8794)
        s.cyl(XC, y - .15, z, 1, .60, .05, 0x2F6FB5, spec=.3)
        s.cyl(XC, y - .09, z, 1, .55, .02, 0x141A22)
        s.box(XC, y - .62, z - .22, .24, .30, .24, 0x2F6FB5, r=.05, spec=.3)
    # water pipes to the coils, valves, heating pump
    for y, c1, c2 in ((HEAT, 0xC2574A, 0xD9938A), (COOL, 0x4A78B5, 0x6FA2D6)):
        s.id = 7 if y == HEAT else 8
        s.pipe([(X1 + .03, y - .09, .72), (1.15, y - .09, .72), (1.15, y - .09, .12), (6.0, y - .09, .12)], .045, c1, spec=.2)
        s.id = 9
        s.pipe([(X1 + .03, y + .12, 1.45), (1.32, y + .12, 1.45), (1.32, y + .12, .12), (6.0, y + .12, .12)], .045, c2, spec=.2)
        s.box(1.15, y - .09, .50, .07, .07, .06, DARK)
        s.box(1.15, y - .09, .60, .06, .06, .05, 0x3E8E4E if y == HEAT else 0x4A78B5, r=.02)
    s.cyl(2.1, HEAT - .09, .16, 0, .11, .12, 0x2F6FB5, spec=.3)
    s.cyl(2.1, HEAT - .09, .30, 2, .08, .07, DARK)
    # control cabinet, frost thermostat, sensor
    s.id = 10
    s.box(X1 + .12, -.45, 1.05, .10, .33, .42, 0xB9C2CC, r=.02, spec=.2)
    s.box(X1 + .225, -.45, 1.18, .008, .24, .16, 0x161D27, spec=.6)
    s.box(X1 + .03, 1.55, 1.35, .05, .09, .07, 0xE2B93B, r=.02)
    s.cyl(XC, 6.75, ZS + .52, 2, .025, .10, DARK)
    s.box(XC, 6.75, ZS + .66, .07, .07, .05, 0xE4E8EC, r=.02)
    # roof: parapet, vents, antenna, planter
    s.id = 11
    s.box(-6.6, 0, .30, .14, 10.5, .30, 0x8D99A6)
    s.box(-6.6, 0, .63, .20, 10.5, .03, 0x59636F)
    s.box(-4.5, -4.2, .35, .55, .55, .35, 0x9AA4B0, r=.02)
    s.cyl(-4.5, -4.2, .85, 2, .32, .16, STEEL, spec=.4)
    s.cyl(-4.5, -4.2, 1.06, 2, .42, .04, 0x7C8794)
    s.box(-4.2, 2.6, .45, .9, .7, .45, 0x7C8794, r=.03)
    s.box(-4.2, 2.6, .93, .8, .6, .03, 0x3A424E)
    s.cyl(-4.2, 2.6, .97, 2, .42, .02, 0x2B323C)
    s.cyl(-5.4, 5.6, 1.2, 2, .03, 1.2, 0x59636F)
    for z in (1.7, 2.0, 2.3):
        s.box(-5.4, 5.6, z, .015, .35, .015, 0x59636F)
    for k in range(7):
        s.ball(-5.7 + (k % 2) * .25, -8.6 + k * .42, .55, .30, 0x4A7468 if k % 3 else 0x5A8576)
    s.box(-5.6, -7.3, .18, .45, 1.6, .18, 0x8A94A0, r=.03)

    def fog(x, y):
        dx = np.maximum(np.maximum(-6.9 - x, x - 1.9), 0) / 2.8
        dy = np.maximum(np.maximum(-y - 9.6, y - 7.6), 0) / 2.4
        return np.maximum(np.hypot(dx, dy), np.maximum(y - x - 10.0, 0) / 2.2)      # nothing behind the right column
    s.fog(fog)
    return s


def pictures(s):
    s.background()
    # damper: 7 openings
    s.id = 50
    box = s.around([(X0, DAMP - .2, Z0), (X1, DAMP + .2, Z0), (X0, DAMP - .2, Z1), (X1, DAMP + .2, Z1)], 14)
    wo = None
    for k in range(7):
        wo = s.sprite("damper_%d" % k, s.parts(lambda: damper(s, k * 15)), box, wo, ids=(50, 50))
    # fans and wheel: 6 pictures for one pitch
    for n, y, z in (("supply", SFAN, ZS), ("extract", EFAN, ZE)):
        box, wo = s.around([(XC - .6, y - .2, z - .6), (XC + .6, y + .2, z + .6), (XC + .6, y - .2, z - .6), (XC - .6, y + .2, z + .6)], 10), None
        for k in range(6):
            wo = s.sprite("%s_%d" % (n, k), s.parts(lambda: fan(s, y, z, -k * 360 / 42)), box, wo, ids=(50, 50))
    box, wo = s.around([(XC - 1.2, WHEEL, ZM - 1.2), (XC + 1.2, WHEEL, ZM + 1.2), (XC + 1.2, WHEEL + .2, ZM - 1.2), (XC - 1.2, WHEEL + .2, ZM + 1.2)], 8), None
    for k in range(6):
        wo = s.sprite("wheel_%d" % k, s.parts(lambda: wheel(s, k * 15)), box, wo, ids=(50, 50), light=False)
    # coils: 4 strengths, glowing with their light
    for n, y, c, l in (("heat", HEAT, 0xFF4A1A, (1.0, .32, .10)), ("cool", COOL, 0x3FA0FF, (.20, .52, 1.0))):
        box, wo = s.around([(X0, y - 1.1, 0), (2.4, y + 1.1, 0), (X1, y - .4, ZM), (X1, y + .4, ZM)], 24), None
        for k in range(4):
            f = (k + 1) / 4
            x = s.parts(lambda: coil(s, y, c, .25 + .75 * f)) + [s.lamp(X1 + .55, y, ZS, l, 1.2 * f)]
            s.lamps.pop()
            wo = s.overlay("%s_%d" % (n, k + 1), x, box, wo)
    # air: dashes through both decks, colder before the coils
    xa = X1 - .25
    s.flow("fresh", [[(xa, -7.6, ZS), (xa, WHEEL - .2, ZS)]], 0x8FD0FF, pitch=.62, dash=.40, width=4, alpha=.62)
    s.flow("room", [[(xa, WHEEL + .25, ZS), (xa, 8.2, ZS)]], 0xFFD9A0, pitch=.62, dash=.40, width=4, alpha=.62)
    s.flow("back", [[(xa, 8.2, ZE), (xa, WHEEL + .25, ZE)]], 0xF2B98A, pitch=.62, dash=.40, width=4, alpha=.62)
    s.flow("out", [[(xa, WHEEL - .2, ZE), (xa, -7.6, ZE)]], 0xB9C6D6, pitch=.62, dash=.40, width=4, alpha=.62)
    whole = (0, 0) + s.size
    s.flow("water", [[(6.0, HEAT - .09, .12), (1.15, HEAT - .09, .12), (1.15, HEAT - .09, .72), (X1, HEAT - .09, .72)]], 0xFFC27A, mask=s.ids(whole, 7), width=4)
    # signs
    s.glow("filter", 0xFBBF24, point=(X1, -4.05, ZS), size=(9, 9), far=(24, 1.5))
    s.glow("frost", 0x6FC8FF, point=(X1 + .08, 1.55, 1.35), size=(8, 8), far=(22, 1.5))
    s.glow("fan_fault_s", 0xF8545A, point=(X1, SFAN, ZS), size=(10, 10), far=(28, 1.6))
    s.glow("fan_fault_e", 0xF8545A, point=(X1, EFAN, ZE), size=(10, 10), far=(28, 1.6))
    s.glow("damper_fault", 0xF8545A, point=(X1, DAMP, ZM), size=(9, 9), far=(24, 1.6))
    s.glow("pump", 0x34D399, point=(2.1, HEAT - .09, .40), size=(6, 5))
    s.glow("cabinet", 0x34D399, point=(X1 + .24, -.45, 1.20), size=(7, 4), near=(4, .8), far=(11, .9))
    return s.finish()


if __name__ == "__main__":
    pictures(make(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 8))

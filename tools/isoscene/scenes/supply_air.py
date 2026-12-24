"""Workshop with its supply air unit, front panels removed, along the back wall.
Outside air enters on the left, goes through damper, filter, heating coil and fan, then the duct blows it over the machines."""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from isoscene import Scene

DARK, STEEL, PANEL = 0x2B323C, 0xAEB7C2, 0xC9D0D8
WX, WY = -3.6, -6.4                    # back wall, left wall
X0, X1 = -3.0, -1.5                    # depth of the casing
Z0, Z1 = .55, 1.95                     # floor and roof of the casing
YA, YB = -5.6, 1.6                     # length of the casing
XC, ZC = (X0 + X1) / 2, (Z0 + Z1) / 2
DAMP, FILT, HEAT, FAN = -5.15, -3.75, -2.1, .35
ZD, XD = 3.15, -1.9                    # duct
OUTLETS = (2.6, 4.2, 5.8)


def ground():
    s = 64
    im = Image.new("RGB", (12 * s, 15 * s), (96, 102, 110))
    d = ImageDraw.Draw(im)
    p = lambda x, y: (int((x + 5) * s), int((y + 7) * s))
    for k in np.arange(-7, 8.1, 3.0):
        d.line([p(-5, k), p(7, k)], fill=(84, 90, 98), width=2)
    for k in np.arange(-5, 7.1, 3.0):
        d.line([p(k, -7), p(k, 8)], fill=(84, 90, 98), width=2)
    d.rectangle([p(-.55, -6.4), p(-.46, 7.2)], fill=(196, 160, 52))         # yellow line of the walkway
    rng = np.random.default_rng(3)
    a = np.array(im).astype(np.float32) * (1 + .03 * rng.normal(0, 1, (15 * s, 12 * s, 1)))
    return np.clip(a, 0, 255).astype(np.uint8)


def damper(s, opening):
    for k in range(5):
        z = Z0 + .16 + k * .27
        s.box(XC, DAMP, z, .70, .015, .128, 0x8FA0B4, r=.006, spec=.3, turn=opening, about=(1, 0, 0), pivot=(XC, DAMP, z))


def fan(s, turn):
    for k in range(7):
        s.box(XC, FAN, ZC + .34, .08, .05, .21, 0xE4E8EC if k else 0x4FB3E8, r=.02, spec=.3, turn=turn + k * 360 / 7, about=(0, 1, 0), pivot=(XC, FAN, ZC))
    s.cyl(XC, FAN + .03, ZC, 1, .14, .08, 0x59636F, spec=.4)


def coil(s, color, emit=0.):
    for k in range(9):
        s.box(X1 - .02, HEAT, Z0 + .16 + k * .137, .05, .16, .03, color, r=.01, emit=emit, spec=.3)
    if emit == 0:
        s.box(XC, HEAT, ZC, .68, .18, .62, 0x8A94A0, r=.01, spec=.2)


def lathe(s, x, y):
    s.box(x, y, .42, .42, 1.05, .42, 0x3F6E8C, r=.05, spec=.2)
    s.box(x - .12, y - .62, 1.12, .28, .38, .30, 0x4C81A3, r=.05, spec=.3)
    s.box(x, y + .12, .90, .30, .62, .06, STEEL, r=.02, spec=.5)
    s.cyl(x, y - .12, 1.12, 1, .13, .12, 0xD5DCE3, spec=.6)
    s.cyl(x, y + .22, 1.12, 1, .045, .30, 0xE8ECF0, spec=.6)
    s.box(x, y + .72, 1.05, .14, .16, .16, 0x59636F, r=.03)
    s.box(x + .44, y - .62, 1.15, .02, .20, .13, 0x161D27, spec=.6)


def drill(s, x, y):
    s.box(x, y, .06, .34, .38, .06, DARK, r=.02)
    s.cyl(x - .14, y, .95, 2, .07, .90, STEEL, spec=.5)
    s.box(x + .04, y, 1.0, .28, .30, .04, STEEL, r=.02, spec=.4)
    s.box(x, y, 1.75, .32, .20, .22, 0x4C81A3, r=.05, spec=.3)
    s.cyl(x + .16, y, 1.42, 2, .04, .14, 0xE8ECF0, spec=.6)


def make(out, spp=32, centre=(748, 632), scale=79., size=(1920, 1080)):
    s = Scene(out, size=size, centre=centre, scale=scale, spp=spp)
    s.sun((.55, -.30, .62), (1.02, .86, .70))
    s.sky(.62)
    s.ground(ground(), -5, -7, 64)
    s.id = 1
    # walls, cut low on the open sides
    s.box(WX - .12, .4, 1.95, .12, 6.9, 1.95, 0xA9B2BC)
    s.box(-.10, WY - .12, 1.95, 3.5, .12, 1.95, 0x9BA5B0)
    s.box(WX - .12, .4, 3.93, .16, 6.95, .04, 0x59636F)
    s.box(-.10, WY - .12, 3.93, 3.55, .16, .04, 0x59636F)
    s.box(WX + .01, .4, .12, .02, 6.8, .12, 0x59636F)
    s.box(-.10, WY + .01, .12, 3.45, .02, .12, 0x59636F)
    for y in (3.0, 5.0):                                       # windows
        s.box(WX + .02, y, 2.15, .03, .80, .62, 0x59636F)
        s.box(WX + .05, y, 2.15, .02, .73, .55, 0x9CC4E4, emit=.35, spec=.5)
        s.box(WX + .07, y, 2.15, .02, .02, .55, 0x59636F)
    # unit: frame, floor, back, roof, no front
    s.id = 2
    s.box(XC, (YA + YB) / 2, .38, .78, 3.72, .08, 0x3C4653)
    for y in (YA + .35, -2.9, -.7, YB - .35):
        for x in (X0 + .12, X1 - .10):
            s.box(x, y, .15, .07, .07, .15, DARK)
    s.box(XC, (YA + YB) / 2, Z0 - .05, .78, 3.66, .05, PANEL, spec=.2)
    s.box(X0 - .02, (YA + YB) / 2, ZC, .03, 3.66, (Z1 - Z0) / 2, 0xB9C2CC)
    s.box(XC, (YA + YB) / 2, Z1 + .04, .79, 3.70, .045, 0x7C8794, r=.02, spec=.2)
    for y in (YA + .05, -4.45, -2.95, -1.2, YB - .05):
        s.box(X1, y, ZC, .03, .035, (Z1 - Z0) / 2, 0x59636F)
        s.box(XC, y, Z1 + .09, .78, .025, .012, 0x59636F)
    for z in (Z0, Z1):
        s.box(X1, (YA + YB) / 2, z, .03, 3.66, .03, 0x59636F)
    s.box(XC, YB, ZC, .75, .04, .68, 0xB9C2CC)
    # outside air duct through the left wall
    s.id = 3
    s.box(XC, -6.0, ZC, .56, .42, .50, STEEL, r=.03, spec=.4)
    s.box(XC, YA - .02, ZC, .68, .04, .62, 0x7C8794)
    # filter: pockets
    s.id = 4
    for k in range(6):
        s.box(XC, FILT + (.10 if k % 2 else -.10), Z0 + .15 + k * .22, .70, .20, .02, 0xE9E2CC, r=.01, turn=32 if k % 2 else -32, about=(1, 0, 0), pivot=(XC, FILT, Z0 + .15 + k * .22))
    s.box(X1 - .02, FILT, ZC, .02, .24, .02, 0xC7BFA6)
    s.id = 5
    coil(s, 0x9A5A50)
    # fan and its motor
    s.id = 6
    s.box(XC, FAN - .20, ZC, .70, .03, .64, 0x7C8794)
    s.cyl(XC, FAN - .15, ZC, 1, .60, .05, 0x2F6FB5, spec=.3)
    s.cyl(XC, FAN - .09, ZC, 1, .55, .02, 0x141A22)
    s.box(XC, FAN - .62, ZC - .24, .24, .30, .24, 0x2F6FB5, r=.05, spec=.3)
    # duct: up from the unit, then along the wall over the machines
    s.id = 7
    s.box(XC + .1, YB - .55, 2.40, .42, .42, .42, STEEL, r=.03, spec=.4)
    s.box(XC + .1, YB - .55, 2.06, .47, .47, .04, 0x7C8794)
    s.box(XC + .1, YB - .55, ZD, .42, .42, .38, STEEL, r=.05, spec=.4)
    s.cyl((XC + .1 + XD) / 2 + .2, 4.35, ZD, 1, .36, 2.55, 0xBAC3CD, spec=.45)
    for y in (2.0, 3.4, 5.0, 6.6):
        s.cyl((XC + .1 + XD) / 2 + .2, y, ZD, 1, .385, .03, 0x7C8794, spec=.3)
        s.box((XC + .1 + XD) / 2 + .2, y, 3.62, .015, .015, .14, 0x59636F)
    s.cyl((XC + .1 + XD) / 2 + .2, 6.92, ZD, 1, .37, .03, 0x7C8794)
    for y in OUTLETS:
        s.box((XC + .1 + XD) / 2 + .56, y, ZD - .12, .05, .34, .13, DARK, r=.02)
        for k in range(4):
            s.box((XC + .1 + XD) / 2 + .62, y - .24 + k * .16, ZD - .12, .012, .05, .10, 0x8A94A0)
    # water pipes, valve with its actuator, pump
    s.id = 8
    s.pipe([(X1 + .03, HEAT - .10, .84), (-1.05, HEAT - .10, .84), (-1.05, HEAT - .10, .14), (-1.05, -6.3, .14)], .045, 0xC2574A, spec=.2)
    s.id = 9
    s.pipe([(X1 + .03, HEAT + .12, 1.62), (-.80, HEAT + .12, 1.62), (-.80, HEAT + .12, .14), (-.80, -6.3, .14)], .045, 0xD9938A, spec=.2)
    s.box(-1.05, HEAT - .10, .54, .07, .07, .06, DARK)
    s.box(-1.05, HEAT - .10, .67, .08, .08, .075, 0x3E8E4E, r=.02)
    s.cyl(-1.05, -3.4, .17, 1, .12, .13, 0x2F6FB5, spec=.3)
    s.cyl(-1.05, -3.4, .33, 2, .09, .08, DARK)
    # frost thermostat, supply sensor
    s.id = 10
    s.box(X1 + .03, HEAT + .62, 1.62, .05, .09, .07, 0xE2B93B, r=.02)
    s.cyl((XC + .1 + XD) / 2 + .2, 2.0, ZD + .45, 2, .025, .10, DARK)
    # cabinet with the controller on its rail
    s.id = 11
    s.box(-3.30, 6.55, 1.15, .22, .52, .95, 0xB9C2CC, r=.02, spec=.2)
    s.box(-3.07, 6.55, 1.15, .015, .47, .90, 0x39424E)
    s.box(-3.045, 6.55, 1.55, .01, .43, .025, 0x9AA4B0)
    s.box(-3.02, 6.27, 1.55, .035, .12, .16, 0xDDE3E9, r=.01)
    for k in range(7):
        s.box(-3.02, 6.43 + k * .062, 1.55, .035, .027, .15, 0xC3CBD4 if k % 2 else 0xE4E8EC, r=.005)
    s.box(-3.045, 6.55, .92, .01, .43, .025, 0x9AA4B0)
    for k in range(9):
        s.box(-3.02, 6.20 + k * .085, .92, .03, .034, .09, 0x59636F if k % 3 else 0x3E8E4E, r=.005)
    # workshop
    s.id = 12
    lathe(s, 1.0, 2.6)
    lathe(s, 1.0, 5.4)
    drill(s, .9, .3)
    s.box(2.5, -4.0, .80, .45, 1.30, .05, 0xA97C50, r=.02)      # bench
    for y in (-5.1, -2.9):
        s.box(2.5, y, .38, .38, .06, .38, 0x59636F)
    s.box(2.55, -4.5, .96, .20, .32, .11, 0xC2342F, r=.03)
    s.box(2.4, -3.4, .90, .14, .10, .06, 0x4C81A3, r=.02)
    for k, c in enumerate((0x3F6E8C, 0x59636F, 0x3F6E8C)):
        s.cyl(1.3 + k * .62, -5.95, .45, 2, .26, .45, c, spec=.3)
    s.box(2.7, .2, .08, .55, .75, .08, 0xA97C50)
    s.box(2.6, .05, .36, .32, .40, .20, 0x8F6B45, r=.02)
    s.box(2.85, .6, .28, .22, .24, .12, 0xA97C50, r=.02)

    def fog(x, y):
        dx = np.maximum(x - 3.0, 0) / 1.9
        dy = np.maximum(y - 6.6, 0) / 1.4
        dl = np.maximum(-6.35 - y, 0) / .6
        return np.maximum(np.hypot(np.hypot(dx, dy), dl), np.maximum(-3.6 - x, 0) / .5)
    s.fog(fog, floor_only=True)
    return s


def pictures(s):
    s.background()
    s.id = 50
    box, wo = s.around([(X0, DAMP - .2, Z0), (X1, DAMP + .2, Z0), (X0, DAMP - .2, Z1), (X1, DAMP + .2, Z1)], 14), None
    for k in range(7):
        wo = s.sprite("damper_%d" % k, s.parts(lambda: damper(s, k * 15)), box, wo, ids=(50, 50))
    box, wo = s.around([(XC - .65, FAN - .2, ZC - .65), (XC + .65, FAN + .2, ZC + .65), (XC + .65, FAN - .2, ZC - .65), (XC - .65, FAN + .2, ZC + .65)], 10), None
    for k in range(6):
        wo = s.sprite("fan_%d" % k, s.parts(lambda: fan(s, -k * 360 / 42)), box, wo, ids=(50, 50))
    box, wo = s.around([(X0, HEAT - 1.0, .1), (-.2, HEAT + 1.0, .1), (X1, HEAT - .4, Z1), (X1, HEAT + .4, Z1)], 24), None
    for k in range(4):
        f = (k + 1) / 4
        x = s.parts(lambda: coil(s, 0xFF4A1A, .25 + .75 * f)) + [s.lamp(X1 + .5, HEAT, ZC, (1.0, .32, .10), 1.1 * f)]
        s.lamps.pop()
        wo = s.overlay("heat_%d" % (k + 1), x, box, wo)
    xa, xd = X1 - .22, (XC + .1 + XD) / 2 + .2
    s.flow("cold", [[(xa, -6.3, ZC), (xa, HEAT - .25, ZC)]], 0x8FD0FF, pitch=.62, dash=.40, width=4, alpha=.62)
    s.flow("warm", [[(xa, HEAT + .3, ZC), (xa, YB - .5, ZC), (xa, YB - .5, 2.0)]], 0xFFC27A, pitch=.62, dash=.40, width=4, alpha=.62)
    s.flow("blow", [[(xd + .68, y + d, ZD - .2), (xd + 1.9, y + d * 1.9, ZD - 1.35)] for y in OUTLETS[1:] for d in (-.22, .22)], 0xFFC27A, pitch=.50, dash=.40, width=4, alpha=.60)
    whole = (0, 0) + s.size
    s.flow("water", [[(-1.05, -6.3, .14), (-1.05, HEAT - .10, .14), (-1.05, HEAT - .10, .84), (X1, HEAT - .10, .84)]], 0xFFC27A, mask=s.ids(whole, 8), width=4)
    s.glow("filter", 0xFBBF24, point=(X1, FILT, ZC), size=(9, 9), far=(24, 1.5))
    s.glow("frost", 0x6FC8FF, point=(X1 + .08, HEAT + .62, 1.62), size=(8, 8), far=(22, 1.5))
    s.glow("fan_fault", 0xF8545A, point=(X1, FAN, ZC), size=(10, 10), far=(28, 1.6))
    s.glow("damper_fault", 0xF8545A, point=(X1, DAMP, ZC), size=(9, 9), far=(24, 1.6))
    s.glow("pump_fault", 0xF8545A, point=(-1.05, -3.4, .44), size=(9, 8), far=(24, 1.6))
    s.glow("pump", 0x34D399, point=(-1.05, -3.4, .44), size=(6, 5))
    s.glow("plc_run", 0x34D399, point=(-2.98, 6.20, 1.66), size=(4, 4), near=(3, .8), far=(10, .9))
    s.glow("plc_fault", 0xF8545A, point=(-2.98, 6.20, 1.60), size=(4, 4), near=(3, .8), far=(10, .9))
    return s.finish()


if __name__ == "__main__":
    pictures(make(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 8))

"""Isometric pictures for CODESYS visualizations.

Describe a scene in metres (x towards the lower left, y towards the lower right, z up), then ask for:
the background, one transparent picture per position of a moving part (with its shadow), coloured lights,
moving dashes along a pipe. Everything lands on the same pixels, so the visualization only has to place
the pictures. See README.md. Needs gcc, numpy and opencv-python.
"""
import json
import math
import os
import subprocess
import tempfile

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
C30, S45 = math.cos(math.pi / 6), math.sqrt(0.5)


def rgb(h):
    return ((h >> 16) & 255) / 255, ((h >> 8) & 255) / 255, (h & 255) / 255


def tone(c, exposure=0.92):
    x = np.maximum(c * exposure, 0)
    return np.clip((x * (2.51 * x + .03)) / (x * (2.43 * x + .59) + .14), 0, 1) ** (1 / 2.2)


class Scene:
    def __init__(self, out, size=(1920, 1080), centre=(742, 506), scale=50., background=0x0C121B, spp=32):
        self.out, self.size, self.scale, self.spp = out, size, scale, spp
        self.cx, self.cy = centre
        self.bg = np.array(rgb(background), np.float32)
        self.head, self.objs, self.lamps = [], [], []
        self.id, self.meta, self.fog_fn, self.floor_only = 1, {}, None, False
        self.tmp = tempfile.mkdtemp()
        self.exe = os.path.join(self.tmp, "isoscene")
        subprocess.run(["gcc", "-O3", "-march=native", "-ffast-math", "-fopenmp", os.path.join(HERE, "isoscene.c"), "-o", self.exe, "-lm"], check=True)
        os.makedirs(out, exist_ok=True)

    # ---------------------------------------------------------------- scene
    def _obj(self, kind, x, y, z, hx, hy, hz, r, axis, color, stripe=0, color2=0xFFFFFF, spec=0., alpha=1., emit=0., glow=None, turn=0., about=(0, 0, 1), pivot=None):
        """emit: strength of the own light in the colour of the object, or of glow. turn: degrees about an axis through pivot."""
        e = [emit * v ** 2.2 for v in rgb(glow if glow is not None else color)]
        c = np.array([x, y, z], float)
        a = math.radians(turn)
        if turn and pivot is not None:
            k = np.array(about, float) / np.linalg.norm(about)
            d = c - np.array(pivot, float)
            c = np.array(pivot, float) + d * math.cos(a) + np.cross(k, d) * math.sin(a) + k * np.dot(k, d) * (1 - math.cos(a))
        o = "obj %d %d %.5f %.5f %.5f %.5f %.5f %.5f %.5f %d %06x %06x %.4f %.3f %.3f %.4f %.4f %.4f %.6f %.4f %.4f %.4f" % (
            (kind, self.id) + tuple(c) + (hx, hy, hz, r, axis, color, color2, stripe, spec, alpha) + tuple(e) + (a,) + tuple(about))
        self.objs.append(o)
        return o

    def box(self, x, y, z, hx, hy, hz, color, r=.01, **k):
        """Centre and half sizes. r: rounding."""
        return self._obj(0, x, y, z, hx, hy, hz, min(r, hx, hy, hz), 0, color, **k)

    def cyl(self, x, y, z, axis, radius, half, color, **k):
        """axis 0 x, 1 y, 2 z."""
        return self._obj(1, x, y, z, half, half, half, radius, axis, color, **k)

    def ball(self, x, y, z, radius, color, **k):
        return self._obj(2, x, y, z, radius, radius, radius, radius, 0, color, **k)

    def vehicle(self, van, y, direction, color):
        return self._obj(4 if van else 3, 0, y, 0, 0, 0, 0, 0, direction, color, spec=.5)

    def pipe(self, pts, radius, color, **k):
        """Pipe along the axes through the given points, with round elbows."""
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            ax = max(range(3), key=lambda n: abs(b[n] - a[n]))
            m = [(p + q) / 2 for p, q in zip(a, b)]
            self.cyl(m[0], m[1], m[2], ax, radius, abs(b[ax] - a[ax]) / 2, color, **k)
        for p in pts:
            self.ball(p[0], p[1], p[2], radius * 1.12, color, **k)

    def sun(self, direction, color):
        self.head.append("sun %f %f %f %f %f %f" % (tuple(direction) + tuple(color)))

    def sky(self, strength):
        self.head.append("sky %f" % strength)

    def floor(self, color):
        self.head.append("floor %06x" % color)

    def lamp(self, x, y, z, color, strength=1.):
        l = "lamp %f %f %f %f %f %f" % ((x, y, z) + tuple(strength * v for v in color))
        self.lamps.append(l)
        return l

    def ground(self, image, x0, y0, per_metre):
        """Painted floor seen from above, RGB array: columns are x, rows are y."""
        p = os.path.join(self.tmp, "ground.rgb")
        np.ascontiguousarray(image[..., :3], np.uint8).tofile(p)
        self.head.append("ground %s %d %d %f %f %f" % (p, image.shape[1], image.shape[0], x0, y0, per_metre))

    def fog(self, fn, floor_only=False):
        """fn(x, y) of ground coordinates in arrays -> 0 clear .. 1 background.
        floor_only: a room, only the floor fades and what is behind the walls disappears."""
        self.fog_fn, self.floor_only = fn, floor_only

    # ---------------------------------------------------------------- picture
    def at(self, x, y, z=0.):
        """Pixel of a point."""
        return self.cx + (y - x) * S45 * self.scale, self.cy - (z * C30 - (x + y) * S45 * .5) * self.scale

    def fog_map(self, ox, oy, w, h):
        if self.fog_fn is None:
            return np.zeros((h, w), np.float32)
        X, Y = np.meshgrid(np.arange(w) + ox + .5, np.arange(h) + oy + .5)
        a, b = (X - self.cx) / (S45 * self.scale), (Y - self.cy) / (S45 * .5 * self.scale)
        t = np.clip(self.fog_fn((b - a) / 2, (a + b) / 2), 0, 1)
        return (t * t * (3 - 2 * t)).astype(np.float32)

    def render(self, box=None, objs=None, extra=(), ids=(-9, -9), spp=None, lamps=None):
        ox, oy, w, h = box or (0, 0) + self.size
        f, o = os.path.join(self.tmp, "scene.txt"), os.path.join(self.tmp, "out.bin")
        with open(f, "w") as s:
            s.write("\n".join(self.head + (self.lamps if lamps is None else lamps) + list(self.objs if objs is None else objs) + list(extra)) + "\n")
        subprocess.run([self.exe, f, o, str(w), str(h), str(spp or self.spp), str(self.cx - ox), str(self.cy - oy), str(self.scale), str(ids[0]), str(ids[1])], check=True)
        return np.fromfile(o, np.float32).reshape(h, w, 4).copy()

    def parts(self, build):
        """The objects that build() adds, without keeping them in the scene."""
        n = len(self.objs)
        build()
        new, self.objs = self.objs[n:], self.objs[:n]
        return new

    def clear(self, box):
        """1 where the picture is untouched by the fog."""
        f = self.fog_map(*box)
        if self.floor_only:
            x, y, w, h = box
            big = np.zeros((h, w), np.float32)
            x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, self.size[0]), min(y + h, self.size[1])
            big[y0 - y:y1 - y, x0 - x:x1 - x] = self.floor_share[y0:y1, x0:x1]
            f = f * big
        return 1 - f

    def _save(self, name, rgba, x, y, half=False):
        a = np.clip(rgba, 0, 1)
        a[a[..., 3] < .004] = 0
        full = a.shape
        if half:                                # soft light: half the pixels, same place
            a = cv2.resize(a.astype(np.float32), (a.shape[1] // 2, a.shape[0] // 2), interpolation=cv2.INTER_AREA)
        cv2.imwrite(os.path.join(self.out, name + ".png"), (a * 255 + .5).astype(np.uint8)[..., [2, 1, 0, 3]], [cv2.IMWRITE_PNG_COMPRESSION, 9])
        self.meta[name] = (int(x), int(y), full[1], full[0])

    def background(self, name="scene", quality=93):
        r = self.render(ids=(0, 0))
        c, self.floor_share = tone(r[..., :3]), np.clip(r[..., 3], 0, 1)
        m = cv2.medianBlur(c.astype(np.float32), 3)
        c = np.where(np.max(np.abs(c - m), 2, keepdims=True) > .35, m, c)
        f = self.fog_map(0, 0, *self.size)[..., None]
        if self.floor_only:                     # walls and machines keep their edges
            f = f * self.floor_share[..., None]
        c = c * (1 - f) + self.bg * f
        self.scene_rgb = c
        cv2.imwrite(os.path.join(self.out, name + ".jpg"), (np.clip(c, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, quality])
        self.meta[name] = (0, 0) + self.size

    def around(self, pts, pad=20):
        p = np.array([self.at(*q) for q in pts])
        a, b = np.floor(p.min(0) - pad).astype(int), np.ceil(p.max(0) + pad).astype(int)
        return int(a[0]), int(a[1]), int(b[0] - a[0]), int(b[1] - a[1])

    def sprite(self, name, extra, box, without=None, ids=None, spp=None, hide=(), light=True):
        """Picture of the objects in extra: the object, its shadow, its light on the scene.
        hide: objects of the scene to leave out in both renderings. Returns the rendering without."""
        objs = [o for o in self.objs if o not in hide]
        if ids is None:
            i = [int(o.split()[2]) for o in extra if o.startswith("obj")]
            ids = (min(i), max(i))
        wo = self.render(box, objs, spp=spp) if without is None else without
        w = self.render(box, objs, extra, ids, spp)
        a, b, cov = tone(w[..., :3]), tone(wo[..., :3]), w[..., 3]
        d = cv2.bilateralFilter((a - b).mean(2).astype(np.float32), 7, .08, 3)
        lum = np.maximum(cv2.GaussianBlur(b.astype(np.float32), (0, 0), 2).mean(2), .05)
        sh = np.clip(-d / lum, 0, .9)
        sh[sh < .035] = 0
        li = np.clip(d / (1.02 - lum), 0, .8) * light
        li[li < .03] = 0
        al = np.where(d < 0, sh, li)
        col = np.where((d < 0)[..., None], np.array([.02, .03, .06]), np.array([1, .93, .80]))
        ct = cov[..., None]
        obj = np.clip((a - (1 - ct) * b) / np.maximum(ct, .25), 0, 1)
        A = cov + (1 - cov) * al
        C = (obj * ct + col * ((1 - cov) * al)[..., None]) / np.maximum(A, 1e-4)[..., None]
        A = A if self.floor_only else A * (1 - self.fog_map(*box))
        self._save(name, np.dstack([C, A]), box[0], box[1])
        return wo

    def overlay(self, name, extra, box, without=None, hide=(), spp=None, floor=.02, half=False, edge=26):
        """Difference between the scene with and without objects or lamps: light only, no shape cut out.
        extra: lines from box(), lamp()..."""
        objs = [o for o in self.objs if o not in hide]
        wo = self.render(box, objs, spp=spp) if without is None else without
        lamps = self.lamps + [e for e in extra if e.startswith("lamp")]
        w = self.render(box, objs, [e for e in extra if not e.startswith("lamp")], spp=spp, lamps=lamps)
        a, b = tone(w[..., :3]), tone(wo[..., :3])
        d = cv2.GaussianBlur(np.clip(a - b, 0, 1).astype(np.float32), (0, 0), 1.0)
        A = np.clip((d / np.maximum(1.0 - b * .75, .2)).max(2), 0, 1)
        A = np.clip((A - floor) / (1 - floor), 0, 1)
        C = np.clip(b + d / np.maximum(A, 1e-3)[..., None], 0, 1)
        h, w = A.shape                          # no visible border where the light goes on outside the box
        rx, ry = np.minimum(np.arange(w), np.arange(w)[::-1]) / edge, np.minimum(np.arange(h), np.arange(h)[::-1]) / edge
        A = A * np.clip(np.minimum(rx[None, :], ry[:, None]), 0, 1) * self.clear(box)
        self._save(name, np.dstack([C, A]), box[0], box[1], half)
        return wo

    # ---------------------------------------------------------------- lights and signs
    def glow(self, name, color, mask=None, point=None, size=(8, 8), near=(5, .8), far=(16, 1.1), core=.4, pad=60):
        """Coloured light: over a mask (x, y, coverage) from ids(), or an ellipse at a point."""
        if mask is None:
            px, py = self.at(*point)
            x, y = int(px) - pad, int(py) - pad
            m = np.zeros((2 * pad, 2 * pad), np.uint8)
            cv2.ellipse(m, (pad, pad), size, 0, 0, 360, 255, -1, cv2.LINE_AA)
            m = m / 255.
        else:
            x, y, m = mask
        m = m.astype(np.float32)
        g = np.clip(near[1] * cv2.GaussianBlur(m, (0, 0), near[0]) + far[1] * cv2.GaussianBlur(m, (0, 0), far[0]), 0, .85)
        c = np.array(rgb(color), np.float32)
        C = np.where(m[..., None] > .5, c * (1 - core) + core, c)
        self._save(name, np.dstack([np.broadcast_to(C, m.shape + (3,)), np.maximum(m, g)]), x, y)

    def ids(self, box, lo, hi=None, spp=24):
        """Visible share of the objects with these ids: a mask for glow() and flow()."""
        return box[0], box[1], self.render(box, ids=(lo, hi or lo), spp=spp)[..., 3]

    def outline(self, name, pts, color, fill=.22, line=.95, width=3, closed=True, pad=16):
        """Lit zone on the floor, or a line with closed=False."""
        x, y, w, h = self.around(pts, pad)
        q = ((np.array([self.at(*p) for p in pts]) - [x, y]) * 16).astype(np.int32)
        f, l = np.zeros((h, w), np.uint8), np.zeros((h, w), np.uint8)
        if closed:
            cv2.fillPoly(f, [q], 255, cv2.LINE_AA, 4)
        cv2.polylines(l, [q], closed, 255, width, cv2.LINE_AA, 4)
        f, l = f / 255., (l / 255.).astype(np.float32)
        a = np.maximum(np.maximum(f * fill, l * line), cv2.GaussianBlur(l, (0, 0), 6) * .9)
        self._save(name, np.dstack([np.broadcast_to(np.array(rgb(color), np.float32), (h, w, 3)), a]), x, y)

    def flow(self, name, paths, color, frames=6, pitch=.42, dash=.45, width=5, mask=None, alpha=.95, pad=14):
        """Dashes that move along pipes: frames pictures name_0.. to show one after the other.
        mask: ids() of the pipes, so that what stands in front hides the dashes."""
        x, y, w, h = self.around([p for q in paths for p in q], pad)
        c = np.array(rgb(color), np.float32)
        for k in range(frames):
            l = np.zeros((h, w), np.uint8)
            for path in paths:
                s = -k / frames * pitch
                for a, b in zip(path, path[1:]):
                    a, b = np.array(a, float), np.array(b, float)
                    n = np.linalg.norm(b - a)
                    t = -(s % pitch)
                    while t < n:
                        t0, t1 = max(t, 0), min(t + pitch * dash, n)
                        if t1 > t0:
                            p, q = [((np.array(self.at(*(a + (b - a) * u / n))) - [x, y]) * 16).astype(int) for u in (t0, t1)]
                            cv2.line(l, tuple(int(v) for v in p), tuple(int(v) for v in q), 255, width, cv2.LINE_AA, 4)
                        t += pitch
                    s += n
            m = (l / 255.).astype(np.float32)
            g = np.clip(np.maximum(m, cv2.GaussianBlur(m, (0, 0), 3) * .8), 0, 1) * alpha
            if mask is not None:
                mx, my, mm = mask
                big = np.zeros((h, w), np.float32)
                x0, y0, x1, y1 = max(x, mx), max(y, my), min(x + w, mx + mm.shape[1]), min(y + h, my + mm.shape[0])
                big[y0 - y:y1 - y, x0 - x:x1 - x] = mm[y0 - my:y1 - my, x0 - mx:x1 - mx]
                g = g * np.clip(cv2.GaussianBlur(big, (0, 0), .8), 0, 1)
            if not self.floor_only:
                g = g * (1 - self.fog_map(x, y, w, h))
            self._save("%s_%d" % (name, k), np.dstack([np.broadcast_to(c, (h, w, 3)), g]), x, y)

    def veil(self, name, box):
        """The background again, as strong as the fog: laid over a vehicle, it fades into the dark."""
        x, y, w, h = box
        self._save(name, np.dstack([self.scene_rgb[y:y + h, x:x + w], self.fog_map(*box)]), x, y)

    def finish(self):
        json.dump(self.meta, open(os.path.join(self.out, "..", "pictures.json"), "w"), indent=0)
        return self.meta

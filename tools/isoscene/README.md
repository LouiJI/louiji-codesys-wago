# isoscene

Isometric pictures for CODESYS visualizations. The five [screens](../../screens/) are drawn with it.

A scene is described in metres. The engine gives a background, then one transparent picture for each position of a moving part, with its shadow. All of them share the same camera, so the visualization only has to put each picture at its place.

![Boiler room](../../assets/boiler-room-en.jpg)

## Run it

Linux, or WSL on Windows. Needs `gcc` with OpenMP, Python 3 with `numpy`, `opencv-python` and `pillow`.

```sh
python3 scenes/boiler_room.py ../../screens/boiler-room/img 36   # 36 rays per pixel, a few minutes on 2 cores
python3 pages/pages.py                                           # positions, texts, variables: screen.json
```

The first number is the quality: 6 for a try, 36 for the published pictures. The airlock scene writes A and B on the road with the font given in the variable `ISO_FONT`.

## Draw your own

```python
from isoscene import Scene

s = Scene("out/img", centre=(760, 560), scale=90, spp=12)   # pixel of the origin, pixels per metre
s.sun((.42, .30, .80), (.95, .84, .74))
s.sky(.5)
s.floor(0x5F6A76)
s.box(0, 0, .5, .6, .6, .5, 0xDCE2E8, r=.05)                # cabinet: centre, half sizes
s.background()                                              # out/img/scene.jpg

corners = s.around([(-.6, .6, 1), (.6, -.6, 1), (-.6, -.6, 1.3), (.6, .6, 1)])
for k in range(5):                                          # a valve handle in five positions
    parts = s.parts(lambda: s.box(0, 0, 1.12, .5, .05, .04, 0xC2342F, turn=k * 22.5, pivot=(0, 0, 1.1)))
    s.sprite("valve_%d" % k, parts, corners)
s.glow("run", 0x2BD48A, point=(.61, 0, .8))                 # a lamp
s.finish()                                                  # out/pictures.json: name, x, y, w, h
```

`x` goes to the lower left of the picture, `y` to the lower right, `z` up.

| Call | Gives |
| --- | --- |
| `box`, `cyl`, `ball`, `pipe`, `vehicle` | the objects |
| `sun`, `sky`, `lamp`, `floor`, `ground` | light and floor, plain or painted |
| `sprite` | a moving part and its shadow, the rest transparent |
| `overlay` | light only: a lamp that comes on, the sun through a window |
| `glow`, `outline`, `flow` | coloured lamp, lit zone on the floor, dashes along a pipe |
| `fog`, `veil` | edges that fade into the background of the page |
| `at` | the pixel of a point, to place a value where it is measured |

## Files

| File | Content |
| --- | --- |
| `isoscene.c` | the renderer: a small path tracer, no dependency |
| `isoscene.py` | scenes, layers, lamps |
| `screen.py` | the page: cards, buttons, lamps, bars, history. Writes `screen.json` and an HTML preview |
| `scenes/`, `pages/` | the five screens |

In a visualization, use a fixed picture for each position rather than turning one: CODESYS then has nothing to compute, and the shadow is right. Ten to twenty positions are enough for a barrier or a damper.

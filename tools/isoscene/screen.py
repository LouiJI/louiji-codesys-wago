"""Page layout for the isometric screens: writes screen.json for screens/build_screen.py, and an HTML preview.

A page is a list of elements: rect, round, circle, image. Conditions are plain variables or NOT variable,
everything else is worked out in the program."""
import json
import os

A = lambda h, a=255: (a << 24) | h
CARD, EDGE, TXT, MUT, DIM = A(0x131C28), A(0x253246), A(0xEAF0F7), A(0x93A3B8), A(0x5F6F85)
TRACK, BLUE, GREEN, AMBER, RED = A(0x223044), A(0x38BDF8), A(0x34D399), A(0xFBBF24), A(0xF8545A)
ORANGE = A(0xFB923C)
DARKER = {BLUE: A(0x1B3D52), AMBER: A(0x4A3A17), RED: A(0x54222A), GREEN: A(0x17463A), ORANGE: A(0x54321C)}
SEMI, REG = "Segoe UI Semibold", "Segoe UI"


def T(fr, en=None):
    return {"fr": fr, "en": en or fr}


class Page:
    def __init__(self, folder, program, visu, pool, pous, libraries=(), size=(1920, 1080), background=0x0C121B):
        self.folder, self.p, self.e = folder, program + ".", []
        self.meta = json.load(open(os.path.join(folder, "pictures.json")))
        self.doc = dict(program=program, visu=visu, pool=pool, pous=list(pous), libraries=list(libraries), size=list(size), background=A(background))
        self.pool = pool

    def v(self, name):
        if name.startswith("NOT "):
            return "NOT " + self.p + name[4:]
        return self.p + name

    # ---------------------------------------------------------------- elements
    def rect(self, x, y, w, h, fill=None, line=None, r=0, **k):
        e = dict(kind="round" if r else "rect", x=round(x), y=round(y), w=round(w), h=round(h), fill=fill, line=line)
        for n in ("hide", "textvar", "grow"):
            if k.get(n):
                k[n] = self.v(k[n])
        if k.get("toggle"):
            k["toggle"] = [self.v(k["toggle"][0])] + k["toggle"][1:]
        if k.get("move"):
            k["move"] = [self.v(m) if m else None for m in k["move"]]
        if r:
            e["radius"] = int(r)
        e.update({a: b for a, b in k.items() if b is not None})
        self.e.append(e)

    def circle(self, x, y, r, fill=None, line=None, **k):
        self.rect(x - r, y - r, 2 * r, 2 * r, fill, line, **k)
        self.e[-1]["kind"] = "circle"

    def text(self, x, y, w, h, t, size, color=TXT, align="LEFT", bold=False, **k):
        self.rect(x, y, w, h, text=t, font=[SEMI if bold else REG, size, False, color], align=align, **k)

    def pic(self, name, hide=None, var=None, move=None, name_as=None):
        x, y, w, h = self.meta[name]
        e = dict(kind="image", pic=name, x=x, y=y, w=w, h=h)
        if hide:
            e["hide"] = self.v(hide)
        if var:
            e["picvar"] = self.v(var)
        if move:
            e["move"] = [self.v(m) for m in move]
        if name_as:
            e["name"] = name_as
        self.e.append(e)

    def draw(self, name, x, y, w, h, lines, fill=None):
        """A curve as a picture. lines: (points in the box, colour, width). fill: (points, colour, alpha)."""
        import cv2
        import numpy as np
        a = np.zeros((h, w, 4), np.float32)

        def put(m, c, k=1.):
            m = (m / 255. * k)[..., None].astype(np.float32)
            rgb = np.array([c & 255, (c >> 8) & 255, (c >> 16) & 255], np.float32) / 255
            o = m + a[..., 3:] * (1 - m)
            a[..., :3] = (rgb * m + a[..., :3] * a[..., 3:] * (1 - m)) / np.maximum(o, 1e-6)
            a[..., 3:] = o
        q = lambda pts: (np.array(pts, float) * 16).astype(np.int32)
        if fill:
            m = np.zeros((h, w), np.uint8)
            cv2.fillPoly(m, [q(fill[0])], 255, cv2.LINE_AA, 4)
            put(m, fill[1], fill[2])
        for pts, c, k in lines:
            m = np.zeros((h, w), np.uint8)
            cv2.polylines(m, [q(pts)], False, 255, k, cv2.LINE_AA, 4)
            put(m, c)
        cv2.imwrite(os.path.join(self.folder, "img", name + ".png"), (a * 255 + .5).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
        self.meta[name] = (x, y, w, h)

    # ---------------------------------------------------------------- blocks of the page
    def card(self, x, y, w, h, title):
        self.rect(x, y, w, h, CARD, EDGE, 14)
        self.text(x + 20, y + 12, w - 40, 24, title, 10.5, MUT, bold=True)

    def button(self, x, y, w, h, t, click, on=None, color=BLUE, size=11, right=None, **k):
        """right: user group from which the button may be used, when the script sets access rights."""
        self.rect(x, y, w, h, A(0x1C2838), A(0x33435A), 10, toggle=[on, DARKER[color], color] if on else None, **k)
        self.text(x, y, w, h - 1, t, size, TXT, "HCENTER", True, **k)
        self.rect(x, y, w, h, click=click.replace("@", self.p), right=right, **k)

    def tap(self, x, y, w, h, t, var, **k):
        self.button(x, y, w, h, t, "@%s := TRUE;" % var, **k)

    def switch(self, x, y, w, h, t, var, **k):
        self.button(x, y, w, h, t, "@%s := NOT @%s;" % (var, var), on=var, **k)

    def lamp(self, x, y, t, var, color, off=TRACK, w=122, size=10.5):
        self.circle(x + 7, y + 12, 6, off, toggle=[var, color, color])
        self.text(x + 20, y, w, 23, t, size, MUT)

    def header(self, title, sub, clock="fbLog.sClock"):
        """Title, state of the plant from xRun, xWarn, xAlarm, wsState, wsHint, and the time."""
        self.text(28, 14, 520, 34, title, 20, bold=True)
        self.text(29, 45, 530, 24, sub, 11, MUT)
        x = 560
        self.rect(x, 12, 620, 58, CARD, EDGE, 14)
        for v, c in ((None, TRACK), ("xRun", BLUE), ("xWarn", AMBER), ("xAlarm", RED)):
            h = "NOT " + v if v else None
            self.rect(x, 12, 620, 58, None, c if v else EDGE, 14, lw=2, hide=h)
            self.circle(x + 30, 41, 9, c, hide=h)
        self.text(x + 54, 16, 560, 28, "%s", 14, bold=True, textvar="wsState")
        self.text(x + 54, 42, 560, 24, "%s", 11, MUT, textvar="wsHint")
        self.text(1210, 16, 258, 30, "%s", 15, align="RIGHT", bold=True, textvar=clock)
        self.e.append(dict(kind="login", x=1348, y=46, w=120, h=26, text=T("Connexion", "Log in"), out=T("Déconnexion", "Log out")))

    def chip(self, x, y, w, letter, var, fault=None, point=None):
        """Label in the scene, with a line to the thing it names."""
        if point:
            self.rect(point[0] - 1, min(point[1], y), 2, abs(y - point[1]), A(0x6B7C92))
        self.rect(x, y, w, 34, CARD, EDGE, 17)
        self.rect(x + 4, y + 4, 26, 26, TRACK, None, 13, toggle=[fault, RED, RED] if fault else None)
        self.text(x + 4, y + 4, 26, 25, letter, 12, TXT, "HCENTER", True)
        self.text(x + 38, y, w - 46, 33, "%s", 10, bold=True, textvar=var)

    def value(self, x, y, w, t, fmt, var, color=TXT, size=10.5):
        self.text(x, y, w * .62, 24, t, size, MUT)
        self.text(x + w * .5, y, w * .5, 24, fmt, size + .5, color, "RIGHT", True, textvar=var)

    def bar(self, x, y, w, var, color=BLUE, h=8):
        """var: length in pixels."""
        self.rect(x, y, w, h, TRACK, None, h // 2)
        self.rect(x, y, 1, h, color, grow=var)

    def events(self, x, y, w, h, rows=5):
        """Last events of fbLog, and the button of the history."""
        self.card(x, y, w, h, T("JOURNAL", "EVENTS"))
        self.button(x + w - 116, y + 8, 100, 28, T("Historique", "History"), "@xHistory := TRUE;", size=9)
        for i in range(1, rows + 1):
            yy = y + 38 + (i - 1) * 26
            self.text(x + 20, yy, 160, 24, "%s", 9.5, DIM, textvar="fbLog.asLast[%d]" % i)
            self.circle(x + 186, yy + 13, 4, TRACK, toggle=["fbLog.axLastAlarm[%d]" % i, RED, RED])
            self.text(x + 200, yy, w - 214, 24, "%s", 10.5, TXT if i == 1 else MUT, textvar="fbLog.awsLast[%d]" % i)

    def history(self, x=24, y=92, w=1452, h=776):
        """The full history over the scene, shown by xHistory."""
        k = dict(hide="NOT xHistory")
        self.rect(0, y - 20, x + w + 16, h + 36, self.doc["background"], None, 0, **k)      # no scene between the panel and the cards
        self.rect(x, y, w, h, CARD, BLUE, 14, click="%sxHistory := %sxHistory;" % (self.p, self.p), **k)     # stops the clicks
        self.text(x + 28, y + 18, 500, 34, T("Historique des événements", "Event history"), 16, bold=True, **k)
        for i, (t, v, on, c) in enumerate(((T("Alarmes seules", "Alarms only"), "@xOnlyAlarms := NOT @xOnlyAlarms;", "xOnlyAlarms", RED),
                                          (T("Écrire dans un fichier", "Write to a file"), "@xToFile := NOT @xToFile;", "xToFile", BLUE),
                                          (T("Plus récents", "Newer"), "@xNewer := TRUE;", None, BLUE), (T("Plus anciens", "Older"), "@xOlder := TRUE;", None, BLUE),
                                          (T("Fermer", "Close"), "@xHistory := FALSE;", None, BLUE))):
            self.button(x + w - 28 - (5 - i) * 180, y + 16, 168, 42, t, v, on=on, color=c, size=10.5, **k)
        for i in range(1, 13):
            yy = y + 80 + (i - 1) * 50
            self.rect(x + 20, yy, w - 40, 44, A(0x182332) if i % 2 else A(0x141E2B), None, 8, **k)
            self.circle(x + 46, yy + 22, 6, TRACK, toggle=["fbLog.axWarning[%d]" % i, AMBER, AMBER], **k)
            self.circle(x + 46, yy + 22, 6, RED, hide="axHide[%d]" % i)
            self.text(x + 72, yy, 240, 43, "%s", 12, MUT, textvar="fbLog.asTime[%d]" % i, **k)
            self.text(x + 320, yy, w - 380, 43, "%s", 13, textvar="fbLog.awsText[%d]" % i, **k)
        self.text(x + 28, y + h - 58, 700, 34, "%s", 11.5, MUT, textvar="fbLog.sPage", **k)
        self.text(x + w - 528, y + h - 58, 500, 34, "%s", 11.5, MUT, "RIGHT", textvar="fbLog.sFileState", **k)

    def save(self):
        out = dict(self.doc, elements=self.e)
        s = json.dumps({k: v for k, v in out.items() if k != "elements"}, ensure_ascii=False)
        with open(os.path.join(self.folder, "screen.json"), "w") as f:
            f.write(s[:-1] + ', "elements": [\n' + ",\n".join(json.dumps(e, ensure_ascii=False) for e in self.e) + "\n]}\n")
        print(self.folder, len(self.e), "elements")


def preview(folder, out, lang="fr"):
    """HTML page of a screen: setv({variable: value}) fills it."""
    d = json.load(open(os.path.join(folder, "screen.json")))
    open(out, "w").write('''<!doctype html><meta charset=utf8><style>body{margin:0;background:#0C121B;width:1920px;height:1080px;overflow:hidden;position:relative}div,img{position:absolute;box-sizing:border-box}div{display:flex;align-items:center;white-space:pre}</style><body><script>
const D=''' + json.dumps([e for e in d["elements"] if e["kind"] != "login"], ensure_ascii=False) + ''',L="''' + lang + '''",P="''' + d["program"] + '''.",I="''' + os.path.abspath(folder) + '''/img/";
const css=v=>v==null?'transparent':'rgba('+((v>>>16)&255)+','+((v>>>8)&255)+','+(v&255)+','+((v>>>24)/255)+')';
let V={};const val=e=>{e=e.trim();if(e.startsWith('NOT '))return !val(e.slice(4));return V[e.replace(P,'')]};
const N=D.map(e=>{let n=document.createElement(e.kind=='image'?'img':'div');n.style.cssText=`left:${e.x}px;top:${e.y}px;width:${e.w}px;height:${e.h}px;`;
if(e.kind!='image'){n.style.borderRadius=e.kind=='circle'?'50%':(e.radius||0)+'px';if(e.font){n.style.font=(e.font[0].includes('Semi')?'600 ':'400 ')+e.font[1]*1.333+"px Inter";n.style.color=css(e.font[3]);n.style.justifyContent={LEFT:'flex-start',HCENTER:'center',RIGHT:'flex-end'}[e.align]}}document.body.append(n);return n});
function fmt(f,v){if(v===undefined)v='';return f.replace(/%(\\.(\\d))?([sdf])/,(m,a,b,c)=>c=='f'?(+v).toFixed(+b):v).replace('%%','%')}
window.setv=o=>{Object.assign(V,o);D.forEach((e,i)=>{const n=N[i];n.style.visibility=e.hide&&val(e.hide)?'hidden':'visible';
if(e.move)n.style.transform=`translate(${(e.move[0]&&val(e.move[0]))||0}px,${(e.move[1]&&val(e.move[1]))||0}px)`;
if(e.kind=='image'){let q=e.picvar?(val(e.picvar)||'').split('.')[1]||e.pic:e.pic;let s=I+q+(q=='scene'?'.jpg':'.png');if(n.getAttribute('src')!=s)n.src=s;return}
let f=e.fill,l=e.line;if(e.toggle&&val(e.toggle[0])){f=e.toggle[1];l=l==null?null:e.toggle[2]}n.style.background=css(f);n.style.border=l==null?'none':(e.lw||1)+'px solid '+css(l);
if(e.grow)n.style.width=(e.w+(val(e.grow)||0))+'px';if(e.text!=null){let t=typeof e.text=='object'?e.text[L]:e.text;n.textContent=e.textvar?fmt(t,val(e.textvar)):t}})};
</script>''')

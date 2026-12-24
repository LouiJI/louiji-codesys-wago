# -*- coding: utf-8 -*-
# Builds the airlock screen in the open CODESYS project: three POUs, the pictures, the visualization.
# CODESYS > Tools > Scripting > Execute Script File. Tested with CODESYS 3.5.22.10 (Visualization 4.x).
# Existing objects of the same names are replaced. Nothing goes online, the project is not saved.
# The element creators (pictures, texts, colours) are internal CODESYS interfaces, used the way
# codesys-mcp-toolkit does (MIT, https://github.com/johannesPettersson80/codesys-mcp-toolkit).
from __future__ import print_function
import codecs
import json
import os

import scriptengine as se
import System
from System import AppDomain
from System.Reflection import BindingFlags
import clr
clr.AddReference("System.Drawing")
import System.Drawing as SD

LANGUAGE = "fr"          # "fr" or "en"
VISU = "Visu_Airlock"
POOL = "AirlockImages"
TASK = "MainTask"        # The program is called here
HERE = os.path.dirname(os.path.abspath(__file__))
ALL = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static
notes = []


def find_type(name):
    for asm in AppDomain.CurrentDomain.GetAssemblies():
        try:
            t = asm.GetType(name)
        except Exception:
            t = None
        if t is not None:
            return t
    raise Exception("%s not found: is the visualization installed?" % name)


def enum(name, value):
    """The member by its name, or the first that contains it (VISU_ST_...)."""
    t = find_type("_3S.CoDeSys.VisualElem." + name)
    names = [str(n) for n in System.Enum.GetNames(t)]
    for n in [n for n in names if n == value] + [n for n in names if value in n]:
        return System.Enum.Parse(t, n)
    raise Exception("%s: no %s in %s" % (name, value, ", ".join(names)))


def colour(v):
    return SD.Color.FromArgb(System.Int32(v - 0x100000000 if v >= 0x80000000 else v))


def pset(o, name, value):
    t = o.GetType()
    for it in [t] + list(t.GetInterfaces()):
        p = it.GetProperty(name)
        if p is not None and p.CanWrite:
            p.SetValue(o, value, None)
            return
    raise AttributeError(name)


def object_mgr():
    p = find_type("_3S.CoDeSys.VisualEditor.APEnvironment").GetProperty("ObjectMgr", ALL)
    return p.GetValue(None, None)


class Change(object):
    """One transaction on the visualization object."""
    def __init__(self, proj, obj):
        self.mgr = object_mgr()
        self.mo = self.mgr.GetObjectToModify(proj.handle, obj.guid)

    def __enter__(self):
        return self.mo

    def __exit__(self, et, ev, tb):
        self.mgr.SetObject(self.mo, et is None, None)
        return False


SHAPES = {"rect": "RECTANGLE", "round": "ROUNDRECT", "circle": "CIRCLE"}


def make(el):
    """A creator for one element of the plan."""
    f = find_type("_3S.CoDeSys.ScriptDriverVisualization.APEnvironment").GetMethod("CreateVisualElemCreatorFactory", ALL).Invoke(None, None)
    pic = el["kind"] == "image"
    cr = f.CreateInstance("VisuFbElemImage" if pic else "VisuFbElemSimple")
    if not pic:
        pset(cr, "Type", enum("VisuEnumSimpleType", SHAPES[el["kind"]]))
    pset(cr, "Position", SD.Rectangle(el["x"], el["y"], el["w"], el["h"]))
    if pic:
        pset(cr, "BitmapID", POOL + "." + el["pic"])
        return cr
    if el.get("text") is not None:
        t = el["text"]
        pset(cr, "Text", t[LANGUAGE] if isinstance(t, dict) else t)
        pset(cr, "HorizontalAlignment", enum("VisuEnumHorizontalAlignment", el.get("align", "HCENTER")))
        name, size, bold, col = el["font"]
        font = SD.Font(name, float(size), SD.FontStyle.Bold if bold else SD.FontStyle.Regular)
        cr.GetType().GetInterface("ITextElementCreator").GetMethod("SetFont").Invoke(cr, System.Array[object]([font, colour(col)]))
        if el.get("textvar"):
            pset(cr, "TextVariableExpression", el["textvar"])
    if el.get("fill") is None:
        try:
            pset(cr, "FillAttributes", enum("VisuEnumBrushStyle", "NULL"))
        except Exception:
            pset(cr, "FillAttributes", enum("VisuEnumBrushStyle", "HOLLOW"))
    else:
        pset(cr, "Color", colour(el["fill"]))
    if el.get("line") is None:
        pset(cr, "FrameAttributes", enum("VisuEnumPenStyle", "HOLLOW"))
    else:
        pset(cr, "FrameColor", colour(el["line"]))
        pset(cr, "LineWidth", el.get("lw", 1))
    if el.get("toggle"):
        pset(cr, "ToggleColorExpression", el["toggle"][0])
        pset(cr, "ColorAlarm", colour(el["toggle"][1]))
        pset(cr, "FrameColorAlarm", colour(el["toggle"][2]))
    if el.get("hide"):
        pset(cr, "InvisibleExpression", el["hide"])
    return cr


def bind(e, member, value):
    """Set a property by its internal member name: set_property wants the label shown by CODESYS,
    which depends on the language it runs in, the member name does not."""
    todo = [e.ReadOnlyElement.GetPropertyRootNode()]
    while todo:
        node = todo.pop()
        for i in range(node.ChildCount):
            c = node.GetChild(i)
            if str(c.Id) == member:
                e.set_property(c.Path, value)
                return
            todo.append(c)
    raise Exception("no property " + member)


def child(app, name):
    for c in app.get_children(False):
        if c.get_name().lower() == name.lower():
            return c
    return None


def add_pou(app, name):
    for folder in (HERE, os.path.dirname(HERE)):
        path = os.path.join(folder, name + ".st")
        if os.path.exists(path):
            break
    src = codecs.open(path, "r", "utf-8-sig").read().replace("\r\n", "\n")
    head = [m for m in ("FUNCTION_BLOCK " + name, "PROGRAM " + name) if m in src][0]
    decl, body = src.split("// ----- implementation -----")
    note = decl[:decl.index(head)].strip()
    decl = note + "\n" + decl[decl.index(head):].strip() + "\n" if note else decl[decl.index(head):].strip() + "\n"
    old = child(app, name)
    kind = se.PouType.Program if head.startswith("PROGRAM") else se.PouType.FunctionBlock
    pou = old or app.create_pou(name, kind)
    pou.textual_declaration.replace(decl)
    pou.textual_implementation.replace(body.strip() + "\n")
    print("POU", name)


def main():
    proj = se.projects.primary
    if proj is None:
        raise Exception("Open a project first.")
    app = proj.active_application
    plan = json.load(codecs.open(os.path.join(HERE, "airlock_screen.json"), "r", "utf-8"))
    for name in ("FB_Barrier", "FB_BarrierAirlock", "PRG_AirlockScene"):
        add_pou(app, name)
    if LANGUAGE == "en":
        pou = child(app, "PRG_AirlockScene")
        pou.textual_declaration.replace(pou.textual_declaration.text.replace("usiLang : USINT := 0", "usiLang : USINT := 1"))
    for name in (VISU, POOL):
        old = child(app, name)
        if old is not None:
            old.remove()
    pool = app.create_imagepool(POOL)
    folder = os.path.join(HERE, "img")
    for f in sorted(os.listdir(folder)):
        if f.endswith(".png"):
            pool.images.add(f[:-4], os.path.join(folder, f), se.ImageLinkType.Embedded, se.AutoUpdateMode.Never)
    visu = app.create_visualobject(VISU)
    with Change(proj, visu) as mo:
        for p in mo.Properties:
            if p.GetType().Name == "VisualProperty":
                p.Size = SD.Size(plan["size"][0], plan["size"][1])
    ids = []
    with Change(proj, visu) as mo:
        vo = mo.Object
        for i, el in enumerate(plan["elements"]):
            e = make(el).CreateVisualElement(el.get("name", "E%d" % i))
            e.Id = vo.UniqueId
            e.OwningObjectGuid = vo.MetaObject.ObjectGuid
            vo.VisualElemList.Add(e)
            ids.append(e.Id)
    by_id = dict((x.id, x) for x in visu.visual_element_list)
    for i, el in enumerate(plan["elements"]):
        e = by_id[ids[i]]
        try:
            if el["kind"] == "image":
                if el.get("picvar"):
                    bind(e, "m_pBitmapID..stBitmapID", el["picvar"])
                if el.get("hide"):
                    bind(e, "m_pStateVariables..State.bInvisible", el["hide"])
                if el.get("move"):
                    bind(e, "m_pAbsoluteAnimation..Data.MoveBy.iX", el["move"][0])
                    bind(e, "m_pAbsoluteAnimation..Data.MoveBy.iY", el["move"][1])
            if el.get("grow"):
                bind(e, "m_pRelativeAnimation..MoveBottomRightBy.iX", el["grow"])
            if el.get("click"):
                act = visu.input_action_factory.create_execute_st_code(el["click"])
                e.add_input_action(act, se.InputActionEventType.OnMouseClick)
        except Exception as ex:
            notes.append("%s %s: %s" % (i, el.get("name", el["kind"]), ex))
    with Change(proj, visu) as mo:
        vo = mo.Object
        bg = vo.VisualElemList.Background
        bg.UseBackgroundColor = True
        bg.BackgroundColor = colour(plan["background"]).ToArgb()
        for i, el in enumerate(plan["elements"]):
            if el.get("radius"):
                x = vo.FindElementById(ids[i])
                x.GetVisualElemMember("m_Radius.m_RadiusSelectedValue", True, "VISU_ST_EXPLICIT").Value = "VISU_ST_EXPLICIT"
                x.GetVisualElemMember("m_Radius.m_iRadius", True, el["radius"]).Value = el["radius"]
    for t in proj.find(TASK, True):
        if t.is_task and not any(str(p).startswith("PRG_AirlockScene") for p in [getattr(q, "name", q) for q in t.pous]):
            t.pous.add("PRG_AirlockScene")
    print("Screen", VISU, len(ids), "elements,", len(notes), "notes")
    for n in notes[:20]:
        print("  ", n)


try:
    main()
except Exception as ex:
    import traceback
    notes.append(traceback.format_exc())
    print(notes[-1])
if os.path.exists(os.path.join(HERE, "log.txt")):
    codecs.open(os.path.join(HERE, "log.txt"), "w", "utf-8").write("\n".join(["done"] + notes))

# -*- coding: utf-8 -*-
# Builds one of the screens of this folder in the open CODESYS project: function blocks, program,
# pictures, visualization. CODESYS > Tools > Scripting > Execute Script File. The script asks which
# screen, which language, and whether to protect the commands with user groups.
# Tested with CODESYS 3.5.22.10. Existing objects of the same names are replaced. Nothing goes online,
# the project is not saved.
# The element creators (pictures, texts, colours) and the user groups are internal CODESYS interfaces,
# used the way codesys-mcp-toolkit does (MIT, https://github.com/johannesPettersson80/codesys-mcp-toolkit).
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

TASK = "MainTask"        # The program is called here
HERE = os.path.dirname(os.path.abspath(__file__))
REPOSITORY = os.path.dirname(HERE)
SOURCES = [HERE, os.path.join(REPOSITORY, "skills", "codesys-wago", "examples"),
           os.path.join(REPOSITORY, "skills", "codesys-wago", "examples", "applications")]
LANGUAGES = [("Francais", "fr"), ("English", "en")]
GROUPS = ["Operator", "Maintenance"]     # Maintenance may do all that Operator may
LANGUAGE, POOL, SECURE = "fr", "", False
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


def visualization_manager(app):
    for c in app.get_children(True):
        if str(c.type).strip("{}").lower() == "4d3fdb8f-ab50-4c35-9d3a-d4bb9bb9a628":
            return c
    raise Exception("no Visualization Manager")


def user_groups(proj, app):
    """Creates the groups when they are missing. No user: names and passwords are for the engineer to set."""
    vmg = visualization_manager(app)
    with Change(proj, vmg) as mo:
        vm = mo.Object
        um = getattr(vm, "VisuUserMgmt", None) or vm.CreateVisuUserManagement()
        gl = um.GetGroups()
        have = [str(g.Name).lower() for g in gl]
        for name in GROUPS:
            if name.lower() not in have:
                g = gl.Create(name)
                gl.AddGroupToObject(g, -1, um)
                g.GroupNameIndex = gl.AddGroupNameToGlobalTextList(vmg.guid, name)
    System.Activator.CreateInstance(find_type("_3S.CoDeSys.VisualObject.VisuUserMgmtLibraryInserter")).TryToInsertVisuUserMgmtLibrary(proj.handle, vmg.guid)
    vm = object_mgr().GetObjectToRead(proj.handle, vmg.guid).Object
    return dict((str(g.Name), int(g.Id)) for g in vm.VisuUserMgmt.GetGroups())


def rights(groups, lowest):
    """Everybody sees the element, only the groups from lowest on may use it."""
    from System.Collections import ArrayList
    info, kind = find_type("_3S.CoDeSys.VisualElem.VisuAccessRightInfo"), find_type("_3S.CoDeSys.VisualElem.VisuAccessRightType")
    out = ArrayList()
    out.Add(System.Activator.CreateInstance(info, "None", 0, System.Enum.Parse(kind, "OnlyVisible")))
    for name, gid in groups.items():
        may = name not in GROUPS or GROUPS.index(name) >= GROUPS.index(lowest)
        out.Add(System.Activator.CreateInstance(info, name, gid, System.Enum.Parse(kind, "Operable" if may else "OnlyVisible")))
    return out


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


def login(e):
    """The login button is an ordinary one with an action of its own."""
    if e["kind"] != "login":
        return e
    return dict(kind="round", x=e["x"], y=e["y"], w=e["w"], h=e["h"], radius=8, fill=0xFF1C2838, line=0xFF33435A, text=e["text"],
                font=["Segoe UI Semibold", 9, False, 0xFFEAF0F7], login=True)


def child(app, name):
    for c in app.get_children(False):
        if c.get_name().lower() == name.lower():
            return c
    return None


def add_pou(app, name):
    """A block from its .st file. A type written before the block becomes an object of its own."""
    path = [os.path.join(f, name + ".st") for f in SOURCES + [FOLDER] if os.path.exists(os.path.join(f, name + ".st"))][0]
    src = codecs.open(path, "r", "utf-8-sig").read().replace("\r\n", "\n")
    head = [m for m in ("FUNCTION_BLOCK " + name, "PROGRAM " + name) if m in src][0]
    decl, body = src.split("// ----- implementation -----")
    before, decl = decl[:decl.index(head)], decl[decl.index(head):]
    if "\nTYPE " in before:
        cut = before.index("{attribute") if "{attribute" in before else before.index("TYPE ")
        dut, before = before[cut:before.index("END_TYPE") + 8], before[:cut]
        t = dut[dut.index("TYPE ") + 5:].split()[0]
        obj = child(app, t) or app.create_dut(t, se.DutType.Enumeration)
        obj.textual_declaration.replace(dut + "\n")
    old = child(app, name)
    kind = se.PouType.Program if head.startswith("PROGRAM") else se.PouType.FunctionBlock
    pou = old or app.create_pou(name, kind)
    decl = before.strip() + "\n" + decl.strip() + "\n"
    if LANGUAGE == "en":
        decl = decl.replace("usiLang : USINT := 0", "usiLang : USINT := 1")
    pou.textual_declaration.replace(decl)
    pou.textual_implementation.replace(body.strip() + "\n")
    print("POU", name)


def ask():
    """Screen, language, protection. screen.txt next to this script answers without a dialog: boiler-room fr no"""
    names = sorted(d for d in os.listdir(HERE) if os.path.exists(os.path.join(HERE, d, "screen.json")))
    auto = os.path.join(HERE, "screen.txt")
    if os.path.exists(auto):
        n, l, p = open(auto).read().split()[:3]
        return n, l, p == "yes"
    ui = se.system.ui
    n = ui.choose("Screen / Ecran", names, True)
    l = ui.choose("Language / Langue", [a for a, _ in LANGUAGES], True) if n and n[0] >= 0 else None
    if not l or l[0] < 0:
        raise Exception("cancelled")
    p = ui.choose("Commands / Commandes", ["Free / Libres", "User groups Operator and Maintenance / Groupes d'utilisateurs"], True)
    return names[n[0]], LANGUAGES[l[0]][1], bool(p and p[0] == 1)


def main():
    proj = se.projects.primary
    if proj is None:
        raise Exception("Open a project first.")
    app = proj.active_application
    global FOLDER, LANGUAGE, POOL, SECURE
    name, LANGUAGE, SECURE = ask()
    FOLDER = os.path.join(HERE, name)
    plan = json.load(codecs.open(os.path.join(FOLDER, "screen.json"), "r", "utf-8"))
    VISU, POOL = plan["visu"], plan["pool"]
    lib = [o for o in app.get_children(False) if o.is_libman][0]
    there = " ".join(str(r.name) for r in lib.references)
    for l in plan["libraries"]:
        if l.split(",")[0] not in there:
            lib.add_library(l if "," in l else l + ", * (System)")
    for n in plan["pous"]:
        add_pou(app, n)
    for n in (VISU, POOL):
        old = child(app, n)
        if old is not None:
            old.remove()
    pool = app.create_imagepool(POOL)
    folder = os.path.join(FOLDER, "img")
    for f in sorted(os.listdir(folder)):
        if f[-4:] in (".png", ".jpg"):
            pool.images.add(f[:-4], os.path.join(folder, f), se.ImageLinkType.Embedded, se.AutoUpdateMode.Never)
    visu = app.create_visualobject(VISU)
    with Change(proj, visu) as mo:
        for p in mo.Properties:
            if p.GetType().Name == "VisualProperty":
                p.Size = SD.Size(plan["size"][0], plan["size"][1])
    plan["elements"] = [login(e) for e in plan["elements"] if e["kind"] != "login" or SECURE]
    groups = user_groups(proj, app) if SECURE else {}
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
            for k, m in enumerate(el.get("move") or []):
                if m:
                    bind(e, "m_pAbsoluteAnimation..Data.MoveBy." + ("iX", "iY")[k], m)
            if el.get("login"):
                act = System.Activator.CreateInstance(find_type("_3S.CoDeSys.VisualElem.VisuUserMgmtInputActionFactory")).CreateInputAction()
                e.add_input_action(act, se.InputActionEventType.OnMouseClick)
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
            if SECURE and el.get("right"):
                vo.FindElementById(ids[i]).UserManagementAccessRights = rights(groups, el["right"])
    for t in proj.find(TASK, True):
        if t.is_task and not any(str(p).startswith(plan["program"]) for p in [getattr(q, "name", q) for q in t.pous]):
            t.pous.add(plan["program"])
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

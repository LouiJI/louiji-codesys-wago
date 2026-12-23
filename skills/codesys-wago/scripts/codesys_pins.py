# -*- coding: utf-8 -*-
"""Write the pins of the WAGO libraries installed on this computer to a text file.

Run it INSIDE CODESYS V3.5: open a project with a WAGO controller, then
Tools > Scripting > Execute Script File. No documentation, bridge or network needed.

It asks which libraries to read:
- those of the open project: the project is not changed;
- every WAGO library installed: a copy of the project is saved beside it
  (<name>_pins.project) and the libraries are added to that copy only. Start from a
  small project: 119 libraries took 3 minutes in a small one, far more in a large one.

Result: references/local/pins-codesys.txt in the skill, or beside this script when
it was copied alone. The file describes the vendor's libraries: keep it for yourself.

The compiler's own description of each object is read through a service of CODESYS
that is not documented (LanguageModelMgr). Tested with 3.5.22.10.
"""
from __future__ import print_function
import codecs
import os
import re
import sys
import time

VENDOR = "wago"
SERVICE_HOLDERS = ("_3S.CoDeSys.RecipeManObject.APEnvironment",
                   "_3S.CoDeSys.VisualEditor.APEnvironment",
                   "_3S.CoDeSys.SecurityManager.APEnvironment")
KINDS = {"FunctionBlock": "FB", "Function": "FUNCTION", "Type": "TYPE", "VarGlobal": "GVL",
         "Interface": "INTERFACE", "Method": "METHOD"}
NOISE = ("fb_init", "fb_exit", "fb_reinit", "versionhistory")


def language_model():
    from System import AppDomain
    from System.Reflection import BindingFlags
    how = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static
    for holder in SERVICE_HOLDERS:
        for assembly in AppDomain.CurrentDomain.GetAssemblies():
            try:
                found = assembly.GetType(holder)
                prop = found.GetProperty("LanguageModelMgr", how) if found is not None else None
                value = prop.GetValue(None, None) if prop is not None else None
            except Exception:
                value = None
            if value is not None:
                return value
    raise RuntimeError("This CODESYS does not give access to its language model.")


def text(value):
    return u"" if value is None else u" ".join(unicode(value).split())


def attributes(obj):
    try:
        return [text(a).lower() for a in (obj.Attributes or [])]
    except Exception:
        return []


def note(obj, limit):
    """The vendor's comment on an object, first sentence, without its layout marks."""
    try:
        said = text(obj.Comment).lstrip(u"| ")
    except Exception:
        return u""
    said = re.split(r"\s\.\. |\*\*Graphical|\*\*Example|\*\*Interface", said)[0]
    said = re.sub(r"\*\*Function( Description)?\*\*|[`*{}]", u"", said)
    said = u" ".join(re.sub(r":\w+:|\s*\|\s*", u" ", said).split())
    return said if len(said) <= limit else said[:limit - 3] + u"..."


def pin(v, open_arrays):
    name, kind = text(v.OrgName or v.Name), text(v.Type)
    if name.lower() in open_arrays and kind.upper().startswith("POINTER TO "):
        kind = u"ARRAY [*] OF " + kind[len("POINTER TO "):]
    out = name + u":" + kind
    try:
        if v.Initial is not None:
            value = text(v.Initial)
            out += u":=" + (value if len(value) <= 120 else value[:117] + u"...")
    except Exception:
        pass
    said = note(v, 110)
    return out + (u" {" + said + u"}" if said else u"")


def describe(lmm, sig, app):
    """One line for one object, or None when there is nothing to call or fill."""
    kind = text(sig.POUType)
    variables = list(lmm.GetAllVariables(sig, app.guid) or []) or list(sig.All or [])
    names = [text(v.OrgName or v.Name) for v in variables]
    marker = "__array__info"
    open_arrays = set(n[:-len(marker)].lower() for n in names if n.lower().endswith(marker))
    groups = {"in": [], "inout": [], "out": [], "fields": []}
    own_name = text(sig.OrgName or sig.Name)
    # The compiler keeps the members of an enumeration as constants of the enumeration's own type.
    enum = kind == "VarGlobal" and bool(variables) and all(text(v.Type).lower() == own_name.lower() for v in variables)
    result = u""
    for v, name in zip(variables, names):
        if name.startswith("__") or name.lower().endswith(marker) or "hide" in attributes(v):
            continue
        if enum:
            groups["fields"].append(name + (u":=" + text(v.Initial) if v.Initial is not None else u""))
            continue
        flags = [f.strip() for f in text(v.Flags).split(",")]
        if kind in ("Function", "Method") and name.lower() == own_name.lower():
            result = text(v.Type)
        elif "Inout" in flags:
            groups["inout"].append(pin(v, open_arrays))
        elif "Input" in flags:
            groups["in"].append(pin(v, open_arrays))
        elif "Output" in flags:
            groups["out"].append(pin(v, open_arrays))
        elif kind not in ("FunctionBlock", "Function", "Method", "Program", "Interface"):
            groups["fields"].append(pin(v, open_arrays))
    line = u"%s (%s%s)" % (own_name, u"ENUM" if enum else KINDS.get(kind, kind), u" : " + result if result else u"")
    parts = [k + u": " + u", ".join(groups[k]) for k in ("in", "inout", "out") if groups[k]]
    if groups["fields"]:
        parts.append(u", ".join(groups["fields"]))
    said = note(sig, 220)
    return line + u"".join(u" | " + p for p in parts) + (u" | // " + said if said else u"")


def script_folder():
    for candidate in (globals().get("__file__"), sys.argv[0] if getattr(sys, "argv", None) else None):
        if candidate and os.path.isfile(candidate):
            return os.path.dirname(os.path.abspath(candidate))
    return os.path.dirname(projects.primary.path)


def target_file():
    here = script_folder()
    references = os.path.join(os.path.dirname(here), "references")
    if os.path.isdir(references):
        here = os.path.join(references, "local")
        if not os.path.isdir(here):
            os.makedirs(here)
    return os.path.join(here, "pins-codesys.txt")


def add_every_library(app, lmm):
    """Add each installed WAGO application library that is not loaded yet, newest version.

    CODESYS checks the whole project after each addition: count several seconds for each.
    The system libraries are not added, they come with the ones that use them."""
    manager = app.get_library_manager()
    have = set(text(c.LibraryPath).split(",")[0].strip().lower() for c in lmm.LibraryContexts)
    wanted = sorted(set((text(l.title), text(l.company)) for l in librarymanager.get_all_libraries(False)
                        if text(l.company).lower().startswith(VENDOR)
                        and text(l.title).startswith(("WagoApp", "WagoSol"))))
    wanted = [w for w in wanted if w[0].lower() not in have]
    refused, started = [], time.time()
    for number, (title, company) in enumerate(wanted, 1):
        print("%d/%d %s (%d s)" % (number, len(wanted), title, time.time() - started))
        try:
            manager.add_library("%s, * (%s)" % (title, company))
        except Exception as error:
            refused.append(u"%s: %s" % (title, text(error)))
    return refused


def main(everything=None):
    project = projects.primary
    if project is None:
        system.ui.error("Open a project with a WAGO controller first.")
        return
    if everything is None:
        choice = system.ui.choose("Which WAGO libraries should be read?",
                                  ["Those of this project (nothing is changed)",
                                   "Every WAGO library installed (in a copy of the project)"])
        if choice is None or choice[0] is None or choice[0] < 0:
            return
        everything = choice[0] == 1
    destination = target_file()
    refused = []
    if everything:
        if project.dirty:
            system.ui.error("Save the project first: the script works on a copy.")
            return
        base = os.path.splitext(project.path)[0]
        copy, n = base + "_pins.project", 2
        while os.path.exists(copy):
            copy, n = "%s_pins%d.project" % (base, n), n + 1
        project.save_as(copy)
        project = projects.primary
    app = project.active_application
    started = time.time()
    if everything:
        app.build()
        refused = add_every_library(app, language_model())
        project.save()
    app.build()
    lmm = language_model()
    count, failed, sections = 0, [], []
    for context in lmm.LibraryContexts:
        library = text(context.LibraryPath)
        if VENDOR not in library.lower():
            continue
        lines, seen = [], set()
        by_guid = {}
        signatures = list(context.GetAllSignaturesFlat())
        for sig in signatures:
            by_guid[sig.ObjectGuid] = text(sig.OrgName or sig.Name)
        for sig in signatures:
            name = text(sig.OrgName or sig.Name)
            if (not name or name.startswith("__") or name.lower() in NOISE
                    or text(sig.POUType) not in KINDS or "hide" in attributes(sig)):
                continue
            try:
                line = describe(lmm, sig, app)
            except Exception as error:
                failed.append(u"%s in %s: %s" % (name, library, text(error)))
                continue
            owner = by_guid.get(sig.ParentObjectGuid)
            if owner and owner != name:
                line = owner + u"." + line
            if line not in seen:
                seen.add(line)
                lines.append(line)
        if lines:
            sections.append((library, sorted(lines, key=lambda l: l.lower())))
            count += len(lines)
    with codecs.open(destination, "w", "utf-8") as out:
        out.write(u"Pins read in the installed libraries by codesys_pins.py, %s. Personal use: do not publish.\n" % time.strftime("%Y-%m-%d"))
        out.write(u"Format: name (kind) | in | inout | out, name:type:=default {comment of the vendor}, // what it does. '# library' starts each library.\n")
        for library, lines in sorted(sections, key=lambda s: s[0].lower()):
            out.write(u"\n# " + library + u"\n" + u"\n".join(lines) + u"\n")
        for title, items in ((u"Libraries that could not be added", refused), (u"Objects that could not be read", failed)):
            if items:
                out.write(u"\n## " + title + u"\n" + u"\n".join(items) + u"\n")
    message = "%d objects of %d libraries in %d s\n%s" % (count, len(sections), time.time() - started, destination)
    print(message)
    system.ui.info(message)


if __name__ == "__main__":
    main()

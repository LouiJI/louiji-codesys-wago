#!/usr/bin/env python3
"""Search your own local copy of the WAGO / CODESYS documentation.

This script contains no vendor documentation. It only reads files on the computer
where it runs, inside the folder that its user chose. It opens no network
connection and sends nothing. Point it at a folder you own:

    python wago_docs.py --docs "D:/WAGO/docs" libs
    python wago_docs.py find latching relay
    python wago_docs.py show FbLatchingRelay
    python wago_docs.py lib WagoAppBuilding
    python wago_docs.py grep "firmware backup"

The folder comes from --docs, else the WAGO_DOCS environment variable, else the
file ~/.codesys-wago.json ({"docs": "..."}), which `setup` writes for you, else
the private copy that `pack` wrote in references/local/docs of this skill.

Library reference files are named <Library>_v<version>_Complete_Documentation,
in .txt or .md, with one "## Name (KIND)"
section per object. `grep` also reads .txt, .md, .html and .pdf files.
Python 3.8+, standard library only; PDF search needs pdftotext or pypdf.
"""
import argparse
import hashlib
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

CONFIG = Path.home() / ".codesys-wago.json"
BUNDLE = Path(__file__).resolve().parent.parent / "references" / "local" / "docs"
MARK = "@@@ FILE "  # starts each document inside a packed file
LIB_FILE = re.compile(r"^(?P<lib>.+?)_v(?P<ver>[\d.]+)_Complete_Documentation\.(?:txt|md)$", re.I)
HEAD = re.compile(r"^## (?P<name>[A-Za-z_][\w.]*)(?: \((?P<kind>[A-Za-z ]+)\))?\s*\u00b6?\s*$")
SCOPES = {"input", "output", "inout", "constant", "input constant", "return", "static"}
# Whole-line confidentiality markings, as printed in a page footer or header.
MARKED = re.compile(r"^\W*(?:wago\W+)?(internal|confidential|interne|confidentiel)\W*$", re.I | re.M)


def unpacked():
    """Split the packed files once, in the temporary folder."""
    packs = sorted(BUNDLE.glob("*.pack.txt"))
    state = "|".join(f"{p}:{p.stat().st_mtime_ns}:{p.stat().st_size}" for p in packs)
    out = Path(tempfile.gettempdir()) / "codesys-wago-cache" / ("docs-" + hashlib.sha1(state.encode()).hexdigest()[:12])
    if not out.is_dir():
        out.parent.mkdir(parents=True, exist_ok=True)
        work = Path(tempfile.mkdtemp(dir=str(out.parent)))
        for pack in packs:
            target = None
            with open(pack, encoding="utf-8", errors="replace") as f:
                for line in f:
                    if line.startswith(MARK):
                        if target:
                            target.close()
                        target = open(work / Path(line[len(MARK):].strip()).name, "w", encoding="utf-8")
                    elif target:
                        target.write(line)
            if target:
                target.close()
        try:
            work.rename(out)
        except OSError:  # another call was faster
            shutil.rmtree(work, ignore_errors=True)
    return out


def docs_root(arg):
    value = arg or os.environ.get("WAGO_DOCS")
    if not value and CONFIG.is_file():
        try:
            value = json.loads(CONFIG.read_text(encoding="utf-8")).get("docs")
        except (ValueError, OSError):
            value = None
    if not value and BUNDLE.is_dir() and any(BUNDLE.glob("*.pack.txt")):
        return unpacked()
    if not value:
        sys.exit("No documentation folder set. Use --docs FOLDER, WAGO_DOCS, or: wago_docs.py setup FOLDER")
    root = Path(value).expanduser()
    if not root.is_dir():
        sys.exit(f"Documentation folder not found: {root}")
    return root


def version_key(text):
    return tuple(int(p) for p in text.split(".") if p.isdigit())


def libraries(root):
    """Newest file of each library: {name: (version, path)}."""
    found = {}
    for path in sorted(root.rglob("*_Complete_Documentation.*")):
        m = LIB_FILE.match(path.name)
        if not m:
            continue
        lib, ver = m["lib"], m["ver"]
        if lib not in found or version_key(ver) > version_key(found[lib][0]):
            found[lib] = (ver, path)
    return dict(sorted(found.items(), key=lambda kv: kv[0].lower()))


def sections(path):
    """Yield (name, kind, lines) for each object section."""
    name = kind = None
    body = []
    fenced = False
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith("```"):
                fenced = not fenced
            m = None if fenced else HEAD.match(line)
            if m:
                if name:
                    yield name, kind, body
                name, kind, body = m["name"], (m["kind"] or "").upper(), []
            elif name is not None:
                if line.startswith("## ") and not fenced:
                    yield name, kind, body
                    name, body = None, []
                else:
                    body.append(line)
    if name:
        yield name, kind, body


def cells(line):
    return [c.strip() for c in line.strip().strip("|").split("|")]


def interface(body):
    """Rows of the interface tables. A row that omits its scope inherits the last one."""
    rows, header, scope = [], None, ""
    for line in body:
        if not line.startswith("|"):
            header = None if not line.strip() else header
            continue
        c = cells(line)
        if "Name" in c and {"Type", "Initial", "Comment"} & set(c):
            header, scope = c, ""
            continue
        if header is None or all(set(x) <= {"-", ":"} for x in c):
            continue
        cols = header
        if header[0] == "Scope":
            if c[0].lower() in SCOPES:
                scope, c = c[0], c[1:]
            cols = header[1:]
        row = dict(zip(cols, c))
        row["Scope"] = scope
        rows.append(row)
    return rows


def prose(body, limit):
    out = []
    for line in body:
        t = line.strip()
        if t.startswith("```"):
            break
        if not t or t.startswith(("|", "#", "![")) or t in ("Graphical Illustration", "Function description",
                                                              "Graphical Illustration:", "Function Description"):
            continue
        if t.startswith("Interface variables"):
            continue
        out.append(t)
    text = " ".join(dict.fromkeys(out))
    return text if len(text) <= limit else text[:limit].rsplit(" ", 1)[0] + " ..."


def code(body):
    blocks, cur = [], None
    for line in body:
        if line.startswith("```"):
            if cur is None:
                cur = []
            else:
                blocks.append("\n".join(cur))
                cur = None
        elif cur is not None:
            cur.append(line)
    return blocks


def cmd_setup(args):
    root = Path(args.folder).expanduser().resolve()
    if not root.is_dir():
        sys.exit(f"Not a folder: {root}")
    CONFIG.write_text(json.dumps({"docs": str(root)}, indent=2), encoding="utf-8")
    print(f"Saved {root} in {CONFIG}; {len(libraries(root))} library reference(s) found.")


def cmd_pack(args, root):
    """Copy the newest library files into this skill, one file per family. Private use only."""
    BUNDLE.mkdir(parents=True, exist_ok=True)
    for old in BUNDLE.glob("*.pack.txt"):
        old.unlink()
    libs = libraries(root)
    for lib, (_, path) in libs.items():
        m = re.match(r"Wago(App|Sol|Sys|Types)", lib)
        with open(BUNDLE / f"{m[1].lower() if m else 'other'}.pack.txt", "a", encoding="utf-8") as f:
            text = path.read_text(encoding="utf-8", errors="replace").rstrip("\n")
            f.write(f"{MARK}{path.name}\n{text}\n")
    print(f"{len(libs)} libraries packed in {BUNDLE}. Vendor documentation: keep this copy private.")


def cmd_libs(args, root):
    pattern = (args.filter or "").lower()
    hits = [(n, v) for n, (v, _) in libraries(root).items() if pattern in n.lower()]
    for name, ver in hits:
        print(f"{name}  {ver}")
    print(f"-- {len(hits)} libraries")


def cmd_lib(args, root):
    libs = libraries(root)
    match = next((n for n in libs if n.lower() == args.name.lower()), None)
    if not match:
        near = [n for n in libs if args.name.lower() in n.lower()]
        sys.exit("Library not found." + (" Did you mean: " + ", ".join(near) if near else ""))
    ver, path = libs[match]
    print(f"{match} {ver}")
    seen = set()
    for name, kind, body in sections(path):
        if kind not in ("FB", "FUN", "STRUCT", "ENUM", "PARAMS") or name in seen or name.lower().startswith("doc"):
            continue
        if kind in ("STRUCT", "ENUM", "PARAMS") and not args.all:
            continue
        seen.add(name)
        print(f"  {kind:6} {name} - {prose(body, 110)}")


def cmd_find(args, root):
    terms = [t.lower() for t in args.terms]
    hits = []
    for lib, (ver, path) in libraries(root).items():
        if args.lib and args.lib.lower() not in lib.lower():
            continue
        seen = set()
        for name, kind, body in sections(path):
            if kind not in ("FB", "FUN") or name in seen or name.lower().startswith("doc"):
                continue
            seen.add(name)
            low, text = name.lower(), prose(body, 1500).lower()
            score = 0
            for t in terms:
                here = (6 if t in low else 0) + (2 if t in lib.lower() else 0) + min(text.count(t), 3)
                if not here:
                    score = 0
                    break
                score += here
            if score:
                hits.append((score, lib, ver, kind, name, prose(body, 140)))
    hits.sort(key=lambda h: (-h[0], h[1], h[4]))
    for _, lib, ver, kind, name, text in hits[: args.limit]:
        print(f"{lib}.{name} ({kind}, {ver})\n    {text}")
    print(f"-- {len(hits)} match(es)" + (f", first {args.limit} shown" if len(hits) > args.limit else ""))
    if not hits:
        print("Every word must match. Try fewer words, English or German terms, or `grep`.")


def cmd_show(args, root):
    want = args.symbol
    lib_wanted, _, short = want.rpartition(".")
    found = 0
    for lib, (ver, path) in libraries(root).items():
        if args.lib and args.lib.lower() != lib.lower():
            continue
        best, members = None, []
        for name, kind, body in sections(path):
            low = name.lower()
            if low == want.lower() or (lib_wanted.lower() == lib.lower() and low == short.lower()):
                if best is None or (kind and not best[1]):
                    best = (name, kind, body)
            elif best and low.startswith(best[0].lower() + ".") and kind in ("METH", "PROP"):
                members.append(f"{name.split('.', 1)[1]} ({kind})")
        if not best:
            continue
        found += 1
        name, kind, body = best
        print(f"=== {lib}.{name} ({kind or '?'})  library {ver}")
        for r in interface(body):
            init = f" := {r['Initial']}" if r.get("Initial") else ""
            print(f"  {r['Scope'] or '-':7} {r.get('Name', ''):28} {r.get('Type', '')}{init}"
                  + (f"  // {r['Comment'][:160]}" if r.get("Comment") else ""))
        if members:
            print("  members: " + ", ".join(dict.fromkeys(members)))
        text = prose(body, args.chars)
        if text:
            print("\n  " + text)
        for block in code(body)[: 1 if args.example else 0]:
            print("\n--- example from the documentation (local use only) ---\n" + block)
        print()
    if not found:
        sys.exit("Symbol not found. Try: find " + want)


def pdf_pages(path):
    """Text of each page, cached outside the documentation folder."""
    st = path.stat()
    key = hashlib.sha1(f"{path}|{st.st_mtime_ns}|{st.st_size}".encode()).hexdigest()
    cache = Path(tempfile.gettempdir()) / "codesys-wago-cache" / f"{key}.txt"
    if cache.is_file():
        return cache.read_text(encoding="utf-8").split("\f")
    if shutil.which("pdftotext"):
        r = subprocess.run(["pdftotext", "-layout", "-enc", "UTF-8", str(path), "-"], capture_output=True)
        text = r.stdout.decode("utf-8", "replace")
    else:
        try:
            from pypdf import PdfReader
        except ImportError:
            return None
        try:
            text = "\f".join((p.extract_text() or "") for p in PdfReader(str(path)).pages)
        except Exception as e:  # a damaged PDF must not stop the search
            print(f"!! cannot read {path.name}: {e}", file=sys.stderr)
            return []
    cache.parent.mkdir(parents=True, exist_ok=True)
    cache.write_text(text, encoding="utf-8")
    return text.split("\f")


def cmd_grep(args, root):
    rx = re.compile(args.pattern, re.I)
    shown = skipped = hidden = 0
    for path in sorted(root.rglob("*")):
        ext = path.suffix.lower()
        if not path.is_file() or ext not in (".pdf", ".txt", ".md", ".html", ".htm"):
            continue
        if args.file and args.file.lower() not in str(path.relative_to(root)).lower():
            continue
        if ext == ".pdf":
            pages = pdf_pages(path)
            if pages is None:
                skipped += 1
                continue
            unit = "p."
        else:
            text = path.read_text(encoding="utf-8", errors="replace")
            if ext.startswith(".htm"):
                text = html.unescape(re.sub(r"<(script|style).*?</\1>|<[^>]+>", " ", text, flags=re.S | re.I))
            pages, unit = [text], ""
        marked = bool(MARKED.search("\n".join(pages[:4])))
        if marked and not args.include_internal:
            if rx.search("\n".join(pages)):
                hidden += 1
            continue
        tag = "  [marked internal/confidential: do not quote or publish]" if marked else ""
        count = 0
        for i, page in enumerate(pages, 1):
            for m in rx.finditer(page):
                if not count:
                    print(f"{path.relative_to(root)}{tag}")
                snippet = " ".join(page[max(0, m.start() - 90): m.end() + 130].split())
                print(f"  {unit + str(i) + ': ' if unit else ''}{snippet}")
                count += 1
                shown += 1
                break  # one hit a page is enough to locate it
            if count >= args.per_file or shown >= args.limit:
                break
        if shown >= args.limit:
            print("-- limit reached, narrow with --file or a longer pattern")
            break
    if skipped:
        print(f"-- {skipped} PDF skipped: install pdftotext (poppler) or `pip install pypdf`")
    if hidden:
        print(f"-- {hidden} matching file(s) marked internal or confidential left out (--include-internal to show them)")
    if not shown:
        print("-- nothing found")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    p = argparse.ArgumentParser(description="Search a local copy of the WAGO / CODESYS documentation.")
    p.add_argument("--docs", help="documentation folder")
    s = p.add_subparsers(dest="cmd", required=True)
    c = s.add_parser("setup", help="remember the documentation folder"); c.add_argument("folder")
    s.add_parser("pack", help="put a private copy of the library files in this skill")
    c = s.add_parser("libs", help="list documented libraries"); c.add_argument("filter", nargs="?")
    c = s.add_parser("lib", help="blocks of one library"); c.add_argument("name"); c.add_argument("--all", action="store_true", help="also structs, enums, parameters")
    c = s.add_parser("find", help="find a block by need"); c.add_argument("terms", nargs="+"); c.add_argument("--lib"); c.add_argument("--limit", type=int, default=15)
    c = s.add_parser("show", help="interface of one object"); c.add_argument("symbol"); c.add_argument("--lib"); c.add_argument("--chars", type=int, default=900); c.add_argument("--example", action="store_true")
    c = s.add_parser("grep", help="search manuals (txt, md, html, pdf)"); c.add_argument("pattern"); c.add_argument("--file"); c.add_argument("--limit", type=int, default=30); c.add_argument("--per-file", type=int, default=5); c.add_argument("--include-internal", action="store_true", help="also show files marked internal or confidential")
    args = p.parse_args()
    if args.cmd == "setup":
        return cmd_setup(args)
    globals()["cmd_" + args.cmd](args, docs_root(args.docs))


if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:  # output cut by head or a pager
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())

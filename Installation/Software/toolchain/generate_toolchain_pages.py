#!/usr/bin/env python3
"""
Make the compiler and tool reference pages from the data files.

Reads every Installation/Software/<folder>/toolchain.yaml, checks it against
toolchain.schema.json, and writes:

  - <folder>/TOOLCHAIN.md          one page per product (never edit it by hand)
  - toolchain/README.md            the overview of every product

Run from the repository root or from anywhere:

    python3 Installation/Software/toolchain/generate_toolchain_pages.py
    python3 Installation/Software/toolchain/generate_toolchain_pages.py --check

--check writes nothing and exits 1 when a page on disk differs from what the
data files give (a page edited by hand, or data changed without making the
pages again).

Needs PyYAML and jsonschema (pip install pyyaml jsonschema).
"""
import argparse
import json
import sys
from pathlib import Path

import yaml

try:
    import jsonschema
except ImportError:  # the schema check is then skipped, and said so
    jsonschema = None

HERE = Path(__file__).resolve().parent
SOFTWARE = HERE.parent
SCHEMA = HERE / "toolchain.schema.json"

GENERATED = ("<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py "
             "from toolchain.yaml. Do not edit: change the YAML and run the script. -->")


def load_all():
    """Every toolchain.yaml under Installation/Software, sorted by folder."""
    out = []
    schema = json.loads(SCHEMA.read_text(encoding="utf-8"))
    errors = 0
    for path in sorted(SOFTWARE.glob("*/toolchain.yaml")):
        data = yaml.safe_load(path.read_text(encoding="utf-8"))
        if jsonschema is not None:
            v = jsonschema.Draft7Validator(schema)
            for e in v.iter_errors(data):
                errors += 1
                where = "/".join(str(p) for p in e.absolute_path)
                print(f"SCHEMA {path.relative_to(SOFTWARE)}: {where}: {e.message}", file=sys.stderr)
        out.append((path.parent, data))
    if jsonschema is None:
        print("NOTE: jsonschema is not installed; the data files were NOT checked against the schema",
              file=sys.stderr)
    return out, errors


def cell(text):
    """One table cell: no line breaks, no bare pipe."""
    return str(text).replace("\n", " ").replace("|", "\\|")


def loc_text(loc):
    parts = [f"{loc['kind']}: `{loc['path']}`"]
    if loc.get("volume"):
        parts.append(f"volume `{loc['volume']}`")
    if loc.get("sintran"):
        parts.append(f"as `{loc['sintran']}`")
    if loc.get("md5"):
        parts.append(f"md5 here `{loc['md5']}`")
    if loc.get("note"):
        parts.append(loc["note"])
    return ", ".join(parts)


def state_line(s):
    ev = ""
    if s.get("evidence"):
        ev = " Evidence: " + "; ".join(s["evidence"]) + "."
    return f"**{s['result']}**. {s['detail'].strip()}{ev}"


def product_page(folder, d):
    L = [GENERATED, ""]
    L.append(f"# {d['product']}: files, install and state")
    L.append("")
    L.append(f"{d['title']} ({d['article']}), {d['cpu']}, versions {d['versions']}.")
    L.append("")
    L.append(d["summary"].strip())
    L.append("")
    back = "Back to the [compiler and tool overview](../toolchain/README.md)."
    # Not every product folder has a README (ND-210526 has none): no link to a missing page.
    if (folder / "README.md").exists():
        back += " Product page: [README.md](README.md)."
    L.append(back)
    L.append("")
    L.append("## State")
    L.append("")
    L.append("| Where | State |")
    L.append("|---|---|")
    L.append(f"| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | "
             f"{cell(state_line(d['state']['shell']))} |")
    L.append(f"| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | {cell(state_line(d['state']['lane2']))} |")
    L.append("")
    L.append("No real ND hardware was used for any result on this page.")
    L.append("")
    L.append("## Files")
    L.append("")
    L.append("`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. "
             "Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; "
             "`plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data "
             "shipped it.")
    L.append("")
    L.append("| File | Bytes | md5 | Kind | Parity | What it is for |")
    L.append("|---|---|---|---|---|---|")
    for f in d["files"]:
        name = f"`{f['name']}`" + {True: "", False: " **NOT ORIGINAL**"}.get(f["original"], " (origin not known)")
        L.append(f"| {name} | {f['size']} | `{f['md5']}` | {f['content']} | {f['parity']} | {cell(f['purpose'])} |")
    L.append("")
    L.append("### Where each file comes from and where the shell has it")
    L.append("")
    for f in d["files"]:
        L.append(f"- `{f['name']}`")
        for s in f["sources"]:
            L.append(f"  - from {loc_text(s)}")
        for s in f.get("shell", []):
            L.append(f"  - shell root: {loc_text(s)}")
        if not f.get("shell"):
            L.append("  - shell root: not installed there")
    L.append("")
    texts = [f for f in d["files"] if f.get("key_lines") or f.get("full_text")]
    if texts:
        L.append("## What the text files say")
        L.append("")
        for f in texts:
            L.append(f"### `{f['name']}`")
            L.append("")
            if f.get("key_lines"):
                L.append("| Line | What it does |")
                L.append("|---|---|")
                for k in f["key_lines"]:
                    L.append(f"| `{cell(k['line'])}` | {cell(k['meaning'])} |")
                L.append("")
            if f.get("full_text"):
                full = folder / f["full_text"]
                if full.is_file():
                    body = full.read_text(encoding="utf-8", errors="replace").rstrip("\n")
                    L.append("<details><summary>Full text (bit 7 cleared, LF line ends)</summary>")
                    L.append("")
                    L.append("```text")
                    L.append(body)
                    L.append("```")
                    L.append("")
                    L.append("</details>")
                    L.append("")
                L.append(f"File: [{f['full_text']}]({f['full_text']})")
                L.append("")
    L.append("## Install on SINTRAN III")
    L.append("")
    L.append(d["install"].strip())
    L.append("")
    L.append("## Copy out to the shell root")
    L.append("")
    L.append(d["copy_out"].strip())
    L.append("")
    L.append("## Manuals")
    L.append("")
    if d["manuals"]:
        for m in d["manuals"]:
            t = f"[{m['id']} {m['title']}]({m['link']})" if m.get("link") else f"{m['id']} {m['title']} (not in NDInsight)"
            if m.get("sections"):
                t += f": {m['sections']}"
            L.append(f"- {t}")
    else:
        L.append("- not known")
    L.append("")
    L.append("## Known faults and open questions")
    L.append("")
    if d.get("faults"):
        for x in d["faults"]:
            L.append(f"- {x.strip()}")
    else:
        L.append("- none recorded")
    L.append("")
    if d.get("notes"):
        L.append("## Notes")
        L.append("")
        L.append(d["notes"].strip())
        L.append("")
    L.append("---")
    L.append(f"Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.")
    L.append("")
    return "\n".join(L)


def overview(items):
    L = [GENERATED, ""]
    L.append("# ND compilers and tools: what each needs, where it comes from, how it runs")
    L.append("")
    L.append("The guide for getting the Norsk Data compilers and tools to work on a new system: every "
             "file each one needs, the floppy or disk image it comes from, how to install it on "
             "SINTRAN III, how to copy it out to the folders the nd100x and nd500x shells use, the "
             "manuals, and how far it runs today.")
    L.append("")
    L.append("- **Data:** one `toolchain.yaml` per product, beside its page, in the product folder "
             "(schema: [toolchain.schema.json](toolchain.schema.json)). A fact that is not known is "
             "written `not known`, never guessed.")
    L.append("- **Pages:** `TOOLCHAIN.md` in each product folder and this overview, made by "
             "[generate_toolchain_pages.py](generate_toolchain_pages.py). Do not edit them by hand.")
    L.append("- **Check:** [check_toolchain_files.py](check_toolchain_files.py) reads every data file and "
             "checks each file by md5 against the nd500x shell root (`ND500USERS`), the nd100x shell root "
             "(`ND100USERS`), the norskdata-software-archive, the owner's disk images and nd-lang. It "
             "reports missing and changed files. Run it in WSL; see its header for the folders it reads.")
    L.append("- **Rule:** whoever gets a compiler or tool working updates its `toolchain.yaml` and runs "
             "the generator in the same commit.")
    L.append("")
    L.append("Two places a program runs here, neither real ND hardware: **the shell** (nd100x `--shell` or "
             "nd500x `--monitor`, no SINTRAN, ndmonlib answers the monitor calls) and **lane 2** (real "
             "SINTRAN III VSX/500 L booted on nd100x, with its emulated ND-5000).")
    L.append("")
    for cpu in ("ND-500", "ND-100"):
        L.append(f"## {cpu}")
        L.append("")
        L.append("| Product | Article | Versions | Files | In the shell | On lane 2 | Page |")
        L.append("|---|---|---|---|---|---|---|")
        for folder, d in items:
            if d["cpu"] != cpu:
                continue
            n = len(d["files"])
            no = sum(1 for f in d["files"] if f["original"] is False)
            files = f"{n}" + (f" ({no} not original)" if no else "")
            rel = f"../{folder.name}/TOOLCHAIN.md"
            L.append(f"| {d['product']} | {d['article']} | {d['versions']} | {files} | "
                     f"{cell(d['state']['shell']['result'])} | {cell(d['state']['lane2']['result'])} | "
                     f"[{folder.name}]({rel}) |")
        L.append("")
    L.append("## How to add or change a product")
    L.append("")
    L.append("1. Edit or add `Installation/Software/<folder>/toolchain.yaml` (copy an existing one).")
    L.append("2. Full texts of job, mode and config files go into `<folder>/files/` (bit 7 cleared, LF "
             "line ends) and are named in `full_text`; the page shows them folded.")
    L.append("3. `python3 Installation/Software/toolchain/generate_toolchain_pages.py`")
    L.append("4. `python3 Installation/Software/toolchain/check_toolchain_files.py` (in WSL).")
    L.append("5. Commit the YAML, the made pages and any `files/` together.")
    L.append("")
    return "\n".join(L)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="write nothing; exit 1 if a page is out of date")
    a = ap.parse_args()
    items, errors = load_all()
    if errors:
        print(f"{errors} schema error(s); nothing written", file=sys.stderr)
        return 1
    pages = [(folder / "TOOLCHAIN.md", product_page(folder, d)) for folder, d in items]
    pages.append((HERE / "README.md", overview(items)))
    stale = 0
    for path, text in pages:
        # A Windows checkout may hold the page with CR LF line ends; that is not a difference.
        old = path.read_text(encoding="utf-8").replace("\r\n", "\n") if path.exists() else None
        if old == text:
            continue
        if a.check:
            stale += 1
            print(f"OUT OF DATE {path.relative_to(SOFTWARE)}")
        else:
            path.write_text(text, encoding="utf-8", newline="\n")
            print(f"wrote {path.relative_to(SOFTWARE)}")
    print(f"{len(items)} product(s), {len(pages)} page(s)" + (f", {stale} out of date" if a.check else ""))
    return 1 if stale else 0


if __name__ == "__main__":
    sys.exit(main())

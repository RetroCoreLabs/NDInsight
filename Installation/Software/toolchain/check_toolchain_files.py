#!/usr/bin/env python3
"""
Check every file the compiler and tool data files list, by md5.

Reads every Installation/Software/<folder>/toolchain.yaml. For each file and each
place it is listed (its sources and its shell copies) the bytes are read and their
md5 is compared with the md5 in the data file (or the md5 given for that place).

Run it in WSL (it needs ndtool to read SINTRAN disk images):

    python3 Installation/Software/toolchain/check_toolchain_files.py [-v] [--only FOLDER]

Where the places are. Each is an environment variable; the default is used when
it is not set, and a place with no default is NOT CHECKED until it is set:

    ND500USERS   the nd500x shell root               default ~/ND500USERS
    ND100USERS   the nd100x shell root               default ~/ND100USERS
    ND_ARCHIVE   norskdata-software-archive checkout  default ~/repos/norskdata-software-archive
    ND100X       nd100x checkout (its packs)          default ~/repos/nd100x
    ND_IMAGES    the owner's folder of ND disk images no default
    NDLANG       nd-lang checkout                     no default
    ND_VENDOR    the owner's folder of ND-500 vendor files (the "ND/500" tree) no default

Disk images are only read (ndtool -x on an image that is never written; archive
images are unpacked into a temporary folder that is removed at the end).

Result per place: OK, CHANGED (other md5), MISSING (no such file), NOT CHECKED
(the place is not set up on this machine, or ndtool is missing).
Exit code: 0 all OK; 1 something MISSING or CHANGED; 2 no fault but something NOT CHECKED.
"""
import argparse
import gzip
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import yaml

HERE = Path(__file__).resolve().parent
SOFTWARE = HERE.parent

ROOTS = {
    "nd500users": ("ND500USERS", "~/ND500USERS"),
    "nd100users": ("ND100USERS", "~/ND100USERS"),
    "archive": ("ND_ARCHIVE", "~/repos/norskdata-software-archive"),
    "nd100x-pack": ("ND100X", "~/repos/nd100x"),
    "image": ("ND_IMAGES", None),
    "nd-lang": ("NDLANG", None),
    "host-folder": ("ND_VENDOR", None),
}


def root_of(kind):
    var, default = ROOTS[kind]
    value = os.environ.get(var) or default
    if not value:
        return None, f"{var} not set"
    p = Path(os.path.expanduser(value))
    if not p.exists():
        return None, f"{var} = {p} does not exist"
    return p, None


def md5_of(path):
    h = hashlib.md5()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


class Images:
    """Unpacks and extracts each disk image once per run."""

    def __init__(self, tmp):
        self.tmp = Path(tmp)
        self.done = {}
        self.ndtool = shutil.which("ndtool")

    def extract(self, image_path):
        key = str(image_path)
        if key in self.done:
            return self.done[key]
        n = len(self.done)
        work = self.tmp / f"img{n}"
        work.mkdir()
        img = image_path
        if image_path.suffix == ".gz":
            img = work / "image.img"
            with gzip.open(image_path, "rb") as src, open(img, "wb") as dst:
                shutil.copyfileobj(src, dst)
        out = work / "x"
        r = subprocess.run([self.ndtool, "-x", "-d", "-o", str(out), str(img)],
                           stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True, errors="replace")
        if img != image_path:
            img.unlink()
        self.done[key] = (out, None if out.exists() else f"ndtool failed: {r.stderr.strip()[:200]}")
        return self.done[key]


def sintran_to_host(sintran):
    """USER/NAME:TYPE -> USER/NAME.TYPE, the name ndtool -x -d writes."""
    user, _, name = sintran.partition("/")
    name = name.split(";")[0].replace(":", ".")
    return Path(user) / name


def check_place(loc, want, images):
    kind = loc["kind"]
    root, why = root_of(kind)
    if root is None:
        return "NOT CHECKED", why
    target = root / loc["path"]
    if kind in ("archive", "image", "nd100x-pack"):
        if images.ndtool is None:
            return "NOT CHECKED", "ndtool not found"
        if not target.is_file():
            return "MISSING", f"image {target} not there"
        if not loc.get("sintran"):
            return "NOT CHECKED", "no sintran name given for the file in the image"
        out, err = images.extract(target)
        if err:
            return "NOT CHECKED", err
        host = out / sintran_to_host(loc["sintran"])
        if not host.is_file():
            return "MISSING", f"{loc['sintran']} not in {loc['path']}"
        got = md5_of(host)
    else:
        if not target.is_file():
            return "MISSING", str(target)
        got = md5_of(target)
    if got != want:
        return "CHANGED", f"md5 {got}, expected {want}"
    return "OK", ""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("-v", action="store_true", help="also print every OK")
    ap.add_argument("--only", help="check one product folder only, e.g. ND-211224")
    a = ap.parse_args()
    counts = {"OK": 0, "CHANGED": 0, "MISSING": 0, "NOT CHECKED": 0}
    with tempfile.TemporaryDirectory(prefix="nd-toolchain-check-") as tmp:
        images = Images(tmp)
        for path in sorted(SOFTWARE.glob("*/toolchain.yaml")):
            folder = path.parent.name
            if a.only and folder != a.only:
                continue
            d = yaml.safe_load(path.read_text(encoding="utf-8"))
            print(f"== {folder} {d['product']}")
            for f in d["files"]:
                if f["md5"] == "not known":
                    counts["NOT CHECKED"] += 1
                    print(f"  NOT CHECKED  {f['name']}: md5 not known")
                    continue
                places = [("source", s) for s in f["sources"]] + [("shell", s) for s in f.get("shell", [])]
                for role, loc in places:
                    want = loc.get("md5") or f["md5"]
                    status, why = check_place(loc, want, images)
                    counts[status] += 1
                    if status != "OK" or a.v:
                        where = f"{role} {loc['kind']}:{loc['path']}" + (f" {loc['sintran']}" if loc.get("sintran") else "")
                        print(f"  {status:<11}  {f['name']}  [{where}]" + (f"  {why}" if why else ""))
    print()
    print("  ".join(f"{k}: {v}" for k, v in counts.items()))
    if counts["CHANGED"] or counts["MISSING"]:
        return 1
    if counts["NOT CHECKED"]:
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())

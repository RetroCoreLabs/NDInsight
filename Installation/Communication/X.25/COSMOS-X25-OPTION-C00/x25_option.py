#!/usr/bin/env python
"""x25_option.py - pack and install the COSMOS X.25 Option (ND product 210573, version C00).

Three commands:

  extract SOURCE_IMAGE   Read the option out of a SINTRAN pack that already has it and
                         write files/, readable/ and manifest.json next to this script.
  install TARGET_IMAGE   Copy the option into a SINTRAN pack that does not have it.
  check   IMAGE          Compare a pack against manifest.json, byte for byte.

WHAT IS COPIED, AND WHY EXACTLY THIS
  group "option"        every file of user X25-NETWORK (the programs, the load and
                        start mode files, the profile, the sample sessions)
  group "prerequisite"  (SYSTEM)PERFORM-G00:PROG and PERFORM-LIB-G00:MCRO. The X.25
                        Operator Guide, section 2.2, lists "the PERFORM subsystem" as a
                        requirement. It is not part of the X.25 option itself.
  group "log"           (RT)X25-PL-LL:LOGD (a contiguous file of 64 pages) and
                        (RT)COS-X25NS:LOGS (an empty file). They are created empty, with
                        the same shape the working pack has.

HOW THE FILES ARE COPIED
  Byte for byte. No parity change at all: a real ND pack is MIXED (some text files carry
  even parity, some do not), so any rule like "text gets parity" is a guess. Copying the
  raw bytes reproduces the original exactly. Sparse holes (pages with no disk block)
  are kept, and the 15-bit access word of each file is stamped on it, because a file
  with the wrong access is invisible to other users while the pack is still valid.

WHAT THIS DOES NOT DO
  It does not load anything into SINTRAN. The segments (X25COM, X25CMD, X25LINK, X25PACK,
  X25NS) are made later, on the running machine, by the mode file X25-SYS-LOAD. See
  README.md.

NEEDS the norskdata-ndfs Python library. Set the environment variable NDFS_REPO to the
checkout of norskdata-ndfs (the folder that holds ndfs-py), or put ndfs on PYTHONPATH.
Do not run this with python -I, which ignores both.
"""

import argparse
import hashlib
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FILES_DIR = os.path.join(HERE, "files")
READABLE_DIR = os.path.join(HERE, "readable")
MANIFEST_PATH = os.path.join(HERE, "manifest.json")

OPTION_USER = "X25-NETWORK"
# Pages the working pack reserves for the option's user (it uses 518 of them).
OPTION_QUOTA = 550
# Types whose text is worth a human-readable copy (parity stripped, CR turned into a newline).
TEXT_TYPES = ("MODE", "LIST")


def load_ndfs():
    """Import the NDFS library, finding it through NDFS_REPO if that is set."""
    repo = os.environ.get("NDFS_REPO")
    if repo:
        sys.path.insert(0, os.path.join(repo, "ndfs-py", "src"))
    try:
        from ndfs import NdfsFileSystem
    except ImportError:
        sys.exit("cannot import ndfs. Set NDFS_REPO to your norskdata-ndfs checkout "
                 "(the folder that holds ndfs-py).")
    return NdfsFileSystem


def ndfs_path(user, name, ftype):
    """SINTRAN spelling of a file: USER/NAME:TYPE."""
    return "%s/%s:%s" % (user, name, ftype)


def host_name(name, ftype):
    """A colon cannot be part of a Windows file name, so NAME:TYPE becomes NAME.TYPE."""
    return "%s.%s" % (name, ftype)


def sha256_of(data):
    return hashlib.sha256(data).hexdigest()


def group_of(entry):
    """Which part of the option an object belongs to, or None if it is not ours."""
    if entry.user_name == OPTION_USER:
        return "option"
    if (entry.user_name == "SYSTEM" and entry.object_name.startswith("PERFORM-")
            and entry.type in ("PROG", "MCRO")):
        return "prerequisite"
    if entry.user_name == "RT" and entry.object_name in ("X25-PL-LL", "COS-X25NS"):
        return "log"
    return None


def holes_of(fs, path):
    """Logical page numbers that have no disk block (block id 0 = a real hole)."""
    blocks = fs.get_file_blocks(path)
    holes = []
    for i in range(len(blocks)):
        if blocks[i] == 0:
            holes.append(i)
    return holes


def load_manifest():
    if not os.path.isfile(MANIFEST_PATH):
        sys.exit("manifest.json is missing. Run 'extract' first, or restore the folder.")
    with open(MANIFEST_PATH, "r", encoding="ascii") as f:
        return json.load(f)


def open_image(path, read_only):
    NdfsFileSystem = load_ndfs()
    with open(path, "rb") as f:
        raw = f.read()
    return raw, NdfsFileSystem(raw, read_only=read_only)


# ---------------------------------------------------------------- extract

def cmd_extract(args):
    raw, fs = open_image(args.image, True)
    found = []
    for e in fs.get_object_entries():
        g = group_of(e)
        if g is not None:
            found.append((g, e))
    if not found:
        sys.exit("no X.25 option files found on %s" % os.path.basename(args.image))

    order = {"prerequisite": 0, "option": 1, "log": 2}
    found.sort(key=lambda t: (order[t[0]], t[1].user_name, t[1].object_name, t[1].type))

    os.makedirs(FILES_DIR, exist_ok=True)
    os.makedirs(READABLE_DIR, exist_ok=True)
    entries = []
    for g, e in found:
        path = ndfs_path(e.user_name, e.object_name, e.type)
        item = {
            "group": g,
            "user": e.user_name,
            "name": e.object_name,
            "type": e.type,
            "access_bits": e.access_bits,
            "bytes": e.bytes_in_file,
            "pages": e.pages_in_file,
        }
        if g == "log":
            # Log files are made empty on the target. A contiguous one keeps its page count.
            if e.pages_in_file > 0:
                item["kind"] = "contiguous-empty"
            else:
                item["kind"] = "empty"
            entries.append(item)
            continue

        data = fs.read_file(path, parity="none")
        if len(data) != e.bytes_in_file:
            sys.exit("size mismatch reading %s: %d read, %d in the directory"
                     % (path, len(data), e.bytes_in_file))
        item["kind"] = "file"
        item["holes"] = holes_of(fs, path)
        item["sha256"] = sha256_of(data)
        sub = os.path.join(FILES_DIR, e.user_name)
        os.makedirs(sub, exist_ok=True)
        with open(os.path.join(sub, host_name(e.object_name, e.type)), "wb") as f:
            f.write(data)
        if e.type in TEXT_TYPES:
            text = fs.read_file(path, parity="strip")
            text = text.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
            sub2 = os.path.join(READABLE_DIR, e.user_name)
            os.makedirs(sub2, exist_ok=True)
            with open(os.path.join(sub2, host_name(e.object_name, e.type) + ".txt"), "wb") as f:
                f.write(text)
        entries.append(item)

    manifest = {
        "product": "COSMOS X.25 Option (HDLC DMA), ND 210573, version C00",
        "source_image": os.path.basename(args.image),
        "source_volume": fs.get_directory_name(),
        "option_user": OPTION_USER,
        "option_quota_pages": OPTION_QUOTA,
        "entries": entries,
    }
    with open(MANIFEST_PATH, "w", encoding="ascii", newline="\n") as f:
        json.dump(manifest, f, indent=1)
        f.write("\n")
    counts = {}
    for item in entries:
        counts[item["group"]] = counts.get(item["group"], 0) + 1
    print("extracted %d entries: %s" % (len(entries), counts))


# ---------------------------------------------------------------- compare / check

def compare_against_manifest(fs, manifest):
    """Return a list of problem strings; an empty list means the pack matches."""
    problems = []
    by_path = {}
    for e in fs.get_object_entries():
        by_path[ndfs_path(e.user_name, e.object_name, e.type)] = e

    users = {}
    for u in fs.get_users():
        users[u.user_name] = u
    if manifest["option_user"] not in users:
        problems.append("user %s is missing" % manifest["option_user"])

    for item in manifest["entries"]:
        path = ndfs_path(item["user"], item["name"], item["type"])
        e = by_path.get(path)
        if e is None:
            problems.append("missing: %s" % path)
            continue
        if e.access_bits != item["access_bits"]:
            problems.append("access differs: %s is %04X, should be %04X"
                            % (path, e.access_bits, item["access_bits"]))
        if item["kind"] == "file":
            data = fs.read_file(path, parity="none")
            if sha256_of(data) != item["sha256"]:
                problems.append("content differs: %s" % path)
            if holes_of(fs, path) != item["holes"]:
                problems.append("sparse holes differ: %s" % path)
        elif item["kind"] == "contiguous-empty":
            if e.pages_in_file != item["pages"] or e.bytes_in_file != 0:
                problems.append("log file shape differs: %s (%d pages, %d bytes)"
                                % (path, e.pages_in_file, e.bytes_in_file))
        elif item["kind"] == "empty":
            if e.bytes_in_file != 0:
                problems.append("log file is not empty: %s" % path)
    return problems


def cmd_check(args):
    manifest = load_manifest()
    raw, fs = open_image(args.image, True)
    problems = compare_against_manifest(fs, manifest)
    print("pack: %s   entries checked: %d" % (os.path.basename(args.image),
                                              len(manifest["entries"])))
    if problems:
        for p in problems:
            print("  PROBLEM  " + p)
        sys.exit(1)
    print("  OK - every file matches the manifest (content, holes, access)")


# ---------------------------------------------------------------- install

def preflight(fs, manifest, args):
    """Collect the reasons the install must not go ahead. Empty list = go."""
    problems = []
    users = {}
    for u in fs.get_users():
        users[u.user_name] = u
    for needed in ("SYSTEM", "RT", "UTILITY"):
        if needed not in users:
            problems.append("the pack has no user %s" % needed)

    if manifest["option_user"] in users and not args.force:
        problems.append("the pack already has user %s (use --force to overwrite its files)"
                        % manifest["option_user"])

    # Requirement from the Operator Guide: XMSG-LIBRARY BRF under UTILITY.
    have_xmsg_library = False
    have_perform = False
    for e in fs.get_object_entries():
        if e.user_name == "UTILITY" and e.object_name.startswith("XMSG-LIBRARY") and e.type == "BRF":
            have_xmsg_library = True
        if e.user_name == "SYSTEM" and e.object_name.startswith("PERFORM-") and e.type == "PROG":
            have_perform = True
    if not have_xmsg_library:
        problems.append("no (UTILITY)XMSG-LIBRARY*:BRF - the Operator Guide requires it")

    # Space: the user's reservation, the 64-page log file, and PERFORM if it is missing.
    need = manifest["option_quota_pages"] + 64
    if not have_perform:
        need += 80
    free = fs.get_free_pages()
    if free < need:
        problems.append("not enough free pages: %d free, about %d needed" % (free, need))
    return problems, have_perform


def cmd_install(args):
    manifest = load_manifest()
    raw, fs = open_image(args.image, False)
    problems, have_perform = preflight(fs, manifest, args)
    if problems:
        for p in problems:
            print("  CANNOT INSTALL  " + p)
        sys.exit(1)

    print("pack: %s   volume %s   free pages %d"
          % (os.path.basename(args.image), fs.get_directory_name(), fs.get_free_pages()))
    if have_perform:
        print("  a PERFORM program is already in SYSTEM - the PERFORM files are NOT copied")

    # 1. The user that owns the option's files.
    existing_users = {}
    for u in fs.get_users():
        existing_users[u.user_name] = u
    if manifest["option_user"] not in existing_users:
        if not fs.add_user(manifest["option_user"], manifest["option_quota_pages"]):
            sys.exit("could not add user %s" % manifest["option_user"])
        print("  added user %s with %d pages" % (manifest["option_user"],
                                                  manifest["option_quota_pages"]))

    # 2. The files, byte for byte, with holes and access word.
    written = 0
    for item in manifest["entries"]:
        path = ndfs_path(item["user"], item["name"], item["type"])
        if item["group"] == "prerequisite" and have_perform:
            continue
        if item["kind"] == "file":
            src = os.path.join(FILES_DIR, item["user"], host_name(item["name"], item["type"]))
            with open(src, "rb") as f:
                data = f.read()
            if sha256_of(data) != item["sha256"]:
                sys.exit("%s in files/ does not match the manifest - the extract is damaged" % src)
            holes = item["holes"] if item["holes"] else None
            fs.write_file(path, data, "none", holes, item["access_bits"])
            written += 1
        elif item["kind"] == "contiguous-empty":
            if not fs.file_exists(path):
                fs.create_contiguous_file(path, item["pages"])
            fs.set_file_access(path, item["access_bits"])
            written += 1
        elif item["kind"] == "empty":
            if not fs.file_exists(path):
                fs.write_file(path, b"", "none", None, item["access_bits"])
            else:
                fs.set_file_access(path, item["access_bits"])
            written += 1
    print("  wrote %d entries" % written)

    # 3. Read everything back from the in-memory pack before touching the disk image.
    after = compare_against_manifest(fs, manifest)
    if have_perform:
        # The PERFORM files were left alone on purpose; do not report them as missing.
        kept = []
        for p in after:
            if "PERFORM" not in p:
                kept.append(p)
        after = kept
    if not fs.verify_integrity():
        after.append("the library's own integrity check failed")
    if after:
        for p in after:
            print("  PROBLEM  " + p)
        sys.exit("verification failed - the image on disk was NOT changed")
    print("  verified in memory: content, holes, access, integrity")

    if args.dry_run:
        print("  dry run - the image on disk was NOT changed")
        return

    # 4. Keep the original, then replace the image in one step.
    if not args.no_backup:
        backup = args.image + ".pre-x25"
        if os.path.exists(backup):
            sys.exit("%s already exists - move it away or use --no-backup" % backup)
        shutil.copy2(args.image, backup)
        print("  backup of the original: %s" % backup)
    tmp = args.image + ".x25tmp"
    try:
        with open(tmp, "wb") as f:
            f.write(fs.to_buffer())
        os.replace(tmp, args.image)
    except Exception:
        if os.path.exists(tmp):
            os.remove(tmp)
        raise
    print("  image written. Next: run  ndtool --fsck  on it, then follow README.md")


def main():
    ap = argparse.ArgumentParser(description="Pack and install the COSMOS X.25 Option C00")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("extract", help="read the option out of a pack that has it")
    p.add_argument("image")
    p.set_defaults(func=cmd_extract)

    p = sub.add_parser("install", help="copy the option into a pack that lacks it")
    p.add_argument("image")
    p.add_argument("--dry-run", action="store_true", help="do everything except write the image")
    p.add_argument("--no-backup", action="store_true", help="do not keep IMAGE.pre-x25")
    p.add_argument("--force", action="store_true", help="overwrite files if X25-NETWORK exists")
    p.set_defaults(func=cmd_install)

    p = sub.add_parser("check", help="compare a pack against manifest.json")
    p.add_argument("image")
    p.set_defaults(func=cmd_check)

    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Build the two 1.2 MB install floppies for the COSMOS X.25 Option C00.

The files in files/ are the master copy. Their total is 506 pages of 2 KB, which does not fit one
1.2 MB floppy (512 pages in all, and the directory takes some). So the set is two floppies:

  X25-DISK-1   the option itself: link, packet and supervisor code, the network server, the
               command, clear, diagnose and print-log programs, the load and start mode files.
  X25-DISK-2   what is only needed for testing and reading: the link and packet level test
               systems, the demo programs, the example listings, and PERFORM (a requirement
               of the option, named in the Operator's Guide section 2.2).

Each floppy is a normal NDFS volume with the same user names as on a real pack
(X25-NETWORK and SYSTEM), so a file is copied from the floppy to the pack with the same name.

Usage (from this folder; NDFS_REPO points at the norskdata-ndfs checkout):
    python make_floppies.py [OUTPUT_DIR]        default OUTPUT_DIR = media/
Needs ndtool (the NDTOOL environment variable, or ndtool on the PATH) for the empty volume.
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FILES_DIR = os.path.join(HERE, "files")

# Files that go on disk 2. Everything else in the manifest goes on disk 1.
DISK2_NAMES = {
    ("BRF", "X25-LTST-C00"), ("BRF", "X25-PTST-C00"),
    ("PROG", "X25-LTEST-C00"), ("PROG", "X25-PTEST-C00"),
    ("PROG", "X25P-DEMO-I-C00"), ("PROG", "X25P-DEMO-L-C00"),
    ("MODE", "X25TL-LOAD-C00"), ("MODE", "X25TP-LOAD-C00"), ("MODE", "X25-TST-LOAD-C00"),
}
DISK2_TYPES = {"LIST"}
DISK2_USERS = {"SYSTEM"}

# Pages left free on a floppy for the directory and the user entry (a measured margin is
# checked at build time: the build fails if a file does not fit).
FLOPPY_PAGES = 512


def load_ndfs():
    repo = os.environ.get("NDFS_REPO")
    if not repo:
        sys.exit("set NDFS_REPO to your norskdata-ndfs checkout")
    sys.path.insert(0, os.path.join(repo, "ndfs-py", "src"))
    from ndfs import NdfsFileSystem
    return NdfsFileSystem


def which_disk(item):
    if item["user"] in DISK2_USERS:
        return 2
    if item["type"] in DISK2_TYPES:
        return 2
    if (item["type"], item["name"]) in DISK2_NAMES:
        return 2
    return 1


def host_name(name, ftype):
    return "%s.%s" % (name, ftype)


def build_disk(NdfsFileSystem, ndtool, out_path, label, items):
    if os.path.exists(out_path):
        os.remove(out_path)
    subprocess.run([ndtool, "--create", "floppy12", out_path], check=True,
                   stdout=subprocess.DEVNULL)
    with open(out_path, "rb") as f:
        fs = NdfsFileSystem(f.read())
    users = {}
    for it in items:
        users.setdefault(it["user"], 0)
        users[it["user"]] += it["pages"] + 2
    # A new floppy already has user SYSTEM (500 pages reserved); only add the others.
    have = set()
    for u in fs.get_users():
        have.add(u.user_name)
    for user, pages in users.items():
        if user in have:
            continue
        if not fs.add_user(user, pages):
            sys.exit("%s: could not add user %s with %d pages" % (label, user, pages))
    for it in items:
        path = "%s/%s:%s" % (it["user"], it["name"], it["type"])
        src = os.path.join(FILES_DIR, it["user"], host_name(it["name"], it["type"]))
        with open(src, "rb") as f:
            data = f.read()
        if hashlib.sha256(data).hexdigest() != it["sha256"]:
            sys.exit("%s does not match the manifest" % src)
        holes = it["holes"] if it["holes"] else None
        fs.write_file(path, data, "none", holes, it["access_bits"])
    # Read everything back from memory and compare before the image is written.
    for it in items:
        path = "%s/%s:%s" % (it["user"], it["name"], it["type"])
        src = os.path.join(FILES_DIR, it["user"], host_name(it["name"], it["type"]))
        with open(src, "rb") as f:
            want = f.read()
        if fs.read_file(path, parity="none") != want:
            sys.exit("%s: read-back differs for %s" % (label, path))
    if not fs.verify_integrity():
        sys.exit("%s: integrity check failed" % label)
    tmp = out_path + ".tmp"
    with open(tmp, "wb") as f:
        f.write(fs.to_buffer())
    os.replace(tmp, out_path)
    print("  %s: %d files, %d pages of data, free pages %d  -> %s"
          % (label, len(items), sum(i["pages"] for i in items), fs.get_free_pages(), out_path))


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "media")
    ndtool = os.environ.get("NDTOOL") or shutil.which("ndtool")
    if not ndtool:
        sys.exit("set NDTOOL to ndtool.exe, or put ndtool on the PATH")
    NdfsFileSystem = load_ndfs()
    with open(os.path.join(HERE, "manifest.json"), "r", encoding="utf-8") as f:
        manifest = json.load(f)
    disks = {1: [], 2: []}
    for item in manifest["entries"]:
        if item["kind"] != "file":
            continue          # the two empty log files are made by the installer, not stored
        disks[which_disk(item)].append(item)
    os.makedirs(out_dir, exist_ok=True)
    for n in (1, 2):
        build_disk(NdfsFileSystem, ndtool, os.path.join(out_dir, "X25-DISK-%d.IMG" % n),
                   "X25-DISK-%d" % n, disks[n])


if __name__ == "__main__":
    main()

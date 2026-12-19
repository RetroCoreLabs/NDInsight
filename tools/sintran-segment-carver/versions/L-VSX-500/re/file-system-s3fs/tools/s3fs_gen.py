#!/usr/bin/env python3
"""Generate the S3FS routine index and per-routine .ASM files from the carved bytes.

Reads 006-S3FS.bin (big-endian, base 26000B) and the existing whole-segment disassembly
006-S3FS.asm (made by nd100-dis), splits it at every FILSYS-SYMBOLS label, resolves every
JPL / JMP (direct and one-level indirect) and writes callers / callees.
Usage: s3fs_gen.py <L07 re folder> <output folder>
"""
import os, re, sys

RE = sys.argv[1]
OUT = sys.argv[2]
SEG = os.path.join(RE, 'segments-ref', '006-S3FS')
BIN = os.path.join(RE, '..', 'segments', '006-S3FS.bin')
SYMDIR = os.path.join(RE, '..', '..', '..', '..', '..', 'SINTRAN', 'NPL-SOURCE', 'SYMBOLS', 'L07')
BASE = 0o26000
img = open(BIN, 'rb').read()
NW = len(img) // 2


def w(a):
    o = a - BASE
    if o < 0 or o >= NW:
        return None
    return (img[2 * o] << 8) | img[2 * o + 1]


# labels in the segment
labels = {}
for line in open(os.path.join(SEG, '006-S3FS.symbols.txt')):
    p = line.split()
    if len(p) >= 2:
        labels[int(p[0].rstrip('B'), 8)] = p[1].split('(')[0]
# names outside the segment (resident), from SYMBOL-1-LIST then SYMBOL-2-LIST
outside = {}
for fn in ('SYMBOL-2-LIST.SYMB.TXT', 'SYMBOL-1-LIST.SYMB.TXT'):
    for line in open(os.path.join(SYMDIR, fn), errors='replace'):
        m = re.match(r'\s*(\S+)=(\d+)\s*$', line)
        if m:
            outside.setdefault(int(m.group(2), 8), set()).add(m.group(1))

addrs = sorted(labels)
DATA_START = 0o177622  # from here on the labels are single data cells (see README)


def owner(a):
    lo, hi = 0, len(addrs) - 1
    r = None
    while lo <= hi:
        mid = (lo + hi) // 2
        if addrs[mid] <= a:
            r = addrs[mid]; lo = mid + 1
        else:
            hi = mid - 1
    return r


def name_of(t):
    if t in labels:
        return labels[t]
    if t < BASE or t > 0o177777:
        n = outside.get(t)
        return ('resident:' + '/'.join(sorted(n))) if n else 'resident:?'
    o = owner(t)
    return '%s+%o' % (labels[o], t - o) if o is not None else '?'


calls = {}   # owner -> list of (site, kind, target)
for a in range(BASE, BASE + NW):
    v = w(a)
    op = (v >> 11) << 2
    X, I, Bb = (v >> 10) & 1, (v >> 9) & 1, (v >> 8) & 1
    d = v & 0o377
    if d > 127:
        d -= 256
    if op not in (0o124, 0o134) or X or Bb:
        continue
    kind = 'JPL' if op == 0o134 else 'JMP'
    if I:
        t = w(a + d)
        if t is None:
            continue
        kind += ' I'
    else:
        t = a + d
        if kind == 'JMP':
            continue  # local branch, not a call
    o = owner(a)
    if o is None:
        continue
    calls.setdefault(o, []).append((a, kind, t))

callers = {}
for o, lst in calls.items():
    for a, k, t in lst:
        if t in labels and t != o:
            callers.setdefault(t, set()).add(labels[o])

# split the asm text
asm = open(os.path.join(SEG, '006-S3FS.asm')).read().splitlines()
chunks = {}
cur = None
for line in asm:
    m = re.match(r'>>> (\S+)\(FILSYS-SYMBOLS\)', line)
    if m:
        nm = m.group(1)
        cur = [k for k, v in labels.items() if v == nm]
        cur = cur[0] if cur else None
        chunks.setdefault(cur, [])
        continue
    if cur is not None:
        m2 = re.match(r'(\d{6})\s+(\d{6})\s+(.*)$', line)
        if m2:
            a = int(m2.group(1), 8)
            txt = line
            v = int(m2.group(2), 8)
            op = (v >> 11) << 2
            if op in (0o124, 0o134) and (v >> 9) & 1 and not (v >> 10) & 1 and not (v >> 8) & 1:
                d = v & 0o377
                d = d - 256 if d > 127 else d
                t = w(a + d)
                if t is not None:
                    txt += '   ; ptr %06o holds %06o = %s' % (a + d, t, name_of(t))
            chunks[cur].append(txt)

os.makedirs(os.path.join(OUT, 'routines'), exist_ok=True)
rows = []
for i, a in enumerate(addrs):
    nxt = addrs[i + 1] if i + 1 < len(addrs) else 0o200000
    nm = labels[a]
    kind = 'data cell' if a >= DATA_START else 'code or table'
    folder = '%06o-%s' % (a, nm)
    d = os.path.join(OUT, 'routines', folder)
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, nm + '.ASM'), 'w', newline='\n') as f:
        f.write('; %s at %06oB, %d words (to the next FILSYS label %06oB)\n' % (nm, a, nxt - a, nxt))
        f.write('; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).\n')
        f.write('; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.\n')
        f.write('; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.\n\n')
        for l in chunks.get(a, []):
            f.write(l + '\n')
    ces = []
    for s, k, t in calls.get(a, []):
        ces.append('%s %s' % (k, name_of(t)))
    seen = []
    for c in ces:
        if c not in seen:
            seen.append(c)
    rows.append((a, nm, nxt - a, kind, seen, sorted(callers.get(a, []))))

with open(os.path.join(OUT, 'ROUTINE-INDEX.md'), 'w', newline='\n') as f:
    f.write('# S3FS (segment 006, L07) - index of every label\n\n')
    f.write('Made by `tools/s3fs_gen.py` from `segments/006-S3FS.bin` and `segments-ref/006-S3FS/006-S3FS.asm`.\n')
    f.write('Do not edit by hand: run the tool again.\n\n')
    f.write('- Addresses are octal, read from FILSYS-SYMBOLS and checked to lie in the carved image (base 26000B, 54272 words).\n')
    f.write('- "Words" = distance to the next label. That is NOT proven to be the routine length.\n')
    f.write('- Callees: every `JPL` (direct or `I`) and every `JMP I` in the span, the pointer resolved one level from the bytes.\n')
    f.write('  `NAME+n` = the target is not on a label. `resident:NAME` = outside the segment, named from SYMBOL-2/1-LIST.\n')
    f.write('  Local `JMP` (no `I`) is a branch and is not listed. Calls through X or B (`JPL ,X` / `JPL I ,B`) are not resolved.\n')
    f.write('- Callers: labels whose span holds a resolved call or `JMP I` to this exact address.\n')
    f.write('- Status: "asm only" = cut, not yet read. A routine that has been read has a README.md and a .pseudo.c in its folder.\n\n')
    f.write('| Address | Label | Words | Kind | Status | Callees | Callers |\n|---|---|---|---|---|---|---|\n')
    for a, nm, n, kind, ces, crs in rows:
        folder = '%06o-%s' % (a, nm)
        st = 'read' if os.path.exists(os.path.join(OUT, 'routines', folder, 'README.md')) else 'asm only'
        f.write('| %06o | [%s](routines/%s/) | %d | %s | %s | %s | %s |\n' % (
            a, nm, folder, n, kind, st, ', '.join(ces) or '-', ', '.join(crs) or '-'))
print(len(rows), 'labels written')

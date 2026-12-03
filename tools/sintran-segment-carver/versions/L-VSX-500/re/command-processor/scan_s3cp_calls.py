#!/usr/bin/env python3
# For every 3COMT command: the MON numbers and the out-of-segment calls its routine makes.
# Method (crude, stated so nobody over-trusts it): from the routine address, scan words in
# order until an EXIT (146142) or the NPL return "JMP I ,B -36" (125742), at most 300 words.
# Collect MON n (153000+n), JPL direct (134000+disp, target P+disp) and JPL I (135000+disp,
# target = contents of P+disp). Follow S3CP targets the same way, depth 3.
# Bytes are read from the carve; the scan boundary and pool/code split are NOT proven.
# usage: scan_s3cp_calls.py <003-S3CP.bin> <003-S3CP.ghidra-symbols.txt> [SYMBOL-1-LIST ...] > out.md
import sys, struct, re

seg = open(sys.argv[1], 'rb').read()
B = 0o30000
w = lambda a: struct.unpack('>H', seg[(a - B) * 2:(a - B) * 2 + 2])[0] if B <= a <= 0o177777 else None
lab = {}
for l in open(sys.argv[2]):
    p = l.split()
    if len(p) == 2:
        lab.setdefault(int(p[1], 16), p[0])
# Extra symbol files "NAME=octal" (SYMBOL-1-LIST, SYMBOL-2-LIST, FILSYS-SYMBOLS) for the
# addresses below 030000B. Several names can share one value; all are kept. Labels only.
low = {}
for f in sys.argv[3:]:
    for l in open(f, errors='replace'):
        m = re.match(r'\s*(\S+)=([0-7]+)\s*$', l)
        if m:
            low.setdefault(int(m.group(2), 8), []).append(m.group(1))
def sx(d):
    return d - 256 if d & 0o200 else d

def scan(a):
    mons, calls = set(), set()
    for k in range(300):
        p = a + k
        v = w(p)
        if v is None or v in (0o146142, 0o125742):
            break
        if v & 0o177400 == 0o153000:
            mons.add(v & 0o377)
        elif v & 0o177400 == 0o134000:
            calls.add((p + sx(v & 0o377)) & 0o177777)
        elif v & 0o177400 == 0o135000:
            t = w((p + sx(v & 0o377)) & 0o177777)
            if t is not None:
                calls.add(t)
    return mons, calls

def walk(a, depth, seen, mons, outs, open_):
    if a in seen:
        return
    seen.add(a)
    m, c = scan(a)
    mons |= m
    for t in c:
        if t < B:
            outs.add(t)
        elif depth:
            walk(t, depth - 1, seen, mons, outs, open_)
        else:
            open_.add(t)

def nm(p):
    o = (p - B) * 2
    b = seg[o:o + 80]
    return b[:b.index(b"'")].decode() if b"'" in b else '?'

print('| record | command | routine | MON numbers seen (octal) | calls below 030000B (resident / S3IMED) | S3CP calls not followed |')
print('|---|---|---|---|---|---|')
a = 0o52077
while w(a) != 0o177777:
    p, f, r, c = (w(a + i) for i in range(4))
    if f not in (0, 0o177777):
        print('| `%06o` | `%s` | MON %oB | (the command IS MON %oB, built as MON 0+n and run by EXR) | - | - |' % (a, nm(p), r, r))
    elif f == 0o177777:
        print('| `%06o` | `%s` | `%06o` in 006-S3FS | not scanned (S3FS) | FILSYS 016561B | all |' % (a, nm(p), r))
    else:
        mons, outs, op = set(), set(), set()
        walk(r, 3, set(), mons, outs, op)
        print('| `%06o` | `%s` | `%06o` %s | %s | %s | %d |' % (a, nm(p), r, lab.get(r, ''),
              ' '.join('%o' % x for x in sorted(mons)) or '-',
              ' '.join('%06o %s' % (x, '/'.join(low.get(x, ['?'])[:3])) for x in sorted(outs)) or '-', len(op)))
    a += 4

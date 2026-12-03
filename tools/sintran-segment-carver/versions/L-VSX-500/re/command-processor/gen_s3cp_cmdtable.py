#!/usr/bin/env python3
# Dump the SINTRAN III L07 command table 3COMT (segment 003-S3CP, base 030000B).
# Every column except "label" is read from the carved bytes. Labels come from the
# ghidra-symbol files (SYMBOL-1-LIST / FILSYS) and are only names, not proof.
# usage: gen_s3cp_cmdtable.py <003-S3CP.bin> <003-S3CP.ghidra-symbols.txt> <006-S3FS.ghidra-symbols.txt>
import sys, struct

seg = open(sys.argv[1], 'rb').read()
BASE = 0o30000


def w(a):
    o = (a - BASE) * 2
    return struct.unpack('>H', seg[o:o + 2])[0]


def syms(path):
    m = {}
    for line in open(path):
        p = line.split()
        if len(p) == 2:
            m.setdefault(int(p[1], 16), []).append(p[0])
    return m


cp = syms(sys.argv[2])
fs = syms(sys.argv[3])


def name(p):
    # Names are word-addressed, packed two bytes per word, ended by an apostrophe.
    if p == 0o177777:
        return '(177777: end-of-table marker)'
    o = (p - BASE) * 2
    b = seg[o:o + 80]
    return b[:b.index(b"'")].decode('ascii', 'replace') if b"'" in b else '?'


T0, T1 = 0o52077, 0o54130   # 3COMT start; first name word (table ends where names start)
print('| # | record | name | word1 | word2 (routine / MON no.) | class | label |')
print('|---|---|---|---|---|---|---|')
a, i = T0, 0
while w(a) != 0o177777:
    p, f, r, c = (w(a + k) for k in range(4))
    if f == 0:
        lab = ','.join(cp.get(r, []))
        kind = 'S3CP routine'
    elif f == 0o177777:
        lab = 'S3FS (via FILSYS 016561B / CMMON 046135B)'
        kind = 'S3FS routine'
    else:
        lab = 'MON %oB, params at %06o' % (r, f)
        kind = 'MON'
    print('| %d | `%06o` | `%s` | `%06o` | `%06o` | %d | %s |' % (i, a, name(p), f, r, c, lab))
    a += 4
    i += 1
print()
print('records: %d, table %06o..%06o, word after: %06o' % (i, T0, a - 1, w(a)))

# Installing FORTRAN-100 (ANSI 77) A from floppy

> Status: COMPLETE on sintranx m21 for the compiler and the 32-bit one-bank library (copied from the floppies, a small
> program compiled, linked and run). Real SINTRAN: not run yet.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `ND-10191A-PART1` | `nd-10191-a-d1-ddbe57cf` | `ddbe57cf408b3a1dd8a5fbdebd6394fc` | 1 of 3 |
| `ND-10191A-PART3` | `nd-10191-a-d3-372b44af` | `372b44af118bd032ca7b7aae4723ce50` | 3 of 3 |

Source: norskdata-software-archive `catalog/floppies.json`; each image's md5 was checked against it after unpacking.
Installer program on the floppy: none. The files are copied by hand. PART2 (the 48-bit libraries) was not used.

Files on the two floppies used (user FLOPPY-USER, read with `ndtool -t`; md5 of each file after `ndtool -x`):

| Floppy | File | Bytes | md5 |
|---|---|---|---|
| PART1 | FORTRAN-100-A:PROG | 151552 | `6e8e8635546d16f7d6ecbb4ecad6dd88` |
| PART1 | FORTRAN-100-A:BPUN | 131139 | `a3054b15d60e390c639ef04a776a2e59` |
| PART3 | F32FORT-1BANK-A:BRF | 90278 | `732521af3201da9349a8361503385c54` |
| PART3 | F32FORT-2BANK-A:BRF | 92597 | `6ff5a74cafe1af1010b90011e722e397` |

## 2. Before you start

- **Pack / root used:** a private copy of the sintranx test root.
- **Products that must be installed first:** BRF-LINKER-C01 (already in the test root).
- **Users and space:** none beyond SYSTEM.
- **Logged in as / terminal type:** SYSTEM, type 93.

## 3. What was typed, and every question with its answer

No questions are asked. Each file is made first and then copied, and each floppy is released before it is taken out:

```
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0                    (PART1 in unit 0)
@CREATE-FILE (SYSTEM)FORTRAN-100-A:PROG,0
@COPY-FILE (SYSTEM)FORTRAN-100-A:PROG,(ND-10191A-PART1:FLOPPY-USER)FORTRAN-100-A:PROG
@RELEASE-DIRECTORY ND-10191A-PART1
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0                    (PART3 in unit 0)
@CREATE-FILE (SYSTEM)F32FORT-1BANK-A:BRF,0
@COPY-FILE (SYSTEM)F32FORT-1BANK-A:BRF,(ND-10191A-PART3:FLOPPY-USER)F32FORT-1BANK-A:BRF
@RELEASE-DIRECTORY ND-10191A-PART3
```

Every line answered with @ alone. Floppy changes: between the two RELEASE-DIRECTORY and ENTER-DIRECTORY lines.
The order of COPY-FILE is destination first, then source.

## 4. Files the install made

| User | File (name:type) | Bytes | md5 |
|---|---|---|---|
| SYSTEM | FORTRAN-100-A:PROG | 151552 | `6e8e8635546d16f7d6ecbb4ecad6dd88` (the same as on the floppy) |
| SYSTEM | F32FORT-1BANK-A:BRF | 90278 | `732521af3201da9349a8361503385c54` (the same as on the floppy) |

Files changed (not new): none other than the files of the check in section 5.
How the list was made: the root's file list (md5, size, path of every file) before and after, diffed.

## 5. How to check it worked

The source APPF2:SYMB (26 lines of FORTRAN that asks for a name) was put in SYSTEM first. Then:

```
@FORTRAN-100-A
ND-100 ANSI 77 FORTRAN COMPILER - 203053A
FTN: COMPILE APPF2:SYMB,0,"APPF2A:BRF"
- CPU TIME USED: 2.4 SECONDS.  26 LINES COMPILED.
- NO MESSAGES
- PROGRAM SIZE=301 COMMON SIZE=0
FTN: EXIT
@BRF-LINKER-C01
- BRF Linker -  210721C01
Brl: PROGRAM-FILE "PAPPF2A"
Brl: LOAD APPF2A
FREE: P 000455-177777
Brl: LOAD F32FORT-1BANK-A
FREE: P 033242-177777
Brl: EXIT
@PAPPF2A
NAME?
RONNY HELLO
I=  12 J=  34 S=   46 K=   415 X=     .5667
L=[RONNY HELLO         ]
STOP 0
@
```

The program also made SYSTEM/APPF2D:DATA (seen in the file list after the run).

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx | Same? |
|---|---|---|---|
| Copy from the floppies | not run yet | m21: as in section 3 | - |
| Compile, link and run APPF2 with F32FORT-1BANK-A | not run yet | m21: section 5 | - |
| The same program linked with F32FORT-2BANK-A | not run yet | m8 (an older build, 2026-12-25): `Brl message: Mixed one/two bank routines`, then the program stopped at MON 65B "for error number 135333B: not measured on SINTRAN III" | - |

**The sintranx m21 run:** sintranx a5404df, Release build md5 `c12c35de8d86ffdbbf2c9080eaa2041a`, 2026-12-26, a
private copy of the test root, SYSTEM.

## 7. Known problems

- The two-bank link of APPF2 (section 6, m8) was not tried again on m21. NOT VALIDATED whether it still stops; the
  linker's "Mixed one/two bank routines" message says the object was compiled for one bank, so that link may be
  wrong on real SINTRAN too (not measured).

## 8. Not measured yet

- Everything on real SINTRAN for these steps.
- FORTRAN-100-A:BPUN, the 48-bit libraries on PART2, and F32FORT-2BANK-A with a program compiled for two banks.

## 9. Sources

- WSL `~/app-keep/sys-old21-m21` (the m21 run: n.txt, before.txt, after.txt, MON logs).
- WSL `~/app-keep/l2cg-in` (the APPF2:SYMB source used).
- WSL `~/app-keep/oldl-m8` (the m8 run with the two-bank library: l.txt and MON logs).
- norskdata-software-archive `catalog/floppies.json` (the floppy records).

# Installing COBOL (ND-100) A from floppy

> Status: COMPLETE on sintranx (copied from the floppies, a small program compiled, linked and run). Real SINTRAN: not run yet.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `ND-10176A-PART1` | `nd-10176-a-d1-cb6fe13a` | `cb6fe13a4ffbebfb92780bc93abff5ff` | 1 of 3 |
| `ND-10176A-PART3` | `nd-10176-a-d3-ccf869f5` | `ccf869f53796b1a2ce06e4b5e9653202` | 3 of 3 |

Source: norskdata-software-archive `catalog/floppies.json`; each image's md5 was checked against it after unpacking.
Installer program on the floppy: none. The files are copied by hand. PART2 (`LIST-COBOL-FILE:BPUN`) was not used.

Files on the two floppies used (user FLOPPY-USER, read with `ndtool -t`; md5 of each file after `ndtool -x`):

| Floppy | File | Bytes | md5 |
|---|---|---|---|
| PART1 | COBOL:PROG | 172032 | `9648f9d43fc046957bc06255d2c41c0a` |
| PART1 | COBOL:BPUN | 123519 | `946c610ceb7e3aec5a2fc10010200281` |
| PART3 | COBLIB:BRF | 166984 | `0d40b263172afab386126e6df6b35206` |
| PART3 | SEPARATE-COBLIB:BRF | 127395 | `8750e710df40e96460c4abbd96a1da72` |

## 2. Before you start

- **Used here:** sintranx, a program that runs SINTRAN programs on a PC.
- **Products that must be installed first:** BRF-LINKER-C01.
- **Users and space:** none beyond SYSTEM.
- **Logged in as / terminal type:** SYSTEM, type 93.

## 3. What was typed, and every question with its answer

No questions are asked. Each file is made first and then copied, and each floppy is released before it is taken out:

```
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0                    (PART1 in unit 0)
@CREATE-FILE (SYSTEM)COBOL:PROG,0
@COPY-FILE (SYSTEM)COBOL:PROG,(ND-10176A-PART1:FLOPPY-USER)COBOL:PROG
@RELEASE-DIRECTORY ND-10176A-PART1
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0                    (PART3 in unit 0)
@CREATE-FILE (SYSTEM)COBLIB:BRF,0
@COPY-FILE (SYSTEM)COBLIB:BRF,(ND-10176A-PART3:FLOPPY-USER)COBLIB:BRF
@RELEASE-DIRECTORY ND-10176A-PART3
```

Every line answered with @ alone. Floppy changes: between the two RELEASE-DIRECTORY and ENTER-DIRECTORY lines.
The order of COPY-FILE is destination first, then source. Copying without CREATE-FILE
first was not tried here.

## 4. Files the install made

| User | File (name:type) | Bytes | md5 |
|---|---|---|---|
| SYSTEM | COBOL:PROG | 172032 | `9648f9d43fc046957bc06255d2c41c0a` (the same as on the floppy) |
| SYSTEM | COBLIB:BRF | 166984 | `0d40b263172afab386126e6df6b35206` (the same as on the floppy) |

Files changed (not new): none other than the files of the check in section 5.
How the list was made: the list of all files before and after (path, size, md5), compared.

## 5. How to check it worked

The source HELLOCB:SYMB (a small COBOL program) was put in SYSTEM first. Then:

```
@COBOL
NORD-10/100 COBOL COMPILER - 203075A
*COMPILE HELLOCB:SYMB,0,"HELLOCB:BRF"
*** NO ERROR MESSAGES ***
*EXIT
@BRF-LINKER-C01
- BRF Linker -  210721C01
Brl: PROGRAM-FILE "PHELLOCB"
Brl: LOAD HELLOCB
FREE: P 000540-177777
Brl: LOAD COBLIB
FREE: P 006001-177777
Brl: EXIT
@PHELLOCB
HELLO FROM COBOL C=0046
@
```

If another COBOL is on the machine (COBOL-100-H00 was, here), type the name exactly: `@COBOL` is COBOL:PROG.

## 6. Real SINTRAN and sintranx

"Real SINTRAN" is SINTRAN III VSX/500 L running on the nd100x emulator.

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Copy from the floppies | not run yet | as in section 3 | - |
| Compile, link and run HELLOCB | not run yet | `HELLO FROM COBOL C=0046` | - |
| A program that writes a file that is not there | `COBOL RUN ERROR IN LINE 21: I/O-ERR`, `FILE-NAME : APPKO:SYMB`, `NO SUCH FILE NAME` | the same three lines | SAME |
| The same program with the file made first (`CREATE-FILE APPKO:SYMB,0`) | reads block 0 of the empty file (monitor call 144B) and gets the page | stops at 144B function 0, "past the end of the file" | DIFFERS |

## 7. Known problems

- On sintranx, monitor call 144B function 0 past the end of a file stops the program (last row above).

## 8. Not measured yet

- Everything on real SINTRAN for these steps.
- COBOL:BPUN, SEPARATE-COBLIB:BRF (the two-bank library) and PART2's LIST-COBOL-FILE:BPUN were not used.

## 9. Sources

- norskdata-software-archive `catalog/floppies.json` (the floppy records).

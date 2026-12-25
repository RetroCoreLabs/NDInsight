# 235B ScratchOpen from an ND-100 program: registers, answer, errors (L07)

Carve 2026-12-25 in `../../006-S3FS.dis`. [V] read in the bytes, [I] inferred, [OPEN] not read.
Why: OEB-BCKUP-A00 stops at MON 235B at P=157502 under sintranx. In: A=104620B, D=000005B, T=000002B, X=104556B
(log #72, WSL `/home/ronny/doc-keep/OEB-BCKUP-A00-20261225-085106-T37-1.LOG`).

## Path [V]

SCROP 103031 (SSM = 1, SSK = 0) -> the open body shared with 50B, 220B and the old open (103041) -> at 103267-103310:
- kind (,B 147) = 2 for SCROP (103050-103054);
- the name is split as for 50B (CLPAR / FLPAR, with REMCH for a remote name);
- kind 2 goes to **OPSCR 072163** (103305, link 103340); the other kinds call FOPEN directly (103310).

## Registers in [V for the frame; meaning I from the 50B and 220B use of the same body]

| Register | Meaning |
|---|---|
| X | address of the file name, ended by `'`; X = 0 makes it ask for the name at the terminal (103072-103073 -> 103143) |
| A | address of the default file type |
| T | the access code (,B 1); passed on to FOPEN |
| D | not used as input by the parts read here |

In OEB's call, X=104556B (the name) and A=104620B (the type) are addresses, and T=2 is the access code, which fits
this layout [I].

## What OPSCR does [V]

1. It keeps the caller's CUSER, USDI and USNO (072177-072204) and puts them back at the end (072310-072315).
2. It calls **FOPEN** with the caller's A, X and T, **with bit 14 of T set** (072216-072222). In FCON, T bit 14
   means kind 1, kept in ,B 16 (FCON README). So the file is found and given a number exactly as for 50B: the lowest
   free number from 100B (see `../50B-OpenFile/FILE-NUMBER.md`).
3. If the number is not 0: LOGPH (072226), then **open-file block word 7 bits 15 and 10 are set** (072237-072242).
   [I] Those bits mark it as a scratch file.
4. 072243-072300: when three words reached through pointers (072343-072345 [OPEN]) allow it, the file is closed
   (FCLOS) and opened again the same way, and the bits are set again. Under which condition this happens is [OPEN].
5. Success (072301-072307): **A := the file number, skip return**.

## Errors [V for the paths; the codes come from the workers they call]

- Any error from FOPEN (072223, 072262) or FCLOS (072254) goes to 072324: **A := the error code, return to P+1**.
- The codes are FOPEN/FCON/FFILE's, the same as for 50B: 122B (no free number), 127B, 130B, 104B (access code too
  big), and the name errors from GFILI (56B, 57B and others).
- The shared body's own errors (name parse, REMCH) also leave with A = the code, P+1 (103313).

## What a scratch file means here [OPEN]

The manual's "at most 64 pages kept on close" (README of this folder) is not in OPSCR. It is presumably in the
close path, keyed on word 7 bit 15 or bit 10, but that was not read.

## Lane-2 row to confirm (probe sketch, ND-100 MAC, as SYSTEM)

1. Make a file `ZQSCR:DATA`, then `MON 235B` with X = the address of "ZQSCR'", A = the address of "DATA'", T = 2:
   expect a skip and A = the lowest free number (100B if nothing else is open). Print A, D, T and X.
2. Write a few bytes to it (MON 120B), close it (MON 43B), then FILE-STATISTICS: see what is kept.
3. `MON 235B` on a name that does not exist: expect P+1 and A = 56B (or the 50B answer for that case).
4. `MON 235B` with T = 2 again while the first is open: expect the next number (101B).
5. Compare with OEB-BCKUP-A00's own call: X=104556B, A=104620B, T=2.

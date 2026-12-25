# 222B GetAddressArea (GBSIZ): worker GBGSZ

Why: SIMULA, the last compiler that does not run under sintranx, stops at its second MON call,
222B, from P=073324B with every register 0 (sintranx log SIMULA-20261225-025717-T36-1.LOG, m8).
ndmonlib's handler is a stub that stops (mon_222B_GetAddressArea.c, "AUTO-GENERATED STUB").
Nothing about 222B was carved before this page.

[V] = read in the bytes or the source. [I] = read from the code, not measured. [OPEN] = not known.

## Where the worker is

- MON table entry 222 -> 051453B, level 1, background only; an RT program gets ILMER (illegal)
  [V] (SINTRAN/OS/35-MON-CALL-LEVEL-AND-PAGE-TABLE.md row 222).
- SYMBOL-1-LIST: `GBGSZ=051453`. (FILSYS-SYMBOLS has RINDX at the same number; that is the file
  system segment, a different overlay.)
- The clean entry is in 003-S3CP (load address 030000B): 051451B is an EXIT, 051452B a constant,
  and 051453B starts the routine [V bytes]. The same words are in 013-S3SCP.
- The K05 NPL source of GBGSZ (kernel-browser/npl/K05/003-S3COM.json) matches the L07 bytes word
  for word; only the work-area constant differs (K05 130200B, L07 144200B) [V].

## The code (003-S3CP 051453B-051471B, L07)

```
051453 146131  D:=B                      save the caller's B
051454 044016  A:=L1 (051472 = 144200)   BFIEL, the work area
051455 146153  B:=A
051456 044661  A:=,B -117 = 144061       BC1SE
051457 120014  A:=A*L2 (051473 = 10B)    8 words a segment-table entry
051460 061014  A:=A+(SEGST 004321)
051461 144075  A:=:X
051462 051013  T:=(SEGTB 004320)
051463 143331  LDXTX 3                   X := physical word (T<<16)+X+3
051464 146113  B:=D                      the caller's B back
051465 144057  X:=:A                     A := that word
051466 050413  T:=,B 13
051467 146161  D:=T
051470 050411  T:=,B 11
051471 146142  EXIT
```

So A = word 3 of the segment-table entry of the segment whose number is in BC1SE [V]. In the
segment table (8 words an entry, at (SEGTB<<16)+SEGST) word 3 is SEGLE, the segment length: its
low 10 bits are the number of pages (SINTRAN/OS/22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md,
SINTRAN/OS/11-RT-SEGMENTS-AND-SEGFIL.md). The whole word is returned, not masked [V].

- 100B pages of 2 Kbyte (1 Kword) are 128 Kbyte. That matches the manual's 100B for one 128 Kbyte
  area and 200B for two [I].
- What BC1SE holds for the caller: the name says the background program's first segment; that
  it is the calling terminal's own segment is [I].
- Whether SEGLE has bits above the low 10 for a background segment is [OPEN]. If it has, A has
  them too.
- D and T come from ,B 13 and ,B 11 of the caller's B. What those words are on entry from a
  background MON call is [OPEN].
- The way back from EXIT (P+1 or a skip) is not read here [OPEN]; the manual's MAC example has
  no error branch (`MON 222` then `STA SIZE`).

## Prediction for MON lane low's probe M222A (lane 2, boot 8a)

All [I]:
- A = the SEGLE word of the probe's background segment: 100B if the terminal's background
  segment is one 128 Kbyte area, 200B if it is two (one for instructions, one for data), plus
  any high flag bits of SEGLE [OPEN].
- The same A for every call, and the same for SIMULA on the same terminal.
- D and T changed (from the words at ,B 13 and ,B 11); X changed (it held the segment-table
  address on the way, then swapped with A: X ends with the value A had before, the segment-table
  address +3 is lost) [V for X's last value: X := old A at 051465].
  - X: A had BC1SE*8+SEGST before the swap at 051461; after LDXTX and the second swap X holds
    the address word that LDXTX loaded over: so X = the loaded word's former X, i.e. the
    segment-table word address (BC1SE*8+SEGST) is NOT what ends in X. X ends equal to A's value
    just before 051465, which is the work-area constant 144200B? No: see the note below.

Note on X, worked through: at 051461 A and X swap (X = table address, A = caller's X). LDXTX
loads X with SEGLE. At 051465 X and A swap again: A = SEGLE, X = the caller's X. So X comes back
as it was loaded [V]. The prediction is: X unchanged, A = SEGLE, D = ,B 13, T = ,B 11.

## For ndmonlib (not changed here)

The handler would read the SEGLE word of the program's background segment from the segment
model and return it whole in A. ndmonlib has no segment table, so where that number comes from is
a question for the core lane; the M222A answer gives the value lane 2 has.

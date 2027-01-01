# MON 413B (octal) - FileNotAsSegment (FSCDNT)

Disconnects a file that was connected as a segment by `FileAsSegment` (MON 412B).
The file is **not closed** (a file is also disconnected automatically by
`CloseFile`). This is an **ND-500 monitor call** (octal >= 0400), not an ND-100
native call. This page shows where the worker is and how it takes its two parameters.

READ = read in the bytes; INFERRED = a reading, not proven. Addresses are octal word addresses.

## Where the worker is (READ)

- The worker is `MO413` = `133020B` in `030-S3SM5.bin`. That segment is ND-100 code, word-addressed, base `040000B`.
  Byte-swap it and disassemble with `nd100-dis -a -o -b 040000`.
- The table of ND-500 monitor calls is indexed `040041B + MON number`. N500-SYMBOLS (L07) has the labels `MO400`..`MO440`, and each
  sits in the word `040041B + N`:
  `MO400 131327` in `040441B`, `MO427 135341` in `040470B`, `MO432 135563` in `040473B`, `MO440 137717` in `040501B`.
- Word `040454B` (= `040041B + 413B`, file byte 600) holds `b6 10` = `133020B` = `MO413`
  (`dd if=030-S3SM5.bin bs=1 skip=600 count=2 | od -An -tx1`). Its first words, file byte 60448:
  `49 cf b2 03 48 40 aa 40` = `044717 131003 044100 125100`.

**The files `413B-FileNotAsSegment.ASM`, `.bin` and `.pseudo.c` in this folder are of the wrong place.** They were made with a table
start of byte `0x60`, which gives slot `0x0276` with the value `0xbb73` = `135563B`. That is `MO432`, the worker of 432B, and the
files also take it as a byte offset and as ND-500 code. They say nothing about 413B.

## How the call gets there

The ND-500 process makes MON 413B. `MCHANDEL` reads the number (not 347B and not 500B-523B), so `NORMMC` passes it on to the
system monitor in S3SM5, which looks it up in the table above.

## How the two parameters are taken (READ, the register roles INFERRED)

| Parameter | Meaning (manual ND-860228.2 EN p.195) |
|---|---|
| FileNumber | the file number (see OpenFile) |
| LogSegmentNumber | the segment number, optional |

```
133024  LDX ,B -67        X := the argument area                      (INFERRED: as in MO432 and MO412)
133025  LDD ,X 100        A,D := parameter 1, 32 bits (file number)
133026  SKP IF DA EQL 0 / JMP I 75 -> error   the high half must be 0
133030  COPY SD DA ; STA ,B -176               B-176 := file number
133032  LDA ,B -35 ; SAT 1 ; SKP IF DA EQL ST  one parameter given?  (B-35 = parameter count: INFERRED)
133036    yes: A := 0 -> 133074                 no segment named: "whichever segment"
133040  SAT 2 ; SKP IF DA EQL ST / JMP I 33     other than 1 or 2 parameters -> error
133043  LDD ,X 102        A,D := parameter 2, 32 bits (segment)
133045  A = 177777 and D = 177777 (-1)  -> A := 0 -> 133074   -1: "whichever segment"
133054  A = 0 and D <= 37B              -> A := D -> 133074   segment 0..37B: that segment
133062  A = 0 and D = B-176 (the file number) -> A := 0 -> 133074   THE FILE NUMBER AGAIN: "whichever segment"
133070  otherwise: A := 2 ; JMP I 34 -> error exit             (what the error code becomes: INFERRED)
133074  STA ,B -200       B-200 := the segment (0 = whichever), then the file-number range check at 133075 on
```

What this means for a caller [INFERRED from the branches, not measured]:

| Second parameter | Result |
|---|---|
| left out, or -1 | the file is disconnected from whatever segment it is on |
| 0..37B | that segment |
| the file number again | the same as left out. The ND-500 LINKAGE-LOADER H.02 makes this call, `413B (105B, 105B)`, and it is legal |
| anything else | an error |

Not read: what follows `133074` (the file range check against constants at `133076`, the walk at `133103`), and the answer the caller gets.

See also: [MON-CALL-INDEX.md](../../MON-CALL-INDEX.md), [TASK-05-mismatches.md](../../TASK-05-mismatches.md).

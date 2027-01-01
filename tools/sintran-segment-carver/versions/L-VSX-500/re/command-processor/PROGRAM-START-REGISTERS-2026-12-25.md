# The program start code STUSE and MSTUS, word by word (SINTRAN L07)

The last steps before a program runs: `STUSE` (014121) in the resident code and `MSTUS` (032640) in the PIT image. Neither sets
start values for A, D, T, X, L or B. The program gets what the block `ESCBL` holds; where those values come from is in
`ESCBL-WRITERS-2026-12-25.md`.

Read in `resident/SINTRAN-DATA_commoncode.dis` (STUSE and the two routines it calls) and in
`../segments-ref/026-S3IMPIT/026-S3IMPIT.asm` (MSTUS). Symbols from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`.
All numbers octal.

## Names

| Address | Symbol | Note |
|---|---|---|
| 014121 | STUSE | the code the start path jumps to |
| 032640 | MSTUS | address STUSE hands to level 2 |
| 010000 | NUPIA / RESES / LV12 | called from STUSE |
| 001135 | XBMRE | called from STUSE |
| 144032 | TTIFI | S3CP frame cell B-146 |
| 144061 | BC1SE | S3CP frame cell B-117 |

## STUSE, read instruction by instruction

The disassembler shows the pool words after 014143 as instructions; they are data (pointers).

| Address | Code | What it does |
|---|---|---|
| 014121 | SAA 0; MON 4; MON 3 | break and echo strategy set to 0 |
| 014124 | LDX I 20 | X := (4007) (pool 014144 = 004007) |
| 014125 | LDA ,X 14 | A := word 14 of that record |
| 014126 | LDT I -6 | T := (144061), frame cell B-117 (pool 014120 = 144061) |
| 014127 | SKP IF DA UEQ ST; JMP 2; JPL I 14 | if A is not T, call 004735 (pool 014145) |
| 014132 | SAA 2; LDX I -14; STA ,X 22 | word 22 of the datafield in TTIFI (B-146) := 2 |
| 014135 | JPL I 11 | call 010000 (pool 014146) |
| 014136 | JPL I 11 | call 001135 XBMRE (pool 014147) |
| 014137 | LDA 11 | A := 032640 (MSTUS, pool 014150) |
| 014140 | IRW 20 DP | write A into the P register of level 2 |
| 014141 | SAA 4; MST PID | ask for level 2 (bit 2 of PID) |
| 014143 | ION | interrupts on; level 2 now runs |

The word after 014143 is a pool word, so level 1 does not go on in a straight line here.
The only register STUSE writes into another level is level 2's P, set to MSTUS. Word 14 of the record at (4007), the current RT
description, is ACT1S, its first active segment; 004735 swaps it with T (`REENTRANT-START/README.md` section 3).

## MSTUS 032640: what level 2 runs first

MSTUS is in the PIT image (`017-S3SMPIT` / `026-S3IMPIT`), not in the resident image, where other code stands at the same address.

| Address | Code | What it does |
|---|---|---|
| 032640 | JPL I 4 | call XSETU 013571 (pool 032644): PCR := BACTP |
| 032641 | LDX 4 | X := 144330, ESCBL (pool 032645) |
| 032642 | LRB 1 | load all eight registers of level 1 from ESCBL |
| 032643 | JMP I 3 | go to PITEX 032000 (pool 032646) |

## 010000 (RESES), called from STUSE 014135

| Address | Code | What it does |
|---|---|---|
| 010000 | LDX I -2 | X := (TTIFI 144032), the own terminal datafield (pool 007776 = 144032) |
| 010001-010005 | LDA ,X 3; BSKP ZRO 50; BSKP ONE 40; JMP 22 | if word 3 has field 40 set and field 50 clear, go to 010027 (EXIT) |
| 010006 | LDX ,X 0 | X := word 0 of the datafield |
| 010007-010011 | IOF; COPY SL DA; STA -12 | L saved in 007777 |
| 010012-010016 | LDT 16 (42B); call XGTDF; AND 170076B; LDT 13 (42B); call XSTDF | datafield word 42B: bits 0, 6-11 cleared (mask 170076B kept) |
| 010017-010023 | LDT 15 (-45B); call XGTDF; BSET ZRO 60 DA; call XSTDF | datafield word -45B: bit 6 cleared |
| 010024-010027 | LDA -25; COPY SA DL; ION; EXIT | L restored from 007777, return |

It changes two datafield words and leaves A, T, X as whatever XGTDF/XSTDF left. The bits have no known names.

## 001135 (XBMRE), called from STUSE 014136

| Address | Code | What it does |
|---|---|---|
| 001135 | COPY SX DD | D := X (X saved in D) |
| 001136-001137 | LDX I 20; LDT ,X 17 | X := RTREF (004007); T := RT description word 17 |
| 001140-001144 | IOF; LDA 16; STA ,X 17; TRR PCR; ION | word 17 and PCR := 035616B (pool 001157) |
| 001145-001146 | COPY SL DX; JPL I 12 | X := L; call the address in pool 001160 = 144163B |
| 001147-001151 | COPY SX DL; COPY ST DA; TRR PCR | L back from X; PCR := the old word 17 |
| 001152-001155 | LDX I 4; STA ,X 17; COPY SD DX; EXIT | word 17 restored; X restored from D |

So 001135 runs the code at 144163B under page table setting 035616B and then puts the old setting back.
It leaves A = T = the old word 17, X and L as on entry, D = X. What runs at 144163B was not read
(144163B is in the S3CP frame page).

## Start registers seen on a running system

SINTRAN III L on the nd100x emulator, in the order X T A D L B:

| When | Registers |
|---|---|
| first program after a user logged in | 000042 000001 000000 026125 027034 144200 (144200 is the S3CP frame base) |
| after DUMP-PROGRAM-REENTRANT | 001130 000001 000001 000000 001133 000560 |
| after BRF-LINKER | 027514 000001 000000 003777 027515 002602 |
| first program after a second user logged in | 000024 000001 000000 000124 001027 000201 |

They differ with what ran before, which fits the code: the start sets no register of its own except P
(`REENTRANT-START/README.md` section 5 shows the same with a program that prints its registers).

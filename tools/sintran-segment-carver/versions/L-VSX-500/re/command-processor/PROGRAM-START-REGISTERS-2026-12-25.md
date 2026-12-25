# Program start registers - STUSE 014121B onward (L07)

Static reading of the resident code in `resident/SINTRAN-DATA_commoncode.dis`, 2026-12-25.
Symbols from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`.
Follows REENTRANT-START/README.md section 6, open point 1. No lane-2 run was made for this page.

## Names found

| Address | Symbol | Note |
|---|---|---|
| 014121 | STUSE | the code the start path jumps to |
| 032640 | MSTUS | address STUSE hands to another level |
| 032600 | MOINF | cell block just before MSTUS |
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
STUSE itself never loads the program's start address into P and never sets A, D, T, X, L or B
for the program. The only register it writes into another level is level 2's P, set to MSTUS.

## MSTUS 032640 - what level 2 runs first

| Address | Code | What it does |
|---|---|---|
| 032640 | JXZ 14 | X = 0: go to 032654 |
| 032641-032653 | loop | uses X and T as a chain (LDATX/LDXTX), writes words through B; ends when X = 0 |
| 032654 | LDA -45; COPY SA DB | B := (032607), a MOINF cell |
| 032656 | PON; EXIT | paging on; P := L |

So when level 2 leaves MSTUS: X = 0, B = the word in 032607, P = level 2's own L.
A, D and T are what the loop left, or what level 2 held before if X was 0 at entry.
Where level 2's L and the MOINF cells are set was NOT read.

## The four measured sets

The order of the six numbers in the coordinator's message (which number is which register) is
not stated there and was not checked here, so no line can be matched register by register.

| Set | Explained by this reading? |
|---|---|
| RONNY after log-in 42/1/0/026125/027034/144200 | NO. 144200 is the S3CP frame base; this reading does not show where it is put in B. |
| After DUMP-PROGRAM-REENTRANT 001130/1/1/0/001133/000560 | NO |
| After BRF-LINKER 027514/1/0/003777/027515/002602 | NO |
| LANE2 after LIST-FILES 24/1/0/124/1027/201 | NO |

What the reading does support: STUSE and MSTUS do not load fixed start values, so the program
gets registers left behind by earlier code on the level it runs on. This agrees with the REGSA
result in REENTRANT-START/README.md section 5 (the start sets no register of its own).

## Not resolved

- Which level the user program runs on, and whether MSTUS's EXIT is the jump into the program.
  GUESS, NOT VALIDATED: P := L in MSTUS is that jump, with L set by the code that last ran on level 2.
- What 010000 (NUPIA) and 001135 (XBMRE, which loads PCR with TRR) change before the hand-over.
- What fills MOINF 032600-032610 and the chain MSTUS walks.
- Record 004007 word 14 and the call to 004735.

## Second pass: 010000, 001135 and the MOINF cells

### 010000 (RESES), called from STUSE 014135

| Address | Code | What it does |
|---|---|---|
| 010000 | LDX I -2 | X := (TTIFI 144032), the own terminal datafield (pool 007776 = 144032) |
| 010001-010005 | LDA ,X 3; BSKP ZRO 50; BSKP ONE 40; JMP 22 | if word 3 has field 40 set and field 50 clear, go to 010027 (EXIT) |
| 010006 | LDX ,X 0 | X := word 0 of the datafield |
| 010007-010011 | IOF; COPY SL DA; STA -12 | L saved in 007777 |
| 010012-010016 | LDT 16 (42B); call XGTDF; AND 170076B; LDT 13 (42B); call XSTDF | datafield word 42B: bits 0, 6-11 cleared (mask 170076B kept) |
| 010017-010023 | LDT 15 (-45B); call XGTDF; BSET ZRO 60 DA; call XSTDF | datafield word -45B: bit 6 cleared |
| 010024-010027 | LDA -25; COPY SA DL; ION; EXIT | L restored from 007777, return |

It changes two datafield words and leaves A, T, X as whatever XGTDF/XSTDF left. Bit names NOT resolved.

### 001135 (XBMRE), called from STUSE 014136

| Address | Code | What it does |
|---|---|---|
| 001135 | COPY SX DD | D := X (X saved in D) |
| 001136-001137 | LDX I 20; LDT ,X 17 | X := RTREF (004007); T := RT description word 17 |
| 001140-001144 | IOF; LDA 16; STA ,X 17; TRR PCR; ION | word 17 and PCR := 035616B (pool 001157) |
| 001145-001146 | COPY SL DX; JPL I 12 | X := L; call the address in pool 001160 = 144163B |
| 001147-001151 | COPY SX DL; COPY ST DA; TRR PCR | L back from X; PCR := the old word 17 |
| 001152-001155 | LDX I 4; STA ,X 17; COPY SD DX; EXIT | word 17 restored; X restored from D |

So 001135 runs the code at 144163B under page table setting 035616B and then puts the old setting back.
Leaves A = T = the old word 17, X and L as on entry, D = X. What runs at 144163B was NOT read
(144163B is in the S3CP frame page; GUESS, NOT VALIDATED: it is code placed there, not a frame cell).

### MOINF 032607 and 032610 - who writes them

The two cells are written by the code just before MSTUS:

| Address | Code | What it does |
|---|---|---|
| 032631 | STA -21 | 032610 := A (0 or bit 140 set, from the test at 032621-032630) |
| 032632-032633 | COPY SB DA; STA -24 | **032607 := B of the code running here** |
| 032634 | LDT I 71; LDXTX 7 | T := (GLOBP/SEGTB 004320); X := word 7 of that |
| 032636-032637 | LDT I 70; POF | T := (CORMB 004322); paging off |
| 032640 | MSTUS | the chain loop, with that X and T |

Entries into this code: pool words 033536 = 032611 and 033542 = 032616 (symbols ID10 = 033537 and
WT10 = 033542 lie on this table; what the table is was NOT read).

So the B a program gets at the EXIT in MSTUS is the B that was live when 032611/032616 last ran and
stored it in 032607. The X loop walks the chain that starts at word 7 of the block in GLOBP (004320),
with T = (CORMB 004322); each step writes through B (STD ,B 0) and ends at X = 0.
GUESS, NOT VALIDATED: the loop moves page table entries for a segment list (POF, PCR-like words).

### What this adds to the measured sets

Still no set is explained. The B that the program gets now has a named source (032607, stored at
032633), but which code last passed 032633 before each measured start is not known from the static
reading. The breakpoint at 032656 (MON lane low, boot 8b) is the measurement that answers it.

# The :PROG loader's 2-bank test and warning 307B - L07

Carve 2026-12-25 of resident 013637-014030 (`../../resident/SINTRAN-DATA_commoncode.dis`, base 0). All numbers
octal. [V] read in the bytes or the symbol list, [I] inferred, [OPEN] not done. Symbols: SYMBOL-1-LIST (L07).

## Which structure and which field [V]

| Step | Code | What it does |
|---|---|---|
| segment number | 013651 `LDT I -21`, 013654 `LDA I -24` (both through the pool cell 013630 -> 144061) | the number is `BC1SE` (144061): the terminal's background segment, the one MON-ADP puts in `ACT1SEG` (`"BFIELD".BC1SEGM=:CURPROG.ACT1SEG`, RP-P2-MON-ADP 124010) |
| into the RT description | 013652 `JPL I 134` -> 014006 -> 004735 | swaps that number into the current RT description's word 14 (ACT1S), as in `REENTRANT-START/README.md` §3 |
| entry address | 013653-013657 | `2BOLD` (145570) := T; A := BC1SE * 10B + M[004321]; stored in `2BSEG` (145571). So **2BSEG = the address of segment BC1SE's 8-word entry in the segment table** (base M[004321] = SEGST, bank M[004320] = SEGTB) |
| header checks | 013703-013711 | X := M[145567] (`2BXRE`); A D := words 4 and 5 there; the code goes on only on the `SKP IF DD MGRE SA` path, and only if word 6 there is 0. [V code; I: these are the :PROG header's bank-2 words (firstBank2, lastBank2) and the next word, which makes this branch "the file is a 2-bank file"] |
| **the test** | 013712 `LDX I 100` (X := M[2BSEG]), 013713 `LDT I 100` (T := M[SEGTB]), 013714 `LDDTX 2` | A := entry word 2 (**LOGAD**), D := entry word 3 (**SEGLE**), read from physical memory |
| compare | 013715 `LDT 104` (T := 000200), 013716 `SKP IF DD UEQ ST` | **SEGLE == 200B** -> 013720 A := 307, `MON 64` (ERMSG) prints warning 307, then 013742: the program goes on without the second bank |
| otherwise | 013723-013741 | A := (LOGAD AND 1700) + 100, times 2, kept: the data bank is set up 100B pages above the program bank [V code; I meaning] |

So the structure is **the system segment table entry of the terminal's background segment** (not the RT description
and not a :PROG field), and the field is **word 3, SEGLE**. The value tested is the whole word, not only its low
10 bits. [V]

## The text and what the manual says [V]

- Error 307B (199) = "2-BANK PROG. FILE, BUT SEGMENT IS ONLY 1-BANK". Error 310B (200) = "NO SUCH PAGE IN DATA
  BANK, PROGRAM STARTS AS 1-BANK". Both are warnings (System Supervisor ND-30.003.7, error list and comment 27).
- Comment 27: "SINTRAN has found an old format in a :PROG file ... The old format for 1-bank programs was changed
  when 2-bank programs were introduced. Reload of the program will remove format inconsistency."

## What makes SEGLE 200B: [OPEN]

- SEGLE counts 1024-word pages (S3CP: SEGLE 52 for 53248 words, `../../segments/manifest.json`). A bank is 100B
  pages, so 200B pages are two full banks. That a segment of exactly two banks is called "only 1-bank" is not
  explained by the code read here. Two readings, neither checked:
  1. on a system generated with 1-bank background segments, BC1SE's entry has SEGLE 200B (the old layout, where
     one segment held both the program and the data range of a single 64K space split another way);
  2. 200B is a flag pattern in SEGLE's upper bits on some systems.
- The manual ties the warning to an old **:PROG** format, but this code tests the **segment**. The :PROG side is
  only the header check before it (013703-013711). So the warning needs both: a :PROG header that asks for a
  second bank, and a background segment whose SEGLE is 200B. [V code; I reading]
- The background segments are not in the carved manifest, so their SEGLE on this pack is not known.

## To settle it (lane 2)

Read, on lane 2 with the debugger, for the terminal used: M[144061] (BC1SE) in its background, then the physical
words M[004320]:(M[004321] + BC1SE*10B + 2) and + 3 (LOGAD, SEGLE). If SEGLE is not 200B there, warning 307 can
not come from a real start of a 2-bank :PROG on lane 2, whatever the file holds.

## For sintranx [I]

sintranx should print warning 307 only when the background segment it models has SEGLE 200B. If it gives every
background program a 2-bank segment with another SEGLE, the warning never shows.

## Follow-up 2026-12-25: what SEGLE is, and what writes it

- **SEGLE is the segment's length in pages** [V in the NPL sources]. MON FIXC reads it as "A=SEGMENT SIZE" and uses it
  as the page count (RP-P2-MONCALLS.NPL 076237-076243, `A=:NPAG`). OPPSTART stores a page count into it
  (PH-P2-OPPSTART.NPL 041741-041764, `NPAGES` -> `*SEGLE@3 STATX`).
- **200B is the default length of a background segment** [V, the text of the source]: `LOADR=200 % LENGTH OF
  BACKGROUND SEGMENT`, next to `FLBPA=100 % FIRST LOGICAL PAGE IN BACKGROUND SEGMENT`. These are in
  NPL-SOURCE/NPL/0.SIN-GEN.NPL lines 346-347, in its default-values list (176002 `LOADR;`). That this generation
  source is the one used for the L07 image is NOT VALIDATED.
- **At start-up, OPPSTART does not write a background segment's SEGLE** [V for PH-P2-OPPSTART.NPL]. It sets SEGLE
  for the system segments (051313, and every second entry in the loop at 051321-051332), the spooling segments
  (050464) and the ND-500 data segments. For the first background segment it sets only the disc address (051315).
  These are the only `SEGLE ... STATX` stores in NPL-SOURCE/NPL. So the background segment's SEGLE comes from the
  segment table as the system was generated [I]. The resident loader code is not in these NPL files, so a store
  there cannot be ruled out [OPEN].
- So **on a system generated with the default, every background segment has SEGLE 200B, and every 2-bank :PROG
  gets warning 307B** [I, from the test at 013714-013716 plus the default]. The test itself is checked again here:
  `SKP IF DD UEQ ST` skips when D (SEGLE) is not equal to 200B, so the warning path 013720 is taken only when
  SEGLE = 200B [V].
- **Why exactly 200B counts as "only 1-bank":** [OPEN]. When SEGLE is not 200B, the loader puts the data bank at
  (LOGAD AND 1700B) + 100B pages (013723-013726). One reading, NOT VALIDATED: a segment generated with the default
  200B pages, starting at logical page FLBPA = 100B, is the 1-bank layout. A 2-bank background segment would then
  be generated with another length. No manual text found says this.

To settle it, the same lane-2 read as above: SEGLE of BC1SE's entry, on a system where a 2-bank program starts
without warning 307B.

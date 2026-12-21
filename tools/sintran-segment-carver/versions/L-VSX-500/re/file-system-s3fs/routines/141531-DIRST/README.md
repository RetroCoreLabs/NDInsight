# DIRST 141531B - the command DIRECTORY-STATISTICS

Entry of the command DIRECTORY-STATISTICS (S3FS, level 1, page table 4; command table word 2 =
141531B). Read from [DIRST.ASM](DIRST.ASM); pseudo-C in [DIRST.pseudo.c](DIRST.pseudo.c). Checked
on lane 2 (SINTRAN III VSX/500 L on nd100x, 2026-12-21): every number below was compared with the
same pack read by ndfs-py after the run (nd-lang `docs/measurements/test-system-layout-2026-12-13.md`,
rounds 30 and 31; command files `tools/image/lane2-commands/DST2.cmds`, `DST3.cmds`).

## What it prints

```
CR LF CR LF
DIR INDEX 0 : DISC-75MB-1 UNIT 0 : PACK-ONE CR LF
      (MAIN AND DEFAULT DIRECTORY) CR LF
      4986 PAGES UNRESERVED AND 19376 PAGES UNUSED OUT OF 36945 PAGES CR LF
      MAXIMUM UNUSED CONTIGUOUS AREA ON DIRECTORY 11756 PAGES CR LF
```

To a file the same bytes go in with even parity (DST3: 219 bytes, read back with ndfs-py).

| Text | Where the number comes from | Address |
|---|---|---|
| UNRESERVED | directory-table field 23B-24B (two words), loaded with `LDD ,X 23` from the 30B-word copy of the directory's record | 142414B |
| UNUSED | B56/B57: one for every 0 bit in the bit file | 141772B-141775B |
| OUT OF | B52/B53: GSIZE of the directory, its capacity | 141665B-141667B |
| MAXIMUM UNUSED CONTIGUOUS AREA | B46/B47: the longest run of 0 bits | 141777B-142010B, 142025B-142036B |

## The directory-table field 23B (unreserved)

The directory table is described in [../050121-GDDRT/README.md](../050121-GDDRT/README.md): one
30B-word record per entered directory, field 15B-16B the object file pointer, 17B-20B the user file
pointer. In the master block (ndfs-py `master_block.py`) the object file pointer is word 10B and
the unreserved count word 16B, so the record has the master block's words 5 places on, and field
23B is the master block's unreserved count. On lane 2 the printed 4986 equals ndfs-py's
`unreserved_pages` of the pack (measured, DST2 and DST3).

Every GDDRT/PDDRT call in S3FS whose field number resolves to 23B (the X literal read in the code):
CRDIR, WUSER, WOBJE, ALPOF, GIUSE, TAUSE, DEPO. CRUSE (CREATE-USER) and DLUSE (DELETE-USER) have none.

**CREATE-DIRECTORY** ([../136741-CRDIR/CRDIR.ASM](../136741-CRDIR/CRDIR.ASM)):

- 137137B-137152B: PDDRT fields 15B (object file pointer) and 17B (user file pointer) with 0, and
  21B with the bit file's start from ALBIT. So a new directory has no object file and no user file.
- 137153B-137161B: GSIZE gives the size; PDDRT stores it in field 23B (X = the word at 137237B =
  23B). A new directory starts with unreserved = its size.
- 137162B-137166B: B25 = (size shifted left 2).high word, less one when the low word is 0 = the
  number of bit-file pages less one (2 for 36945).
- 137171B-137352B, a loop over every page B32 = 0 .. size-1: when B32 equals B26 (the next
  bit-file page), 137340B-137352B take one off B25 and add one to B26 while B25 > 0, then
  137322B-137336B: ALPAG marks page B32 used, GDDRT field 23B (X = the word at 137425B = 23B), minus
  one, PDDRT. So unreserved goes down by the bit-file pages only: B25 + 1 = 3 on this pack. The
  other branch (137207B-137246B, bit 120B/60B of B7 set) reads bad-page blocks (RCBLO): not read.

**WUSER 053246B** (write a user entry): 053512B-053523B GDDRT field 23B, minus (T + 1) where T is
what WINDX returned, PDDRT; 053632B-053637B plus one (after RLPAG gives a page back); 053672B-053702B
minus (T + 1) again. **WOBJE 055750B** (write an object entry): 056101B-056120B, when WINDX's T > 0,
GDDRT field 23B minus T, PDDRT. WINDX's T is the number of index or sub-index pages it took
([../052501-WINDX/README.md](../052501-WINDX/README.md)). The "+ 1" is read below.

**GIVE-USER-SPACE** (GIUSE 144662B-144707B): field 23B minus n; below 0 gives error 54B (144673B);
PDDRT; then the user entry's double word 43B (reserved pages) plus n, WUSER (144715B-144725B).
**TAKE-USER-SPACE** (TAUSE 145300B-145327B): the user's word 43B set from B14 (error 55B, see
"TAKE-USER-SPACE's checks" below), WUSER, then field 23B plus n, PDDRT. **ALPOF** 144503B-144516B (inside
DELETE-USER's span) adds the user's word 43B to field 23B. Not read: DEPO 152350B-152366B.

Measured on lane 2 (nd-lang `tools/image/lane2-commands/DST4.cmds`, DIRECTORY-STATISTICS after each
step): CREATE-USER 4986 -> 4986, GIVE-USER-SPACE 10 -> 4976, TAKE-USER-SPACE 5 -> 4981,
DELETE-USER -> 4986.

**Page 0.** In CRDIR's loop, 137173B-137176B: when the page number B32/B33 is 0 (both words 0)
it jumps to 137322B, so ALPAG takes page 0 (the master block page) and one comes off field 23B.
CREATE-DIRECTORY therefore takes page 0 and the bit-file pages: 1 + 3 = 4 on this pack.

**The "+1" in WUSER** (053444B-053524B): when the user-file page slot is 0, RSPAG takes a new page
(053451B), it is zeroed (SETBL, WBLOC), WINDX puts it into the user file's index (T = index pages
taken), and field 23B goes down by T + 1: the index pages and this new data page.

**WOBJE's data page is charged to the user** (056033B-056053B): when the object-file page slot is
0, CUSED is called with A:D = 1 and the user (B3 shifted right 8) - it adds 1 to the user's pages
used ([../055206-CUSED/README.md](../055206-CUSED/README.md)) - and then RSPAG takes the page. Only
WINDX's index pages (T) come off field 23B.

**TAKE-USER-SPACE's checks** (145233B-145305B): n from CLPAR, negative gives 174B; the new
reserved count = user words 43B-44B minus n (B14); if that minus the pages used (words 45B-46B, B12)
is below 0: RUSEB, error 55B.

**The 7 pages on the lane-2 pack:** 36945 - 31952 (the users' reserved pages) = 4993, SINTRAN 4986.
By the code: page 0 and the bit file 3 (CRDIR), the user file's index page and data page (WUSER,
T + 1 = 2), the object file's index page (WOBJE, T = 1) = 7. ndfs-py's `_persist_master_block`
states the same seven, measured on SINTRAN M; here it is read in the L07 code.

## Pages unused and the largest area (141700B-142036B)

- B50/B51 (the run so far), B46/B47 (the longest run), B56/B57 (unused) are cleared.
- 141710B-141714B: GDDRT field 21B (X = the word at 142051B = 21B) gives the bit file pointer in
  B67 (the master block's bit file pointer is word 14B, 5 places before, as for fields 15B and 23B).
  141715B-141722B: B52/B53 (size) shifted left 2 (`SAD ZIN 2`), the A word taken, less one when
  the low part is 0: B71 = the last bit-file block number.
- For each block B72 = 0..B71: RBLOC reads it (141731B), B76 = the bits in this block: 040000B
  (16384, the word at 142056B) for a whole block, or for the last one B53 AND 037777B (the word at
  142055B).
- For each bit B74 = 0..B76-1: the word at block + B74/16, the bit B74 & 17B, tested by building
  `BSKP ONE n DT` from the word at 142060B and running it with EXR (141753B-141763B).
  - bit 0: unused + 1, run + 1 (141766B-141775B);
  - bit 1: if run > longest, longest = run; run = 0 (141777B-142012B).
- After the last block the run is closed the same way (142025B-142036B). The run goes on from one
  block to the next.

Checked on lane 2 (DST2): after the run ndfs-py gives 19381 0-bits among pages 0..36944 and a
longest run of 11756 - the numbers SINTRAN printed.

## Not read yet

The parameter reading (CLPAR, COLFI, OUTRC at 141550B-141575B), the questions DIRECTORY NAME: and
OUTPUT FILE:, the directory name match (COMPS 141615B), and every error exit (the jumps to
142527B, 142541B, 142545B). Lane 2 shows: no file of that name gives NO SUCH FILE NAME; no
parameters asks the two questions (round 29).

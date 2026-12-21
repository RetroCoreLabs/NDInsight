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

Where field 23B is set, read in [../../routines/136741-CRDIR/CRDIR.ASM](../136741-CRDIR/CRDIR.ASM)
(CREATE-DIRECTORY):

- 137153B-137161B: GSIZE gives the directory's size; PDDRT stores it in field 23B (X = the word at
  137237B = 23B). So a new directory starts with unreserved = its size.
- 137322B-137336B: for each page CREATE-DIRECTORY takes for itself, ALPAG marks it used, then GDDRT
  field 23B (X = the word at 137425B = 23B), minus one (`RADD CM1 0 DD`, `AAA -1` on a borrow),
  PDDRT back. So every page the directory's own structures take at creation is one less unreserved.

On the lane-2 pack: 36945 (size) - 31952 (the nine users' reserved pages) = 4993, and SINTRAN has
4986, 7 less. A new directory's own pages, read with ndfs-py on the pack: the bit file 3 pages
(contiguous, 18468B on), the object file's index block and one page, the user file's index block and
its one page = 7. NOT VALIDATED: that CREATE-DIRECTORY's loop takes exactly these 7 (the trip count
of the loop 137171B-137352B was not traced). The object file has 8 pages now; the 7 pages it got
after creation did not lower field 23B (else the count would be 4979).

NOT VALIDATED, not read yet: CREATE-USER (CRUSE 143423B), GIVE-USER-SPACE (GIUSE 144612B),
TAKE-USER-SPACE (TAUSE 145214B) and DELETE-USER (DLUSE 144265B) change field 23B by the quota they
move; the lane-2 numbers agree with that, the code was not read. GPADR also changes a field 23B
(075166B-075172B, minus one) of a record whose kind was not read.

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

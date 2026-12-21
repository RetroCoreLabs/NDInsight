# TERMINAL-STATUS: one row (TERMS 114704B, S3CP) - partly read

Read from `segments-ref/003-S3CP/003-S3CP.asm` (L07). The pointer words were named with the L07
symbol lists (`SINTRAN/kernel-browser/sintran-L07.json`). Measured on lane 2 alongside, nd-lang
`docs/measurements/test-system-layout-2026-12-13.md` rounds 29 to 31.

The row is `LOG.NO USER MODE CPU-MIN OUT OF LAST-COMMAND`. The part after MODE, 115120B-115231B:

| Address | Does |
|---|---|
| 115120B | prints the MODE text (chosen at 115100B-115117B) |
| 115121B-115136B | (B-171 - the word at 115246B) / 26B, the RT-description number, indexes a table of two-word values (`LDDTX 2`); divided (`RDIV`) and printed by DECU (040413B): the CPU-MIN column |
| 115143B-115146B | a 1 stored, a space printed (TCO, 026777B) |
| 115147B-115152B | GET1L (015013B) with T = B-177 (the terminal's datafield, from word 12B of the RT description at 115004B-115006B) and X = INLOG (145461B): A = the word INLOG of that datafield |
| 115153B | A = 0: DTDEC (040407B) prints, then the row ends at 115231B: no blanks, no last command |
| 115156B-115161B | A not 0: the double word at B-61 divided (`RDIV`) and printed by DTDEC: the OUT OF column |
| 115162B-115163B | TCO2 (026766B) prints the word at 115260B = 020040B: the two blanks |
| 115164B-115230B | the last command: characters from the buffer at the word 115262B/B-176, at most 17B, until CR (15B); a test on bit 0 of a flag word first (115166B-115203B) |

So the two blanks and the LAST COMMAND are printed only when the datafield's INLOG word is not 0.
That fits every lane-2 row: process 1 (670) started by the boot's initial commands had them, a
process started with a typed BATCH (672) never did and its OUT OF stayed 0.

INLOG (145461B, SYMBOL-1-LIST) is a word in the terminal's own memory: TERMS reads another
terminal's copy with GET1L. Places in S3CP that store into it through a pointer word holding
145461B (found by the literal, the routines around them not read; the name is the nearest symbol
before the address):

| Address | Store | Nearest symbol |
|---|---|---|
| 047652B | 1 (`SAA 1`, `STA I`) | RBACK |
| 065302B | 1 | UEPRE |
| 065357B | 0 (`STZ I`) | YOUHA |
| 067375B | 0 | WMESS |
| 102740B | -1 (`SAA -1`) | EXHEN |

Read (not stored) at 050024B (NMPIT) and 067542B (MBZME).

NOT VALIDATED (not read yet):
- which of these runs at a log-in, at a batch job's start and at the boot's initial commands, so
  why the boot's batch process 1 has INLOG not 0 and a typed BATCH does not;
- what DTDEC prints in the A = 0 branch (which value is in D there; lane 2 printed 0);
- where the double word at B-61 is computed (OUT OF counted 0, 1, 4 for 670 over 4 minutes);
- what the flag word at 115166B is, and the branch at 115171B-115203B.

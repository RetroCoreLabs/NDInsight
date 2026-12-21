# TERMINAL-STATUS: one row (TERMS 114704B, S3CP) - partly read (round 35 below)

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

## Read in round 35 (2026-12-21)

**The two number columns.**
- **CPU-MIN** (115121B-115136B): a double word from a table indexed by the RT-description number, divided with
  `RDIV` by the word at 004122B (9TIM2, SYMBOL-1-LIST) and printed by DECU.
- **OUT OF** (INLOG not 0): TERMS first calls 120723B with T = the target's datafield (115141B-115142B). That routine
  reads two words of the target with GET1L, X = 144115B and 144116B (the literals at 121007B and 121012B; TIMON /
  1TIMO, 2TIMO in SYMBOL-1-LIST). It takes the time now with MON 11 (120743B) and stores now - TIMON as a double
  word at B-61 (120744B-120751B). 115156B-115161B divide B-61 by 9TIM2 with `RDIV` and print it with DTDEC. So OUT OF
  is the whole time units since TIMON over 9TIM2. On lane 2 it counted one a minute (nd-lang test-system round 29).
- **DTDEC** (040407B): keeps the return address in D, then stores A at B-176 (040411B) and prints that one word
  (040430B on: a loop from X = -5 over a table at X+15, the table not read). In the INLOG = 0 branch (115153B-115155B) A is 0: the column
  shows 0, as lane 2 printed for process 672.

**Who reads TIMON.** S3CP 120730B (this row) and 123067B (another reader; it subtracts from ATIME 004136B and divides
by 9TIM2). The same two readers are in S3SCP. No segment carve stores into 144115B: the literal is loaded only by
those readers. The writer is resident code or addresses the datafield another way. NOT READ.

**The "nearest symbol" names above are not routine names.** RBACK, UEPRE, YOUHA, WMESS and EXHEN come from
SYMBOL-1-LIST, a resident list whose addresses overlap S3CP's (5NFUN, 5NMES and the like sit among S3CP's code too).
They say nothing about what the code is.

**What the stores look like** (each read, its caller not):
- 047650B-047652B: word 22 of the record at B-146 set to 11B, a call to 060616B, then word 22 and INLOG set to 1. It
  sits between MON 71 (escape off, 047623B) and MON 72 (escape on, 047715B), with a MON 70 command on one path
  (047713B).
- 065301B-065302B: INLOG := 1. Then two double words at 145653B and 145655B are cleared (065314B-065317B), the time
  is kept with MON 11 at B-63 (065343B-065344B), and a command is carried out with MON 317 (065346B). After it
  returns, INLOG := 0 (065357B).
- 102737B-102740B: INLOG := -1, after word 22 of the B-146 record := 1, B-141 and B-140 := 2. Then a file is opened
  with MON 50 (102752B), after a MON 43 close at 102707B.

**Lane 2 fixes what sintranx needs without the writers** (nd-lang test-system-layout-2026-12-13.md rounds 29 to 35,
command files TSB1 to TSB8):
- the process the boot's initial commands start has INLOG not 0, even with its job file missing (TSB4);
- one started by a typed BATCH has INLOG 0, also after an APPEND-BATCH of a missing file and 180 s on (TSB5 to TSB8);
- ABORT-BATCH 1 and BATCH keep 670's INLOG and its count (TSB2).
Built in ndmonlib 32e70aa from these.

NOT VALIDATED (not read yet):
- which of the stores above runs for the boot's batch process, and what sets its TIMON;
- 9TIM2's value (lane 2: one a minute);
- what the flag word at 115166B is, and the branch at 115171B-115203B;
- the mode and last command of a batch process running a job.

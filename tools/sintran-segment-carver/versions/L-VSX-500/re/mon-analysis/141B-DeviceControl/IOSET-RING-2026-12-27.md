# 141B DeviceControl (IOSET): the path of one call, read in a CPU ring (L07)

Read 2026-12-27. [V] read in the bytes or the ring, [I] inferred, [OPEN] not read.

## The call [V]

TNCT-2039B, user SYSTEM on the console, SINTRAN III VSX/500 L on nd100x (lane 2 boot 488, row
new-planc `tools/image/lane2-commands/MLA-TNCT1.cmds`). MON 141B at 000147B with A = 152B. The list at 152B holds four
parameter addresses: 625B, 156B, 157B, 160B. Their words: DeviceNo 1, IOFlag 1, RTProgram 0, CtrlFlag 0. The answer
was A 0 at P+1.

The CPU trace ring was turned on at the stop on the MON and read at the return (000150B): 605 instructions.

## The levels [V]

| ring entries | level | addresses |
|---|---|---|
| 0 | 1 | 000147 (the MON) |
| 1-38 | 14 | 072175 ... |
| 39-96 | 13 | 033672 ... |
| 97-111 | 2 | 032201 (CALLP) ... |
| 112-141 | 4 | 032043 ... |
| 142-401 | 2 | 032257 ... |
| 402-583 | **1** | **044021 (IOSET)** ... 010360 |
| 584-604 | 2 | 032477 ... |

IOSET (`044021B`, SYMBOL-1-LIST; its code in `025-S3IRPIT` and `016-S3SRPIT`, the bytes the same) runs on level 1.
A stop on IOSET with "level not 1" never fires.

## IOSET, for this call [V]

1. Fetches the parameters to ,B 20-23 (the common fetch at 000364B).
2. `044025-044030`: device AND 177700 compared with 100B (the file-number range) - not taken for device 1.
3. LOGPH `010376B` gives the device's data fields: input 053607B, output 053622B.
4. `044035-044040`: IOFlag (,B 21) not 0, so the OUTPUT field 053622B is used.
5. `044043-044044`: field word 3 bit 14 tested; `044057-044060`: bit 13 tested.
6. `044062-044063` `JPL I 33` to the resident helper at `004475B`. It reads the field's words -3 and -4
   (an address and its bank), and with LDATX it fetches the address of a routine: here 046174B. Which table that
   word is in, and whether CtrlFlag chooses the entry, is [OPEN].
7. `044070 SWAP SP DL`: the routine is entered: **CTRTO** `046174B`.
8. Back at `044071`: A 0 is stored for the caller (`044102 STA ,B 12`), and the call returns.

## CTRTO 046174B [V]

T:D is the physical address from the output field's words -4 (bank, shifted right 6) and -3. Each access is
`LDX <constant>; RADD SD DX; LDATX/STATX/STZTX`, so the offsets are the constants in the table IDSTA `046241B`
(`046241`-`046247` = 22, 16, 17, 21, 13, 15, 20, octal):

| step | word (offset from D) | what is done |
|---|---|---|
| 046201-046205 | 22B | bit 15 cleared (`BSET ZRO 170 DA`) |
| 046206-046210 | 16B | set to 0 |
| 046211-046213 | 17B | set to 0 |
| 046214-046216 | 21B | set to 0 |
| 046217-046221 | 13B | set to 0 |
| 046222-046227 | 15B -> 20B | word 15B copied into word 20B |

It ends with A = 0 and EXIT.

The routine's names nearby (SYMBOL-1-LIST): FDMTA 046173B, CTRTO 046174B, IDMTA 046201B, FDSTA 046233B (an offset
table for a sibling routine), IDSTA 046241B.

**What these words are is [OPEN].** They are in a structure the output data field points at (words -3/-4), not in
the data field itself. Read as a buffer header, the steps look like "empty the buffer and clear a mode bit", but
that is [I] and must not be built on. The next step is to find the structure's layout (the driver that fills
words 13B-22B) before ndmonlib models this call (ndmonlib docs/BUGS.md M252).

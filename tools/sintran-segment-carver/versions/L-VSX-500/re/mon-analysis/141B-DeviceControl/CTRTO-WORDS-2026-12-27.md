# 141B DeviceControl: what CTRTO's words 13B-22B are (2026-12-27)

Follows `IOSET-RING-2026-12-27.md` in this folder, which left open what the six words CTRTO 046174B changes are.
Marks: [V] read in a source named here, [I] inferred, [OPEN] not known.

## Where the words are [V]

CTRTO reaches the words through the output data field's words -4 and -3, not through the field itself (IOSET note,
"CTRTO 046174B"). On SINTRAN VSX (versions K and later) a terminal data field is split: a small resident part in the
DPIT, the rest outside it. In the resident part word -4 is TDFPHPAGE and word -3 is TDFLGADDR (VSX-DOC appendix
C.3.2, pages 289-291, `Reference-Manuals/ND-820023-1-EN SINTRAN III-VSX System Documentation.md`; summed up in
`Operations/SINTRAN/TERMINAL-DATAFIELDS.md` section 2.3). So the structure CTRTO writes is **the outside part of the
terminal's output data field**: its physical page is in word -4, its address in word -3. [V] for the names; that
CTRTO's T:D is built from exactly these two words is [V] from the ring (IOSET note).

## The six words, by the data field layout [V names, I match]

The output part has words 0-13B as the input part and 14B-21B as buffer words (DATAFIELDS page 49,
`Reference-Manuals/ND-60.112.01 SINTRAN III System documentation Appendix A - Data Fields.md`; the VSX output part is
"as 2.2, plus 6 PDISPLAY and 25 ONSMSG", VSX-DOC page 291). The input part names those words (DATAFIELDS page 47):

| word | name (input part) | CTRTO does | reads as |
|---|---|---|---|
| 13B | DERROR, error code | set to 0 | clear the error code |
| 15B | MAX, buffer size | read | |
| 16B | BHOLD, characters in buffer | set to 0 | buffer empty |
| 17B | HENTE, fetch pointer | set to 0 | fetch from the start |
| 20B | CFREE, free places | set to word 15B (MAX) | all places free |
| 21B | FYLLE, fill pointer | set to 0 | fill from the start |
| 22B | MINBHOLD (output part, initial 40) | bit 15 cleared | [OPEN] |

[I] Read this way, CTRTO empties the terminal's output buffer: no characters held, both pointers at the start, all
places free, no error. That the output part's buffer words 14B-21B carry the same names as the input part's is
[I]: page 49 lists them only as "buffer words". What bit 15 of word 22B is, is [OPEN] (MINBHOLD is a count in the
table; a flag in its top bit is not named in any source read).

## What a lane-2 boot must read to settle it

At the 141B call (TNCT-2039B, 000147B, level 1):
1. the output field's words -4 and -3: 053616B and 053617B (field 053622B from LOGPH), before the call;
2. from them the physical address of the outside part, and its words 13B-22B, before and after the call.
Expect, if the reading above is right: after the call 13B, 16B, 17B, 21B are 0, 20B equals 15B, and 22B has bit 15
clear; 14B (BUFST) and 15B unchanged.

The row is new-planc `tools/image/lane2-commands/MLB-TNCT141D.cmds`.

## Measured: lane 2 boot 630 (2026-12-27) [V]

SINTRAN III VSX/500 L on nd100x, row MLB-TNCT141D, TNCT-2039B on terminal 1 (user SYSTEM), debugger stops at
000147B (the MON) and 000150B (P+1). The readings are kept in WSL `~/mlow-keep/b630-dbg.txt`.

- The resident output field's words -4 and -3 (053616B, 053617B, read through level 14's page table): 000556B and
  134200B.
- The outside part is at physical 1334200B (0x5B880). Its word 0 is 053622B (back to the resident output field), word
  3 is 114054B (the same TYPRING as the resident field), and word 11B is 046174B, CTRTO itself: word 11B is SETDV, "set
  device", in the data field table above. How 000556B and 134200B make 1334200B (bank 5 = 000556B shifted right 6,
  then 134200B in that bank) fits, but is [I]: the part was found by reading at that address.
- Words 13B-22B before -> after the call (A 0, back at P+1):

| word | name | before | after |
|---|---|---|---|
| 13B | DERROR | 0 | 0 |
| 14B | BUFST | 244B | 244B |
| 15B | MAX | 270B | 270B |
| 16B | BHOLD | 0 | 0 |
| 17B | HENTE | 255B | 0 |
| 20B | CFREE | 270B | 270B |
| 21B | FYLLE | 255B | 0 |
| 22B | MINBHOLD | 134B | 134B |

Words 0-12B did not change. The prediction above holds. In this case the buffer held nothing (BHOLD 0, CFREE = MAX),
so only the two pointers changed; a call with characters still waiting, or with bit 15 of 22B set, is not measured.

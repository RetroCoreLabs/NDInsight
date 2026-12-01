# Figure IV.2.1 - Microprogram Separation of Internal (CPU) or External Interrupts on Level 10, 12, or 13

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 122.
Back to the manual: [page 122](../ND-06.016.01_NORD-100_Input_Output_System.md#page-122)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A flowchart of the microprogram only. SVG + table + one PlantUML diagram. One diagram (not one per path): all boxes sit in the one microprogram lane, so PlantUML cannot interleave lanes, and the four exits read clearly as if/else branches. No WaveDrom: the figure has no bus signal and no timing.

## The original

![Scan of Fig. IV.2.1](./p122-fig-IV.2.1.scan.png)

## Phases

ND names no phase in this figure. It runs before any bus cycle (the bus search starts at IDX, Fig. IV.2.2).

## Step table

| # | Path | Who | What happens / element | ND text (verbatim) | Source |
|---|---|---|---|---|---|
| 1 | all | microprogram | IDENT PLxx has been entered (entry arrow) | IDENT PLXX | Fig. IV.2.1 p122 |
| 2 | all | microprogram | The level number PLxx is put in a CPU scratch register | PLACE PLXX OF IDENT IN A CPU SCHRATCH REGISTER (sic) | Fig. IV.2.1 p122 |
| 3 | all | microprogram | Is the level 13? | PL 13 ? | Fig. IV.2.1 p122 |
| 4 | level 13 | microprogram | Level 13: is the interrupt from the real-time clock on the CPU? | YES; CPU RTC ? | Fig. IV.2.1 p122; p121 text: RTC is on the CPU |
| 5 | level 13, RTC | microprogram | Yes: the CPU handles its own clock. Where the flow goes after this box is not drawn (OPEN) | YES; HANDLE CPU RTC | Fig. IV.2.1 p122 |
| 6 | level 13, not RTC | microprogram | No: go to the right-hand return line | NO | Fig. IV.2.1 p122 |
| 7 | not 13 | microprogram | Is the level 12? | NO; PL 12 ? | Fig. IV.2.1 p122 |
| 8 | level 12 | microprogram | Level 12: is it terminal number 1 (device 300 octal, on the CPU)? | YES; TERM NO. 1. ? | Fig. IV.2.1 p122; p121 text |
| 9 | level 12, term 1 | microprogram | Yes: handle terminal 1. Exit not drawn (OPEN) | YES; HANDLE TERM NO 1 | Fig. IV.2.1 p122 |
| 10 | level 12, not term 1 | microprogram | No: right-hand return line | NO | Fig. IV.2.1 p122 |
| 11 | not 13, not 12 | microprogram | Is the level 10? | NO; PL 10 ? | Fig. IV.2.1 p122 |
| 12 | level 10 | microprogram | Level 10: terminal number 1? (this diamond has no '?' in the scan) | YES; TERM NO. 1 | Fig. IV.2.1 p122 |
| 13 | level 10, term 1 | microprogram | Yes: handle terminal 1. Exit not drawn (OPEN) | YES; HANDLE TERM NO. 1 | Fig. IV.2.1 p122 |
| 14 | level 10, not term 1 | microprogram | No: right-hand return line | NO | Fig. IV.2.1 p122 |
| 15 | bus search | microprogram | PL 10 ? NO and the right-hand return line meet at a junction dot (arrow into the dot from the right) | NO | Fig. IV.2.1 p122 |
| 16 | bus search | microprogram | Start the interrupt search on the bus: micro routine IDX (entry of Fig. IV.2.2). Level 11 always comes here. | IDX - INITIATE SEARCH FOR INTERRUPT IN NORD-100 BUS | Fig. IV.2.1 p122; p122 text |

## Drawing (redrawn from the scan)

![Fig. IV.2.1 redrawn](./p122-fig-IV.2.1.flow.svg)

## Activity diagrams

Source (PlantUML): [all](./p122-fig-IV.2.1.plantuml-all.puml).

![Activity diagram: all](./p122-fig-IV.2.1.plantuml-all.svg)

## What the drawings cannot show exactly like ND

- No WaveDrom: the figure has no bus signal and no timing.

## Open and inferred points

- Where the three HANDLE boxes go next is not drawn in Fig. IV.2.1 (not in the text either).
- 'TERM NO. 1. ?' (level 12) and 'TERM NO. 1' (level 10, no question mark) are printed differently; we keep both as printed.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| entry arrow 'IDENT PLXX' into the first box | yes | yes (start + [1]) | n/a |
| box PLACE PLXX OF IDENT IN A CPU SCHRATCH REGISTER, sic spelling | yes | yes | n/a |
| 6 diamonds PL 13 ?, CPU RTC ?, PL 12 ?, TERM NO. 1. ?, PL 10 ?, TERM NO. 1 (no ?) | yes | yes | n/a |
| 3 HANDLE boxes, texts differ: 'HANDLE CPU RTC', 'HANDLE TERM NO 1', 'HANDLE TERM NO. 1'; no exit arrow | yes | yes, each ends in 'detach' = no exit drawn | n/a |
| YES labels (6) and NO labels (6) | yes | yes | n/a |
| right-hand return line: three NO arrows end at it with arrowheads | yes | as text ('NO -> right-hand line') | n/a |
| return line comes down, turns left, arrowhead into a junction dot on the main line | yes | yes (merge) | n/a |
| box IDX - INITIATE SEARCH FOR INTERRUPT IN NORD-100 BUS | yes | yes | n/a |

## Checked

- Checked against PDF page 122 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. IV.2.2](./p123-fig-IV.2.2.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

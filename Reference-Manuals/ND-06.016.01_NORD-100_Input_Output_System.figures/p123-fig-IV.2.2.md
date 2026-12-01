# Figure IV.2.2 - IDENT Micro Routine and CPU - Bus Handshake Logic Interaction

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 123.
Back to the manual: [page 123](../ND-06.016.01_NORD-100_Input_Output_System.md#page-123)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A flowchart with a handshake to the bus: SVG, table, PlantUML and WaveDrom. There is one path (the two WAIT loops are waits, not branches), so one PlantUML diagram and one waveform.

## The original

![Scan of Fig. IV.2.2](./p123-fig-IV.2.2.scan.png)

## Phases

- **BEFORE THE ADDRESS CYCLE**: bus request and set-up (ND gives this part no phase name)
- **ADDRESS CYCLE**: ADDR. CYCLE : PLXX -> IDB 0-15 -> WDA -> BD 0-23
- **DATA CYCLE**: DATA CYCLE : IDENTCODE <- (BD 0-23 -> DBR)
- **DATA CYCLE COMPLETED**: CONTENT OF DBR TO A-REG. (DBR -> IDB)

ADDRESS CYCLE and DATA CYCLE are the section names inside ND's tall handshake box and the captions of the data path under the flowchart. DATA CYCLE COMPLETED is ND's decision text; we start that phase at the decision (step 14). Steps 1-4 come before the address cycle and have no ND name (grey).

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): ⬜ BEFORE THE ADDRESS CYCLE; 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE; 🟧 DATA CYCLE COMPLETED. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | ⬜ BEFORE THE ADDRESS CYCLE | ident | microprogram | Entry from Fig. IV.2.1 | IDX | Fig. IV.2.2 p123 |
| 🔹2 | ⬜ BEFORE THE ADDRESS CYCLE | ident | microprogram -> BCU | Ask for the bus: BUSRQ to the bus control unit | REQUEST ALLOCATION OF NORD-100 BUS; BUSRQ; BUS CONTROL UNIT - BCU | Fig. IV.2.2 p123; p124 |
| 🔹3 | ⬜ BEFORE THE ADDRESS CYCLE | ident | BCU -> handshake logic | When the bus is given, the BCU starts the handshake logic | START CYCLE | Fig. IV.2.2 p123 |
| 🔹4 | ⬜ BEFORE THE ADDRESS CYCLE | ident | microprogram -> handshake logic | Tell the handshake logic this is an IDENT cycle; put PLxx on IDB. Four arrows go across (what each line is: OPEN) | -INFORM CPU BUS CONTROL LOGIC -PASS PLXX INFORM. TO IDB; IDENT PLXX CYCLE IN PROGRESS | Fig. IV.2.2 p123; p124 |
| 🔹5 | 🟨 ADDRESS CYCLE | ident | handshake logic -> bus | Address cycle: PLxx through WDA onto BD 0-23, and BAPR to the bus | ADDRESS CYCLE; BAPR.; ADDR. CYCLE : PLXX ->; IDB 0-15; WDA; BD 0-23 | Fig. IV.2.2 p123 |
| 🔹6 | 🟨 ADDRESS CYCLE | ident | handshake logic -> microprogram | Address cycle done: release the microprogram's wait | -ADDRESS CYCLE COMPLETED; RELEASE WAIT | Fig. IV.2.2 p123 |
| 🔹7 | 🟨 ADDRESS CYCLE | ident | microprogram | Wait until the address cycle has finished (NO -> WAIT; the WAIT line has no arrowhead) | IS ADDRESS CYCLE FINISHED; NO; WAIT | Fig. IV.2.2 p123 |
| 🔹8 | 🟩 DATA CYCLE | ident | microprogram | A register to IDB (the way out of the diamond has no YES label). Why A goes to IDB in an IDENT cycle is not said (OPEN) | A - REGISTER TO IDB | Fig. IV.2.2 p123 |
| 🔹9 | 🟩 DATA CYCLE | ident | handshake logic -> bus | Data cycle: BOUTIDENT to the bus = start the search chain | DATA CYCLE; BOUTIDENT | Fig. IV.2.2 p123 |
| 🔹10 | 🟩 DATA CYCLE | ident | handshake logic | Wait for BDRY (printed BDRV.) | -WAIT FOR BDRV. (sic) | Fig. IV.2.2 p123 |
| 🔹11 | 🟩 DATA CYCLE | ident | bus -> handshake logic | BDRY comes in from the bus: the ident code of the interrupting device is on BD | BDRY; -BDRY. RECEIVED i.e. IDENT CODE FROM INTERRUPTING DEVICE IS VALID ON BD | Fig. IV.2.2 p123; p124 |
| 🔹12 | 🟩 DATA CYCLE | ident | handshake logic | BD is clocked into DBR (BD 0-23 -> junction dot -> DBR) | -BD -> DBR; DATA CYCLE : IDENTCODE <-; DBR | Fig. IV.2.2 p123; p124 |
| 🔹13 | 🟩 DATA CYCLE | ident | handshake logic -> microprogram | Release the microprogram's second wait | RELEASE WAIT | Fig. IV.2.2 p123 |
| 🔹14 | 🟧 DATA CYCLE COMPLETED | ident | microprogram | Wait until the data cycle has completed (NO -> WAIT) | DATA CYCLE COMPLETED; NO; WAIT | Fig. IV.2.2 p123 |
| 🔹15 | 🟧 DATA CYCLE COMPLETED | ident | microprogram | YES: DBR -> IDB -> A register | YES; CONTENT OF DBR TO A-REG. | Fig. IV.2.2 p123; p124 |
| 🔹16 | 🟧 DATA CYCLE COMPLETED | ident | microprogram | Arrow down onto a long horizontal line: the routine ends; the next instruction starts (text) | - | Fig. IV.2.2 p123; p124 text |

## Drawing (redrawn from the scan)

![Fig. IV.2.2 redrawn](./p123-fig-IV.2.2.flow.svg)

## Activity diagrams

Source (PlantUML): [ident](./p123-fig-IV.2.2.plantuml-ident.puml).

![Activity diagram: ident](./p123-fig-IV.2.2.plantuml-ident.svg)

## Timing

Source (WaveDrom JSON): [ident](./p123-fig-IV.2.2.wavedrom-ident.json).

![Timing: ident](./p123-fig-IV.2.2.wavedrom-ident.svg)

## What the drawings cannot show exactly like ND



## Open and inferred points

- What each of the four 'IDENT PLXX CYCLE IN PROGRESS' arrows carries is not stated.
- Why the microprogram moves the A register to IDB (step 8) in an IDENT cycle is not stated; the box is printed as is.
- The figure does not show when BOUTIDENT goes back high; the waveform takes it from Fig. IV.2.3 (ND-100-BUS-CYCLES.md open item 3, INFERRED).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| entry IDX with arrow | yes | yes | head text |
| box REQUEST ALLOCATION OF NORD-100 BUS | yes | yes | BUSRQ row [2] |
| line BUSRQ with arrowhead into box BUS CONTROL UNIT - BCU | yes | yes | yes |
| BCU arrow down into the small box START CYCLE inside the tall box | yes | yes | edge [3] |
| box -INFORM CPU BUS CONTROL LOGIC -PASS PLXX INFORM. TO IDB | yes | yes | IDB row [4] |
| 4 parallel arrows out + 4 parallel arrows in, text IDENT PLXX CYCLE IN PROGRESS | yes | as text ('4 arrows') | n/a |
| tall handshake box, three parts split by two lines: START CYCLE/ADDRESS CYCLE / -ADDRESS CYCLE COMPLETED/DATA CYCLE / -WAIT FOR BDRV. ... | yes | yes (lane) | PHASE row |
| dashed vertical line right of the tall box (bus edge) | yes | as lane border | n/a |
| BAPR. arrow out to the right | yes | yes | yes |
| BOUTIDENT arrow out to the right | yes | yes | yes |
| BDRY arrow in from the right | yes | yes | yes |
| two RELEASE WAIT lines, sloped end with arrowhead into the diamond's upper right edge | yes | yes | edges [6] [13] |
| diamond IS ADDRESS CYCLE FINISHED, NO -> box WAIT (no arrowhead), no YES label | yes | yes | n/a |
| box A - REGISTER TO IDB | yes | yes | IDB row |
| diamond DATA CYCLE COMPLETED, NO -> WAIT (no arrowhead), YES label | yes | yes | n/a |
| box CONTENT OF DBR TO A-REG. | yes | yes | IDB row |
| arrow down onto a long horizontal end line | yes | yes (stop) | n/a |
| data path: ADDR. CYCLE : PLXX ->, DATA CYCLE : IDENTCODE <-, IDB 0-15 arrow into WDA, BD 0-23, junction dot, arrow into DBR, DBR back up with arrowhead onto IDB | yes | as text in boxes | BD and IDB rows |

## Checked

- Checked against PDF page 123 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. IV.2.1](./p122-fig-IV.2.1.md), [Fig. IV.2.3](./p125-fig-IV.2.3.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

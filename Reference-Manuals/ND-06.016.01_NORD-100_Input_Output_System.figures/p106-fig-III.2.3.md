# Figure III.2.3 - IOX/IOXT Microprogram and CPU Bus Handshake Logic Interaction

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 106.
Back to the manual: [page 106](../ND-06.016.01_NORD-100_Input_Output_System.md#page-106)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG, PlantUML (one per path: OUTPUT, INPUT), step table. No WaveDrom: see cannot-show note. Column "III.2.7 #" gives the matching step of Fig. III.2.7.

## The original

![Scan of Fig. III.2.3](./p106-fig-III.2.3.scan.png)

## Phases

Phase choice: ND names ADDRESS CYCLE, DATA CYCLE and DATA CYCLE COMPLETED inside the BHL box. Steps 1-4 come before START CYCLE and ND gives them no phase name (grey). DATA CYCLE COMPLETED starts at step 14, where ND prints it.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): ⬜ BUS ALLOCATION (no ND phase name); 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE; 🟧 DATA CYCLE COMPLETED. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source | III.2.7 # |
|---|---|---|---|---|---|---|---|
| 🔹1 | ⬜ BUS ALLOCATION (no ND phase name) | both | microprogram | Bus transfer needed: request the bus | BUS TRANSFER; REQUEST ALLOCATION OF NORD-100 BUS | Fig. III.2.3 p106; text p105 | - |
| 🔹2 | ⬜ BUS ALLOCATION (no ND phase name) | both | microprogram -> BCU | BUSRQ to the bus control unit | BUSRQ; BUS CONTROL UNIT -BCU | Fig. III.2.3 p106 | - |
| 🔹3 | ⬜ BUS ALLOCATION (no ND phase name) | both | microprogram -> BHL | Tell the CPU bus handshake logic (BHL) that this is an IOX cycle; device register address onto IDB. Drawn as 4 parallel arrows out, a gap, 4 parallel arrows in | -INFORM CPU BUS HANDSHAKE LOCIG (sic) -PASS DEV. REG. ADDR. TO IDB; IOX CYCLE IN PROGRESS | Fig. III.2.3 p106; text p105 | - |
| 🔹4 | ⬜ BUS ALLOCATION (no ND phase name) | both | BCU -> BHL | BCU grants the bus: IACT into START CYCLE | CPU ALLOCATION ACKNOWLEGDE (sic) - IACT; START CYCLE | Fig. III.2.3 p106 | - |
| 🔹5 | 🟨 ADDRESS CYCLE | both | BHL | Address cycle: BAPR out on the bus; the address goes IDB -> WDA -> BD 0-23 (drawing at the bottom). = III.2.7 steps 1-3 | ADDRESS CYCLE; BAPR; IDB 0-15; WDA; BD 0-23 | Fig. III.2.3 p106 | 1-3 |
| 🔹6 | 🟨 ADDRESS CYCLE | both | microprogram | Test: address cycle finished? NO -> WAIT (line to the WAIT box, no arrowhead) | IS ADDRESS CYCLE FINISHED; NO; WAIT | Fig. III.2.3 p106 | - |
| 🔹7 | 🟨 ADDRESS CYCLE | both | BHL -> microprogram | Address cycle completed: RELEASE WAIT arrow into the decision; YES | -ADDRESS CYCLE COMPLETED; RELEASE WAIT; YES | Fig. III.2.3 p106 | - |
| 🔹8 | 🟩 DATA CYCLE | both | microprogram | A register onto IDB (then WDA -> BD), whatever the direction. = III.2.7 step 5 | A - REGISTER TO IDB | Fig. III.2.3 p106; text p105 | 5 |
| 🔹9 | 🟩 DATA CYCLE | both | BHL | Data cycle: BIOXE out. = III.2.7 step 6 | DATA CYCLE; BIOXE | Fig. III.2.3 p106 | 6 |
| 🔹10 | 🟩 DATA CYCLE | both | microprogram | Test: data cycle completed? NO -> WAIT | DATA CYCLE COMPLETED ?; NO; WAIT | Fig. III.2.3 p106 | - |
| 🔹11 | 🟩 DATA CYCLE | input | bus -> BHL | Input only: BINPUT in from the interface. = III.2.7 step 15 | -OUTPUT OR INPUT HAND SHAKE; BINPUT | Fig. III.2.3 p106 | 15 |
| 🔹12 | 🟩 DATA CYCLE | input | BHL -> bus | Input only: BINACK out. = III.2.7 step 16 | BINACK | Fig. III.2.3 p106 | 16 |
| 🔹13 | 🟩 DATA CYCLE | both | bus -> BHL | BDRY in from the interface. = III.2.7 steps 10/18 | BDRY | Fig. III.2.3 p106 | 10/18 |
| 🔹14 | 🟧 DATA CYCLE COMPLETED | both | BHL -> microprogram | Data cycle completed: RELEASE WAIT into the decision; YES. BD is caught in the data buffer (BD 0-23 -> DDR (sic) -> IDB at the bottom). = III.2.7 steps 11/19 | - DATA CYCLE COMPLETED; RELEASE WAIT; YES; DDR | Fig. III.2.3 p106 | 11/19 |
| 🔹15 | 🟧 DATA CYCLE COMPLETED | both | microprogram | DBR -> A register. = III.2.7 steps 14/23 | CONTENT OF DBR TO A -REGISTER | Fig. III.2.3 p106; text p105 | 14/23 |
| 🔹16 | 🟧 DATA CYCLE COMPLETED | both | microprogram | Arrow down onto a full-width line: start the next instruction | INITITIATE (sic) NEXT INSTRUCTION | Fig. III.2.3 p106 | - |

- Signal arrows on the right: BAPR, BIOXE and BINACK point out (CPU drives them); BINPUT and BDRY point in. A dashed vertical line separates the BHL box from the bus; its label is "NORD-100 BUS HAND SHAKE SIGNAL".
- The BHL box is split by two lines: START CYCLE (a small box at the top) / ADDRESS CYCLE | -ADDRESS CYCLE COMPLETED / DATA CYCLE | -OUTPUT OR INPUT HAND SHAKE / - DATA CYCLE COMPLETED / CPU BUS HANDSHAKE LOGIC.
- Text p106: the microprogram does one output and one input step every time; the direction is handled "privately" between the BHL and the device.
- The output path has no extra signals in this figure: on output only BIOXE -> BDRY (III.2.4).

## Drawing (redrawn from the scan)

![Fig. III.2.3 redrawn](./p106-fig-III.2.3.flow.svg)

## Activity diagrams

Source (PlantUML): [input](./p106-fig-III.2.3.plantuml-input.puml), [output](./p106-fig-III.2.3.plantuml-output.puml).

![Activity diagram: input](./p106-fig-III.2.3.plantuml-input.svg)

![Activity diagram: output](./p106-fig-III.2.3.plantuml-output.svg)

## What the drawings cannot show exactly like ND

- No timing view here. ND draws BUSRQ, IACT and RELEASE WAIT only as arrows, so their levels would be guesses. The bus timing is on the figure pages p108-fig-III.2.4 (output) and p110-fig-III.2.5 (input).

## Open and inferred points

- OPEN: the figure does not show BAPR going high, nor BIOXE/BINACK going high at the end (see Figs. III.2.4/III.2.5).
- OPEN: the bottom drawing names the buffer "DDR"; everywhere else it is DBR. Read as a misprint of DBR (INFERRED).

## Checked

- Checked against PDF page 106.
- Figure pages named on this page: [Fig. III.2.7](./p113-fig-III.2.7.md), [Fig. III.2.4](./p108-fig-III.2.4.md), [Fig. III.2.5](./p110-fig-III.2.5.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

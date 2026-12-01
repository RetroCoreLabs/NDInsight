# Figure V.5.1 - DMA Controller and BCU and MEMORY Interaction

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 144.
Back to the manual: [page 144](../ND-06.016.01_NORD-100_Input_Output_System.md#page-144)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A flowchart with handshakes between three units: SVG, table, PlantUML and WaveDrom. Three paths after the decisions: read (BINPUT ? NO), write (BINPUT ? YES), and not granted (DMA REQ. AT BMEM NO). One PlantUML diagram and one waveform per path. Note: the OCR heads page 144 'DMA Controller ...' - the figure is on PDF page 144, the text on 143.

## The original

![Scan of Fig. V.5.1](./p144-fig-V.5.1.scan.png)

## Phases

- **ALLOCATION PROCEDURE**: BREQ, DMA ALLOCATED, BMEM, START SEARCH, INGRANT (text p139: 'allocation request and acknowledge')
- **ADDRESS CYCLE**: MEMORY ADDR. TO BD, ADDRESS VALID = BAPR (text p141)
- **DATA CYCLE**: BDAP, data, BDRY (text p141)

Fig. V.5.1 names no phase; the names are ND's words from the chapter text (p139, p141). Allocation ends with the decision DMA REQ. AT BMEM (step 9); the data cycle starts at the decision BINPUT ? in the DMA controller (step 13).

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION PROCEDURE; 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟪 ALLOCATION PROCEDURE | all | DMA controller | SELECT READ/WRITE picks DATA NEEDED FROM MEMORY or DATA AVAILABLE TO MEMORY (selector box with a triangle) | SELECT READ/WRIT E (sic spacing); DATA NEEDED FROM MEMORY; DATA AVAILABLE TO MEMORY | Fig. V.5.1 p144 |
| 🔹2 | 🟪 ALLOCATION PROCEDURE | all | DMA controller -> CPU | Selector output (junction dot) drives BREQ to the CPU module (double arrowheads at the frame and at the box) | BREQ | Fig. V.5.1 p144; p135 |
| 🔹3 | 🟪 ALLOCATION PROCEDURE | all | DMA controller | The same output sets DMA REQUEST STATUS (arrow from the junction) | DMA REQUEST STATUS | Fig. V.5.1 p144 |
| 🔹4 | 🟪 ALLOCATION PROCEDURE | all | CPU module | PRIORITY ARBITER (3-D, inside a dashed frame) takes BREQ | PRIORITY ARBITER | Fig. V.5.1 p144 |
| 🔹5 | 🟪 ALLOCATION PROCEDURE | all | CPU module | DMA ALLOCATED -> junction (diamond dot) -> START CYCLE TIMER (3-D); the timer has an input arrow BDRYRESET TIMER (sic) | DMA ALLOCATED; START CYCLE TIMER; BDRYRESET TIMER | Fig. V.5.1 p144 |
| 🔹6 | 🟪 ALLOCATION PROCEDURE | all | CPU module -> DMA, memory | BMEM out: to DMA REQUEST STATUS (freeze) and, by a tap with a junction dot, down to START MEMORY CYCLE | BMEM | Fig. V.5.1 p144; p140 |
| 🔹7 | 🟪 ALLOCATION PROCEDURE | all | CPU module | DELAY ~ 100 ns (ellipse) -> START SEARCH (3-D); its line hops over the BMEM tap into the dashed chain box INGRANT/OUTRANT (sic) | DELAY = 100 ns; START SEARCH; INGRANT OUTRANT (sic) | Fig. V.5.1 p144 |
| 🔹8 | 🟪 ALLOCATION PROCEDURE | all | DMA controller | DMA REQUEST STATUS -> dashed arrow -> dashed box WAIT FOR INGRANT -> diamond; INGRANT comes in from the chain (sloped arrow into the diamond) | WAIT FOR INGRANT; INGRANT | Fig. V.5.1 p144 |
| 🔹9 | 🟪 ALLOCATION PROCEDURE | all | DMA controller | Was there a DMA request at BMEM? | DMA REQ. AT BMEM | Fig. V.5.1 p144; p140 |
| 🔹10 | 🟪 ALLOCATION PROCEDURE | not granted | DMA controller | NO: connect INGRANT to OUTGRANT (pass the grant on) | NO; CONNECT INGRANT TO OUTGRANT | Fig. V.5.1 p144 |
| 🔹11 | 🟨 ADDRESS CYCLE | read, write | DMA controller -> memory | YES - START DMA TRANSFER: MEMORY ADDR. TO BD; from a junction on that line TRANSF. DIRECTION goes to memory (read as BINPUT, INFERRED, see OPEN) | YES - START DMA TRANSFER; MEMORY ADDR. TO BD; TRANSF. DIRECTION; BINPUT | Fig. V.5.1 p144 |
| 🔹12 | 🟨 ADDRESS CYCLE | read, write | DMA controller -> memory | ADDRESS VALID (3-D) -> BAPR to memory; memory: BMEM, BINPUT, BAPR into START MEMORY CYCLE (3-D) | ADDRESS VALID; BAPR; START MEMORY CYCLE | Fig. V.5.1 p144 |
| 🔹13 | 🟩 DATA CYCLE | read, write | DMA controller | Decision BINPUT ? (after MEMORY ADDR. TO BD) | BINPUT ? | Fig. V.5.1 p144 |
| 🔹14 | 🟩 DATA CYCLE | read | DMA controller -> memory | NO (read): BD FREE FOR DATA -> joins the BDAP line to memory | NO; BD FREE FOR DATA; BDAP | Fig. V.5.1 p144; p140 |
| 🔹15 | 🟩 DATA CYCLE | write | DMA controller -> memory | YES (write): DATA TO BD -> DATA VALID ON BD -> joins the BDAP line to memory | YES; DATA TO BD; DATA VALID ON BD; BDAP | Fig. V.5.1 p144; p141 |
| 🔹16 | 🟩 DATA CYCLE | read, write | memory | Memory decision BINPUT ? | BINPUT ? | Fig. V.5.1 p144 |
| 🔹17 | 🟩 DATA CYCLE | read | memory | NO (read): dashed WAIT BDAP -> ENABLE DATA TO BP (sic, BD) (BDAP arrow in) -> DATA VALID -> BDRY line | NO; WAIT BDAP; ENABLE DATA TO BP; DATA VALID | Fig. V.5.1 p144 |
| 🔹18 | 🟩 DATA CYCLE | write | memory | YES (write): dashed WAIT BDAP -> STROBE DATA TO MEM (dashed BDAP arrow in) -> DATA ACCEPTED -> BDRY line | YES; WAIT BDAP; STROBE DATA TO MEM; BDAP; DATA ACCEPTED | Fig. V.5.1 p144; p141 |
| 🔹19 | 🟩 DATA CYCLE | read | DMA controller | BDRY -> STROBE DATA TO INTERF. (also a dashed arrow from the BDAP junction above it) | BDRY; STROBE DATA TO INTERF. | Fig. V.5.1 p144; p140 |
| 🔹20 | 🟩 DATA CYCLE | write | DMA controller | BDRY -> REMOVE DATA FROM BD (also a dashed arrow from the BDAP junction above it) | BDRY; REMOVE DATA FROM BD | Fig. V.5.1 p144 |
| 🔹21 | 🟩 DATA CYCLE | read, write | bus -> CPU | BDRY junction, arrow up: TO CPU - TRANSFER COMPLETTED (sic) | TO CPU - TRANSFER COMPLETTED | Fig. V.5.1 p144; p143 |
| 🔹22 | 🟩 DATA CYCLE | read, write | registers on BD 0-23 | BD 0-23 double line: DATA ARRAY (double-headed hollow arrow), ADDRESS LOGIC (hollow up from BD), MEM.ADDRESS (hollow down onto BD), DATA IN (hollow down onto BD), DATA OUT (hollow up from BD) | BD 0-23; DATA ARRAY; ADDRESS LOGIC; MEM.ADDRESS; DATA IN; DATA OUT | Fig. V.5.1 p144 |

## Drawing (redrawn from the scan)

![Fig. V.5.1 redrawn](./p144-fig-V.5.1.flow.svg)

## Activity diagrams

Source (PlantUML): [notgranted](./p144-fig-V.5.1.plantuml-notgranted.puml), [read](./p144-fig-V.5.1.plantuml-read.puml), [write](./p144-fig-V.5.1.plantuml-write.puml).

![Activity diagram: notgranted](./p144-fig-V.5.1.plantuml-notgranted.svg)

![Activity diagram: read](./p144-fig-V.5.1.plantuml-read.svg)

![Activity diagram: write](./p144-fig-V.5.1.plantuml-write.svg)

## Timing

Source (WaveDrom JSON): [notgranted](./p144-fig-V.5.1.wavedrom-notgranted.json), [read](./p144-fig-V.5.1.wavedrom-read.json), [write](./p144-fig-V.5.1.wavedrom-write.json).

![Timing: notgranted](./p144-fig-V.5.1.wavedrom-notgranted.svg)

![Timing: read](./p144-fig-V.5.1.wavedrom-read.svg)

![Timing: write](./p144-fig-V.5.1.wavedrom-write.svg)

## What the drawings cannot show exactly like ND



## Open and inferred points

- The line labelled BINPUT in the bus lane: the label sits above the BMEM tap line, while the line below it comes from TRANSF. DIRECTION. We read BINPUT = TRANSF. DIRECTION (INFERRED, it matches the text p140-141).
- The START CYCLE TIMER input is printed 'BDRYRESET TIMER'; INFERRED 'BDRY RESET TIMER' (BDRY resets the 8 us timer). No line is drawn from the BDRY line to it.
- 'ENABLE DATA TO BP' is printed; INFERRED BD.
- Where DMA REQUEST STATUS is set or cleared beyond these arrows is not drawn.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| areas: DMA CONTROLLERS (stacked frames), IN CPU MODULE, IN MEMORY MODULE (open frames), bus lane between | yes | lanes | row names |
| dashed frame around PRIORITY ARBITER | yes | as text | n/a |
| 3-D boxes: PRIORITY ARBITER, START CYCLE TIMER, START SEARCH, START MEMORY CYCLE, ENABLE DATA TO BP, STROBE DATA TO MEM, DATA ARRAY, ADDRESS LOGIC, selector, DMA REQUEST STATUS, CONNECT INGRANT TO OUTGRANT, MEMORY ADDR. TO BD, ADDRESS VALID, DATA TO BD, MEM.ADDRESS, DATA IN, DATA OUT | yes | yes | n/a |
| plain boxes: STROBE DATA TO INTERF., REMOVE DATA FROM BD | yes | yes | n/a |
| dashed boxes: INGRANT/OUTRANT, WAIT FOR INGRANT, WAIT BDAP x2 | yes | as text '(dashed)' | n/a |
| ellipse DELAY ~ 100 ns | yes | yes | yes (~100 ns) |
| diamonds: DMA REQ. AT BMEM, BINPUT ? (DMA), BINPUT ? (memory) with YES/NO labels | yes | yes | n/a |
| bus lines with names and arrowheads (double at frames): BREQ, BMEM, INGRANT, BINPUT, BAPR, BDAP, BDRY | yes | yes | yes |
| junction dots: selector out, DMA ALLOCATED (diamond dot), BMEM tap, YES line, BDAP joins, BDRY | yes | as text | n/a |
| hop of START SEARCH line over the BMEM tap | yes | n/a | n/a |
| dashed arrows: status -> WAIT FOR INGRANT, BDAP -> STROBE DATA TO MEM, BDAP joins -> STROBE DATA TO INTERF. and REMOVE DATA FROM BD | yes | as text | n/a |
| BDRYRESET TIMER arrow; TO CPU - TRANSFER COMPLETTED arrow | yes | yes | yes |
| BD 0-23 double line with five register arrows (hollow; DATA ARRAY double-headed) | yes | as text | BD row |
| three paths: read, write, not granted | yes | one diagram each | one waveform each |

## Checked

- Checked against PDF page 144 (scan rendered at 300-500 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

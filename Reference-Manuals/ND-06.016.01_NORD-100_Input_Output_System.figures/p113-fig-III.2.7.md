# Figure III.2.7 - CPU bus handshake logic and I/O interface bus control logic

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 113 (printed III-2-13).
Back to the manual: [page 113](../ND-06.016.01_NORD-100_Input_Output_System.md#page-113)

How to read this page: the step table is the authority for what happens. The drawings show the
same steps, and every number (blue pill, `[n]`) is a row of the table. The colours mark the three
phases: yellow = ADDRESS CYCLE, green = DATA CYCLE, orange = DATA CYCLE COMPLETED.

## The original

![Scan of Fig. III.2.7](./p113-fig-III.2.7.scan.png)

## Phases (ND's captions on Figs. III.2.4 and III.2.5)

- **ADDRESS CYCLE**: output DEV. ADDR. -> IDB -> WDA -> BD; input DEV. ADDR. -> IDB -> WDA -> BD
- **DATA CYCLE**: output A -> IDB -> WDA -> BD; input A -> IDB -> WDA -> BD; ACCESSED REGISTER IS INPUT; BD-LINES ARE FREE FOR DATA
- **DATA CYCLE COMPLETED**: output WDA -> DBR -> A; input INPUT DATA -> DBR -> A

The address cycle ends when BAPR~ goes high (p108). Where DATA CYCLE COMPLETED starts is our reading: ND's caption gives only its path (WDA or INPUT DATA -> DBR -> A); DBR is loaded on the leading edge of BDRY~ (steps 11 and 19), so the phase starts there.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE; 🟧 DATA CYCLE COMPLETED. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟨 ADDRESS CYCLE | both | CPU | Device register address onto BD0-23 (DEV. ADDR. -> IDB -> WDA -> BD) | IOX/IOXT DEVICE REGISTER ADDRESS; DEV. ADDR. ON BD (16) | Fig. III.2.7 p113; Fig. III.2.4 p108 |
| 🔹2 | 🟨 ADDRESS CYCLE | both | CPU | BAPR~ low. Every interface latches BD into its device register address buffer on this leading edge | ADDRESS VALID ON BD; BAPR; DEV. REG. ADDR. BUFFER | Fig. III.2.7 p113; p114 |
| 🔹3 | 🟨 ADDRESS CYCLE | both | CPU | Address held about 50 ns after BAPR~ falls, then BAPR~ high (address cycle over) | - (not drawn in III.2.7) | Fig. III.2.4 p108 |
| 🔹4 | 🟩 DATA CYCLE | both | interface | Waits for BIOXE~ (dashed box = a wait; dashed arrow from the buffer) | WAIT FOR BIOXE | Fig. III.2.7 p113 |
| 🔹5 | 🟩 DATA CYCLE | both | CPU | A register onto BD0-23 (A -> IDB -> WDA -> BD); the CPU does not know the direction yet | - DATA VALID ON BD | Fig. III.2.7 p113; p108 |
| 🔹6 | 🟩 DATA CYCLE | both | CPU | BIOXE~ low = start compare on every interface | - START COMPARE; BIOXE | Fig. III.2.7 p113 |
| 🔹7 | 🟩 DATA CYCLE | not addressed | interface | Device number not equal: this interface does nothing | DEVICE EQUAL? NO -> DO NOTHING | Fig. III.2.7 p113 |
| 🔹8 | 🟩 DATA CYCLE | both | interface | Device equal: start IOX cycle, decode the register number (3-to-8 decoder), input or output register? | YES - START IOX CYCLE; DECODE/SELECT DEVICE REGISTER; INPUT REGISTER? | Fig. III.2.7 p113; p116 |
| 🔹9 | 🟩 DATA CYCLE | output | interface | BD (A register) clocked into the selected output register (dashed select line) | BD TO OUTPUT REG.; SELECTED OUTPUT REG.; DATA ON BD (16) | Fig. III.2.7 p113; p108 |
| 🔹10 | 🟩 DATA CYCLE | output | interface | BDRY~ low = data accepted | DATA ACCEPTED; BDRY | Fig. III.2.7 p113 |
| 🔹11 | 🟧 DATA CYCLE COMPLETED | output | CPU | Leading edge of BDRY~ strobes BD (still A) into DBR (WDA -> DBR) | TRANSFER COMPLETED | p109 |
| 🔹12 | 🟧 DATA CYCLE COMPLETED | output | CPU | BIOXE~ high, A taken off BD | RELEASE BUS | Fig. III.2.7 p113; Fig. III.2.4 p108 |
| 🔹13 | 🟧 DATA CYCLE COMPLETED | output | interface | BDRY~ high (answer to BIOXE~ high); bus released | - (not drawn in III.2.7) | Fig. III.2.4 p108 |
| 🔹14 | 🟧 DATA CYCLE COMPLETED | output | CPU | Microprogram DBR -> A, so A is unchanged | A-REGISTER | p109 |
| 🔹15 | 🟩 DATA CYCLE | input | interface | BINPUT~ low = I want to drive BD; then waits for BINACK~ | BINPUT; WAIT FOR BINACK | Fig. III.2.7 p113; Fig. III.2.5 p110 |
| 🔹16 | 🟩 DATA CYCLE | input | CPU | Stops driving A (closes WDA), then BINACK~ low = BD free | BINPUT ACKNOWLEDGE; BINACK | Fig. III.2.7 p113; p109 |
| 🔹17 | 🟩 DATA CYCLE | input | interface | Selected input register onto BD0-23 (dashed select line) | INPUT REG. TO BD; SELECTED INPUT REG.; DATA ON BD (16) | Fig. III.2.7 p113; p116 |
| 🔹18 | 🟩 DATA CYCLE | input | interface | BDRY~ low = input data valid | DATA VALID; BDRY | Fig. III.2.7 p113; Fig. III.2.5 p110 |
| 🔹19 | 🟧 DATA CYCLE COMPLETED | input | CPU | Leading edge of BDRY~ strobes BD (input data) into DBR | TRANSFER COMPLETED; DATA ON BD -> A-REGISTER | p110 |
| 🔹20 | 🟧 DATA CYCLE COMPLETED | input | CPU | BIOXE~ high and BINACK~ high | RELEASE BUS | Fig. III.2.7 p113; Fig. III.2.5 p110 |
| 🔹21 | 🟧 DATA CYCLE COMPLETED | input | interface | BINPUT~ high (answer to BIOXE~ high), input data off BD | - (not drawn in III.2.7) | Fig. III.2.5 p110 |
| 🔹22 | 🟧 DATA CYCLE COMPLETED | input | interface | BDRY~ high; bus released. INFERRED: answer to BINACK~ high (3207 card: BIOXE~ high ends it first) | - (not drawn in III.2.7) | Fig. III.2.5 p110 (INFERRED); 3207 |
| 🔹23 | 🟧 DATA CYCLE COMPLETED | input | CPU | Microprogram DBR -> A | A-REGISTER | p110 |

Phases (ND captions, Figs. III.2.4/III.2.5): ADDRESS CYCLE = output: DEV. ADDR. -> IDB -> WDA -> BD / input: DEV. ADDR. -> IDB -> WDA -> BD; DATA CYCLE = output: A -> IDB -> WDA -> BD / input: A -> IDB -> WDA -> BD; ACCESSED REGISTER IS INPUT; BD-LINES ARE FREE FOR DATA; DATA CYCLE COMPLETED = output: WDA -> DBR -> A / input: INPUT DATA -> DBR -> A

The address cycle ends when BAPR~ goes high (p108). Where DATA CYCLE COMPLETED starts is our reading: ND's caption gives only its path (WDA or INPUT DATA -> DBR -> A); DBR is loaded on the leading edge of BDRY~ (steps 11 and 19), so the phase starts there.

Note: Any cycle longer than 8 us is aborted by the bus cycle timer and the bus released (chapter text, ND-100-BUS-CYCLES.md section 3). Fig. III.2.7 does not show it.

## Flowchart (redrawn from the scan)

![Fig. III.2.7 redrawn](./p113-fig-III.2.7.flow.svg)

## Activity diagrams, one per path

Source: [output](./p113-fig-III.2.7.plantuml-output.puml), [input](./p113-fig-III.2.7.plantuml-input.puml) (PlantUML).
The "device not equal: DO NOTHING" branch is in both.

![Output path](./p113-fig-III.2.7.plantuml-output.svg)

![Input path](./p113-fig-III.2.7.plantuml-input.svg)

## Timing, one per path

Source: WaveDrom JSON for [output](./p113-fig-III.2.7.wavedrom-output.json), [input](./p113-fig-III.2.7.wavedrom-input.json),
[not addressed](./p113-fig-III.2.7.wavedrom-none.json). Not to scale.

![Output timing](./p113-fig-III.2.7.wavedrom-output.svg)

![Input timing](./p113-fig-III.2.7.wavedrom-input.svg)

![Not addressed](./p113-fig-III.2.7.wavedrom-none.svg)

## What the drawings cannot show exactly like ND

- PlantUML has no dashed box. The two wait boxes say "dashed box" in their text.
- In ND's figure, BINPUT goes to the CPU and to WAIT FOR BINACK at the same moment; PlantUML
  draws one after the other.
- WaveDrom has no hollow data-path arrow. The data paths are written in the labels.

## Checked

- Checked against PDF page 113 (400 dpi), box by box, 2026-12-01.
- Facts not drawn in Fig. III.2.7 come from Figs. III.2.4 and III.2.5 and pages 108-116; see the
  Source column of the step table.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

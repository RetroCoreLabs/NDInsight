# Figure III.2.9 - Device Identification Logic on a Single Device I/O Interface (DMA Controllers)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 117.
Back to the manual: [page 117](../ND-06.016.01_NORD-100_Input_Output_System.md#page-117)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG, element/connection table. Block diagram: no PlantUML/WaveDrom.

## The original

![Scan of Fig. III.2.9](./p117-fig-III.2.9.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Source |
|---|---|---|---|---|
| 1 | hatched bus | NORD-100 BUS; DEV. REG. ADDR. (hexagon data box at the left end) | Bus across the top with three hatched taps down to the interfaces | p117 |
| 2 | frames (stacked) | #3; #2; IN INTERFACE #1 | Three interface outlines, #1 in front | p117 |
| 3 | 3-D box | ADDRESS / DATA TRANCEIVER (sic) | Fed by the hatched tap from the bus | p117 |
| 4 | hatched bus | INTERNAL DEVICE ADDRESS/DATA BUS | Down from the transceiver; a branch right ends in a break mark | p117 |
| 5 | hatched branch + hollow head | 11-15 | Bits 11-15 left into ALL ZERO DETECT | p117 |
| 6 | 3-D box | ALL ZERO DETECT | Output: thin arrow down into the OK field | p117 |
| 7 | hatched bus + hollow head | 10 ...... 0 | Bits 10..0 down into the address register | p117 |
| 8 | 3-D register | OK | DEVICE REG. ADDRESS / DEVICE NUMBER | REG. NO. (dashed line between the top and bottom rows) | Latch for the address | p117 |
| 9 | thin arrow | BAPR. | From the right into the register (latch strobe) | p117 |
| 10 | thin arrow | OK | Down out of the OK field, labelled OK | p117 |
| 11 | hatched bus + hollow head | - | REG. NO. -> REGISTER NUMBER DECODER | p117 |
| 12 | 3-D box | REGISTER NUMBER DECODER | Outputs: four arrows, dots, one arrow; brace: CLOCK/ENABLE SIGNAL TO SELECTED REGISTER | p117 |
| 13 | hatched bus + hollow head | IOX DEV. NO. | DEVICE NUMBER -> COMPARE box | p117 |
| 14 | 3-D box | THUMBWH. FOR DEV. NO. SELECTION | Curved mark on its left side (the wheel). Hollow arrow PROM ADDR. to the PROM | p117 |
| 15 | 3-D box | DEVICE NUMBER PROM | Hollow arrow INTERF. DEV.NO. into the compare box | p117 |
| 16 | 3-D box | COMPARE FOR EQUAL DEVICE NUMBER | Three inputs: IOX DEV. NO., INTERF. DEV.NO., ENABLE COMPARE (from below) | p117 |
| 17 | gate | AND (box with a triangle) | Inputs OK and BIOXE (thin arrows); output ENABLE COMPARE up into the compare box | p117 |
| 18 | thin arrow + dot | DEVICE EQUAL - ENABLE DECODING OF REG. NO. | Compare output right (arrow); from a junction dot a line goes up and left, arrow up into the decoder | p117 |

- The AND gate is drawn as a 3-D box holding a triangle, with "AND" written below. Drawn the same way here.

## Drawing (redrawn from the scan)

![Fig. III.2.9 redrawn](./p117-fig-III.2.9.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG, element/connection table. Block diagram: no PlantUML/WaveDrom.

## Open and inferred points

- INFERRED: the hatched buses are multi-line paths (ND prints no line counts here).

## Checked

- Checked against PDF page 117.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

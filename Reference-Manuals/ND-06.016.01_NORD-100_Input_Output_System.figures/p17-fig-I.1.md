# Figure I.1 - Fundamental Elements of the I/O System

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 17.
Back to the manual: [page 17](../ND-06.016.01_NORD-100_Input_Output_System.md#page-17)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG + element table. A block picture of software and hardware parts: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.1](./p17-fig-I.1.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | box | PROCESS (user program) | The user's program | solid box, three lines of text | Fig. I.1 p17 |
| 🔹2 | box | SINTRAN III OP. SYSTEM | The operating system | solid box, four lines; the mark after OP is a dot or a comma on the scan - we write OP. (INFERRED) | p17 |
| 🔹3 | connection | - | PROCESS <-> SINTRAN | short horizontal line, filled arrowhead at both ends | p17 |
| 🔹4 | ring (12 cells) | DEVICE DATA BUFFER | The buffer where data between operating system and I/O system is kept | two circles with 12 spokes between them; label to the right | p17; text p18 'device data buffer' |
| 🔹5 | box | DEVICE DRIVER | The program that drives a device | solid box, taller than the others | p17; text p18 |
| 🔹6 | connection | - | SINTRAN <-> DEVICE DATA BUFFER | slanted line, arrowheads at both ends | p17 |
| 🔹7 | connection | - | DEVICE DATA BUFFER <-> DEVICE DRIVER | slanted line, arrowheads at both ends | p17 |
| 🔹8 | box (top part) | DEVICE DATA FIELD | The table entry that defines one device | plain box; a short leader line from its torn lower edge to the label | p17; text p18 |
| 🔹9 | box (lower part) | DEVICE REFERENCE TABLES (DATA FIELDS) | The tables that hold the data fields | second box under a wavy torn edge; leader to label | p17 |
| 🔹10 | connection | - | SINTRAN <-> DEVICE DATA FIELD | slanted line, arrowheads at both ends | p17 |
| 🔹11 | connection | - | DEVICE DATA FIELD <-> DEVICE DRIVER | slanted line, arrowheads at both ends | p17 |
| 🔹12 | border line | SOFTWARE \| HARDWARE | Split between software (left) and hardware (right) | dashed vertical line, top to bottom; the words SOFTWARE and HARDWARE under it on each side | p17 |
| 🔹13 | box | DEVICE CONTROL- LER | The hardware I/O interface | solid box; word split with a dash over two lines | p17; text p18 |
| 🔹14 | connection | - | DEVICE DRIVER <-> DEVICE CONTROLLER | horizontal line across the dashed border, arrowheads at both ends | p17 |
| 🔹15 | circle | External Device (OPEN: a smudge after 'External') | The external peripheral | circle, mixed-case text | p17 |
| 🔹16 | connection | - | DEVICE CONTROLLER <-> External Device | short line, arrowheads at both ends | p17 |

## Drawing (redrawn from the scan)

![Fig. I.1 redrawn](./p17-fig-I.1.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view and no flow: the figure has no order of events.
- The ring's 12 cells are drawn evenly; ND's ring is hand-drawn.

## Open points

- The character after 'External' in the device circle is a smudge on the scan (looks like '\.'); we write 'External'. OPEN.
- 'OP.' or 'OP,' in the SINTRAN box: the mark is not clear. INFERRED 'OP.'.

## Checked

- Checked against PDF page 17 (rendered at 400 dpi, element by element).

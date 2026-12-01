# Figure I.3.3 - DMA Transfer Illustration (Disk)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 62 (printed I-3-32).
Back to the manual: [page 62](../ND-06.016.01_NORD-100_Input_Output_System.md#page-62)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. A block picture of one moment during the DMA transfer: no order of steps and no bus signals, so no PlantUML and no WaveDrom. ND numbers it I.3.3 a second time (the first Fig. I.3.3 is on page 39).

## The original

![Scan of Fig. I.3.3](./p62-fig-I.3.3.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | column title | EXTERNAL | Left column | text | Fig. I.3.3 p62 |
| 🔹2 | column title | IN DMA CONTROLLER | Middle column | text | Fig. I.3.3 p62 |
| 🔹3 | column title | IN COMPUTER MEMORY | Right column | text | Fig. I.3.3 p62 |
| 🔹4 | dividers | - | Two dashed vertical lines between the columns (no frame) | dashed | Fig. I.3.3 p62 |
| 🔹5 | note | MEMORY ADDRESS IS INCREASED BY ONE WHEN A WORD HAS BEEN EXCHANGED | Rule for the address register | text above the register | Fig. I.3.3 p62 |
| 🔹6 | small arrow | +1 | Increment into MEMORY ADDRESS | short thin arrow down at the right end | Fig. I.3.3 p62 |
| 🔹7 | register | MEMORY ADDRESS | Memory address register | 3-D bar | Fig. I.3.3 p62 |
| 🔹8 | curved arrow | ADDRESS | From MEMORY ADDRESS across the divider to the memory area | thin curve, filled head at memory | Fig. I.3.3 p62 |
| 🔹9 | register | FIFO DATA BUFFER | Data buffer in the controller | 3-D box | Fig. I.3.3 p62 |
| 🔹10 | disk | DISK | The disk | cylinder with sector lines | Fig. I.3.3 p62 |
| 🔹11 | double arrow | DATA | Data between disk and FIFO, both ways | thin line, filled heads at both ends | Fig. I.3.3 p62 |
| 🔹12 | double arrow | DATA DIRECT TO MEMORY | Data between FIFO and memory, both ways, without the CPU | thin line, filled heads at both ends | Fig. I.3.3 p62 |
| 🔹13 | small arrow | -1 | Decrement into NO. OF WORDS (printed '--1') | short thin arrow down | Fig. I.3.3 p62 |
| 🔹14 | register | NO: OF WORDS | Word counter (colon as printed) | 3-D bar | Fig. I.3.3 p62 |
| 🔹15 | note | NO. OF WORDS TO EXCHANGE IS DECREASED BY ONE WHEN ONE WORD HAS BEEN EXCHANGED | Rule for the word counter | text below | Fig. I.3.3 p62 |
| 🔹16 | memory | - | Memory column, torn top and bottom | wavy ends | Fig. I.3.3 p62 |
| 🔹17 | memory area | MEMORY AREA TO BE EXCHANGED | The buffer in memory | band with slanted top face | Fig. I.3.3 p62 |

## Drawing (redrawn from the scan)

![Fig. I.3.3 redrawn](./p62-fig-I.3.3.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. A block picture of one moment during the DMA transfer: no order of steps and no bus signals, so no PlantUML and no WaveDrom. ND numbers it I.3.3 a second time (the first Fig. I.3.3 is on page 39).
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- The minus sign at the word counter is printed as two dashes ('--1'); read as -1.

## Checked

- Checked against PDF page 62 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

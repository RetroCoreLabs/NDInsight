# Figure I.3.2 - DMA Initialization Illustration (Disk)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 61 (printed I-3-31).
Back to the manual: [page 61](../ND-06.016.01_NORD-100_Input_Output_System.md#page-61)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. A block picture of the registers a program loads before a DMA transfer: the figure shows no order of steps and no bus signals, so no PlantUML and no WaveDrom. ND numbers it I.3.2 a second time (the first Fig. I.3.2 is on page 37).

## The original

![Scan of Fig. I.3.2](./p61-fig-I.3.2.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | column title | EXTERNAL | Left column: the disk | text | Fig. I.3.2 p61 |
| 🔹2 | column title | IN DMA CONTROLLER | Middle column: the controller's registers | text | Fig. I.3.2 p61 |
| 🔹3 | column title | IN COMPUTER MEMORY | Right column: main memory | text | Fig. I.3.2 p61 |
| 🔹4 | frame | - | Dashed lines left, bottom and right around the controller column (no top line) | dashed | Fig. I.3.2 p61 |
| 🔹5 | data arrow | IOX MAR | IOX loads the memory address register | hollow double-line arrow down | Fig. I.3.2 p61 |
| 🔹6 | register | MEMORY ADDRESS | Memory address register | 3-D bar, widest of the four | Fig. I.3.2 p61 |
| 🔹7 | data arrow | IOX BAR | IOX loads the block (disk) address register | hollow arrow down | Fig. I.3.2 p61 |
| 🔹8 | register | DISK ADDRESS | Disk address register | 3-D bar | Fig. I.3.2 p61 |
| 🔹9 | data arrow | IOX WC | IOX loads the word count | hollow arrow down | Fig. I.3.2 p61 |
| 🔹10 | register | NO. OF WORDS | Word counter | 3-D bar | Fig. I.3.2 p61 |
| 🔹11 | data arrow | IOX CR | IOX loads the control register | hollow arrow down | Fig. I.3.2 p61 |
| 🔹12 | register | CONTROL REGISTER | Control register | 3-D bar | Fig. I.3.2 p61 |
| 🔹13 | brace + data arrow | MODE OF OPERATION - READ - WRITE | Left group of control register bits: read or write | brace under the bar, long hollow arrow | Fig. I.3.2 p61 |
| 🔹14 | brace + data arrow | SELECT UNIT IN DISK SYSTEM | Middle group of bits: which disk unit | brace, short hollow arrow | Fig. I.3.2 p61 |
| 🔹15 | line + arrow | START TRANSF. | One control bit (dot on the bar) starts the transfer | thin line down then right, filled arrowhead | Fig. I.3.2 p61 |
| 🔹16 | disk | DISK | The disk, with a sector marked on its top | cylinder, inner ring, two radius lines | Fig. I.3.2 p61 |
| 🔹17 | curved arrow | - | From DISK ADDRESS to the marked place on the disk | thin curve, filled arrowhead at the disk | Fig. I.3.2 p61 |
| 🔹18 | memory | - | Memory column with torn top and bottom | wavy ends | Fig. I.3.2 p61 |
| 🔹19 | memory area | MEMORY AREA TO BE EXCHANGED | The buffer in memory | band in the column, top face drawn slanted | Fig. I.3.2 p61 |
| 🔹20 | curved arrow | - | From the right end of MEMORY ADDRESS to the top of the memory area | thin curve, filled arrowhead | Fig. I.3.2 p61 |

## Drawing (redrawn from the scan)

![Fig. I.3.2 redrawn](./p61-fig-I.3.2.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. A block picture of the registers a program loads before a DMA transfer: the figure shows no order of steps and no bus signals, so no PlantUML and no WaveDrom. ND numbers it I.3.2 a second time (the first Fig. I.3.2 is on page 37).
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- Which control register bits form MODE OF OPERATION, SELECT UNIT and START TRANSF. is not shown (only braces and a dot).

## Checked

- Checked against PDF page 61 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

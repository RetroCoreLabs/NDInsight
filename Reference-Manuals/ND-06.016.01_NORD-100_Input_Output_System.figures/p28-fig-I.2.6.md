# Figure I.2.6 - NORD-100 Single Processor System

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 28.
Back to the manual: [page 28](../ND-06.016.01_NORD-100_Input_Output_System.md#page-28)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG + element table. A block picture of one system: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.6](./p28-fig-I.2.6.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | bus | NORD-100 BUS | The common bus | two long vertical lines on the left, name above | Fig. I.2.6 p28 |
| 🔹2 | arrows inside bus | - | Traffic both ways along the bus | four short vertical arrows between the bus lines, filled heads at both ends | p28 |
| 🔹3 | dashed box | WCS | Writeable control store, an option on the CPU | dashed open box sitting on top of the CPU | p28 |
| 🔹4 | note | OPTION! WRITEABLE CONTROL STORE | Says WCS is an option | text to the right; the mark after OPTION looks like '!' on the scan, probably ':' (OPEN) | p28 |
| 🔹5 | module (3-D) | CPU . RTC . TTY | CPU with real-time clock and console (TTY) interface | 3-D box, items under 'CPU' with leading dots; double arrow to the bus | p28 |
| 🔹6 | terminal shape | CONSOLE TERMINAL | Console terminal | wedge-shaped box (top edge slants) | p28 |
| 🔹7 | connection | - | CPU <-> CONSOLE TERMINAL | horizontal line, arrowheads at both ends | p28 |
| 🔹8 | connection | - | CPU -> OPERATOR PANEL | line right then down, ONE arrowhead, into the panel | p28 |
| 🔹9 | box | OPERATOR PANEL | Operator panel | solid box | p28 |
| 🔹10 | dashed box | OPTIONAL DISPLAY | Optional display, under the panel | dashed box joined to the panel | p28 |
| 🔹11 | module (3-D) | MMS / CACHE | Memory management with cache | 3-D box split by a dashed line: MMS above, CACHE below; double arrow to the bus at the dashed line | p28 |
| 🔹12 | connection | - | CPU <-> MMS | short vertical line, arrowheads at both ends | p28 |
| 🔹13 | connection | - | MMS <-> OPTIONAL DISPLAY | short horizontal line, arrowheads at both ends | p28 |
| 🔹14 | module (3-D) | 10M byte DISK CONTROLLER | Disk controller | 3-D box, double arrow to the bus | p28 |
| 🔹15 | drum shape + note | 10Mb / up to 4 10M byte disk units | Disk unit(s) | cylinder with '10Mb' inside, note to the right | p28 |
| 🔹16 | connection | - | disk -> DISK CONTROLLER | slanted line, ONE arrowhead at the controller end | p28 |
| 🔹17 | terminals + note | VDU 1 ... VDU 4 / 4 Visual Display Units | Four display terminals | two terminal drawings with three dots between | p28 |
| 🔹18 | box with circle | Floppy Disk | Floppy disk drive | box with a circle; label to the right | p28 |
| 🔹19 | module (3-D) | DATA ENTRY CONTROLLER | Terminal and floppy controller | 3-D box, double arrow to the bus | p28 |
| 🔹20 | connection | - | DATA ENTRY CONTROLLER <-> VDU 1 | slanted line, arrowheads at both ends | p28 |
| 🔹21 | connection | - | DATA ENTRY CONTROLLER <-> VDU 4 | horizontal line, arrowheads at both ends | p28 |
| 🔹22 | connection | - | DATA ENTRY CONTROLLER <-> Floppy Disk | slanted line, arrowheads at both ends | p28 |
| 🔹23 | stacked boxes | 2 MEMORY MODULES 128Kw | Two memory modules, 128K words | two sheets, one behind the other; double arrow to the bus | p28 |

## Drawing (redrawn from the scan)

![Fig. I.2.6 redrawn](./p28-fig-I.2.6.flow.svg)

## What the drawings cannot show exactly like ND

- No timing, no flow.
- The 3-D module shapes are simplified; the terminal and disk drawings are simple shapes.

## Open points

- 'OPTION!' - the mark after OPTION looks like '!' (probably a ':'). As printed; OPEN.
- In the redraw the memory text is on one line; on the scan it is '2 MEMORY / MODULES' then '128Kw' on three lines. Minor layout difference.

## Checked

- Checked against PDF page 28 (rendered at 400 dpi, element by element).

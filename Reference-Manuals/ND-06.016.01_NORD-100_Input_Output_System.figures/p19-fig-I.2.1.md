# Figure I.2.1 - NORD-100 Bus Structure

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 19.
Back to the manual: [page 19](../ND-06.016.01_NORD-100_Input_Output_System.md#page-19)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG + element table. A block diagram: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.1](./p19-fig-I.2.1.scan.png)

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | bus | NORD-100 BUS | The common bus all modules plug into | two long horizontal lines, name written between them | Fig. I.2.1 p19 |
| 2 | module (3-D slab) | CPU MODULE | The CPU card | solid box, black right side and top face | p19 |
| 3 | dashed area in CPU | POWER FAIL DETEC[T] | Power-fail detect, on the CPU card | dashed lines; the last letter is under the dashed vertical line on the scan: we write DETECT (INFERRED) | p19 |
| 4 | dashed area in CPU | REAL TIME CLOCK | Real-time clock, on the CPU card | dashed lines | p19 |
| 5 | dashed area in CPU | TELETYPE INTERFACE | Console terminal interface, on the CPU card | dashed lines | p19 |
| 6 | dashed area in CPU | AUTOMATIC RESTART | Automatic restart, on the CPU card | dashed lines | p19 |
| 7 | connector | C | Bus connector of each module (four of them: CPU, MMM, device interface, memory) | small box on top edge | p19; p26 'C = NORD-100 bus connection' |
| 8 | connection | - | Each C connector to the bus | thin vertical line, filled arrowhead at both ends (4 times) | p19 |
| 9 | connector | B (CPU) / B (MMM) | Extra connector on CPU right side and on MMM left side | small boxes on the side edges | p19 |
| 10 | connection | - | CPU B <-> MMM B: CPU to memory management/cache, NOT over the bus | thin horizontal line, arrowheads at both ends | p19; text p19 'except CPU, MMS and Cache communication' |
| 11 | module (3-D slab) | MEMORY MANAGEMENT MODULE | The MMS card | solid box, black side and top | p19 |
| 12 | dashed area in MMM | CACHE MEMORY | Cache, on the MMM card | dashed vertical from C down, dashed horizontal to the left edge | p19 |
| 13 | connector | A (CPU) / A (MMM) | Bottom connector of CPU and MMM | small box on bottom edge | p19 |
| 14 | connection | - | CPU A <-> CONSOLE | line down from A, then left; arrowhead into A and arrowhead into CONSOLE | p19 |
| 15 | connection | - | PANEL -> CPU A | line from the PANEL left side, left, then up; one arrowhead, into A | p19 |
| 16 | connection | - | MMM A -> OPTIONAL DISPLAY | line down from A, then left; one arrowhead, into the display's right side | p19 |
| 17 | box (dashed, 3-D) | OPTIONAL DISPLAY | Optional display on top of the panel | dashed outline with dashed top face | p19 |
| 18 | box (3-D) | PANEL (label under the box) | Operator panel | solid box, black right side; label below it | p19 |
| 19 | terminal shape (3-D) | CONSOLE | Console terminal | wedge-shaped terminal drawing, black side | p19 |
| 20 | module (3-D slab) | DEVICE INTERFACE MODULE | An I/O interface card | solid box, black side and top | p19 |
| 21 | connector | C I (OPEN) | Its bus connector | the scan shows 'C' and a short mark after it: '1' or a speck - OPEN | p19 |
| 22 | connector | A / B (device interface) | Two bottom connectors | small boxes | p19 |
| 23 | connection | - | A <-> DEVICES and B <-> DEVICES | two vertical lines, arrowheads at both ends | p19 |
| 24 | box (3-D) | DEVICES | The external devices | solid box, black side and top | p19 |
| 25 | module (3-D slab) | MEMORY MODULE | A memory card | solid box, black side and top | p19 |
| 26 | dashed area in memory | ERROR CHECK & CORREC- TION | ECC logic on the memory card | dashed vertical from C down, dashed horizontal to the right edge | p19 |

## Drawing (redrawn from the scan)

![Fig. I.2.1 redrawn](./p19-fig-I.2.1.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG + element table. A block diagram: no steps, no paths, no timing, so no PlantUML and no WaveDrom.
- The 3-D slabs are drawn as a box with a black side and top, as ND did; the exact slant is not copied.

## Checked

- Checked against PDF page 19 (rendered at 400 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

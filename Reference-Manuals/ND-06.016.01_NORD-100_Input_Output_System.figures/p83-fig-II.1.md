# Figure II.1 - The NORD-100 Bus

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 83.
Back to the manual: [page 83](../ND-06.016.01_NORD-100_Input_Output_System.md#page-83)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG + element table. A block diagram: no PlantUML and no WaveDrom.

## The original

![Scan of Fig. II.1](./p83-fig-II.1.scan.png)

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | bus | NORD-100 BUS | The bus | two horizontal lines, name above | Fig. II.1 p83 |
| 2 | box | NORD-100 CENTRAL PROCESSOR | The CPU | solid box | p83 |
| 3 | box | MEMORY MANAGEMENT CACHE | Memory management and cache | solid box | p83 |
| 4 | connection | - | CPU <-> MEMORY MANAGEMENT CACHE (not over the bus) | thin horizontal line, arrowheads at both ends | p83 |
| 5 | stacked box (3) | I/O DEVICE CONTROLLER | I/O device controllers (several) | three boxes, each further back shifted up-right | p83 |
| 6 | stacked box (3) | MEMORY MODULES 64 Kw/module | Memory modules, 64 K words each | three boxes; '64 Kw/module' in small lower-case | p83 |
| 7 | connection | - | Bus <-> each of the four | thin vertical lines, arrowheads at both ends (4 times) | p83 |

## Drawing (redrawn from the scan)

![Fig. II.1 redrawn](./p83-fig-II.1.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG + element table. A block diagram: no PlantUML and no WaveDrom.
- Nothing left out.

## Checked

- Checked against PDF page 83 (rendered at 400 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

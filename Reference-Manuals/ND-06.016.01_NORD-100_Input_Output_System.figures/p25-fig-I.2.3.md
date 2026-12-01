# Figure I.2.3 - PIO Data Exchange and Bus Usage

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 25.
Back to the manual: [page 25](../ND-06.016.01_NORD-100_Input_Output_System.md#page-25)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG + element table. A block diagram of one data path: no steps or signals in time, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.3](./p25-fig-I.2.3.scan.png)

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | bus | NORD-100 BUS | The bus | two horizontal lines, name above | Fig. I.2.3 p25 |
| 2 | data path (hatched) | - | The PIO data path: CPU A register <-> bus <-> PIO controller | hatched band inside the bus lines from above the CPU to above the PIO controller | p25; text p25 'between the selected I/O device controller (interface) and the CPU A register' |
| 3 | data path arrow (hatched) | - | Hatched path down into the CPU | wide hatched stem with a wide HOLLOW arrowhead pointing down into the CPU box | p25 |
| 4 | data path arrow (hatched) | - | Hatched path down into the PIO controller | wide hatched stem with a wide HOLLOW arrowhead pointing down into the front PIO box | p25 |
| 5 | box | CPU | The CPU | solid box; CPU written at the bottom | p25 |
| 6 | register box in CPU | A REG. | The CPU A register, end of the PIO data path | inner box, heavier border | p25 |
| 7 | box | MMS CACHE | Memory management and cache | solid box | p25 |
| 8 | connection | - | CPU <-> MMS CACHE (not over the bus) | thin horizontal line, arrowheads at both ends | p25 |
| 9 | connection | - | Bus <-> MMS CACHE, bus <-> DMA CONTROLLER, bus <-> MEMORY MODULES | thin vertical lines, arrowheads at both ends (3 times); the CPU and PIO have no thin line, only the hatched path | p25 |
| 10 | stacked box (2) | DMA CONTROLLER | DMA controllers (more than one) | two boxes, the back one shifted up-right | p25 |
| 11 | stacked box (2) | PIO CONTROLLER | PIO controllers (more than one) | two boxes, the back one shifted up-right | p25 |
| 12 | stacked box (2) | MEMORY MODULES | Memory modules | two boxes, the back one shifted up-right | p25 |

## Drawing (redrawn from the scan)

![Fig. I.2.3 redrawn](./p25-fig-I.2.3.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG + element table. A block diagram of one data path: no steps or signals in time, so no PlantUML and no WaveDrom.
- ND's hatching is drawn as an SVG pattern; the line spacing is not the scan's.

## Checked

- Checked against PDF page 25 (rendered at 400 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

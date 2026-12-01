# Figure I.2.4 - DMA Data Exchange and Bus Usage

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 26.
Back to the manual: [page 26](../ND-06.016.01_NORD-100_Input_Output_System.md#page-26)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG + element table. A block diagram of one data path: no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.4](./p26-fig-I.2.4.scan.png)

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | bus | NORD-100 BUS | The bus | two horizontal lines, name above on the left | Fig. I.2.4 p26 |
| 2 | data path (hatched) | DMA DATA | The DMA data path: DMA controller <-> bus <-> memory, without the CPU | hatched band between the bus lines from the DMA controller to the memory, label DMA DATA above it | p26; text p26 'connection between a DMA controller and the memory system is referred to as a DMA channel' |
| 3 | data path stub (hatched) | - | Hatched stub down into the DMA controller | hatched stem, NO arrowhead, ends on the front box | p26 |
| 4 | data path stub (hatched) | - | Hatched stub down into the memory module | hatched stem, NO arrowhead, ends on the front box | p26 |
| 5 | box | CPU | The CPU | solid box | p26 |
| 6 | box | MMS CACHE | Memory management and cache | solid box | p26 |
| 7 | connection | - | CPU <-> MMS CACHE | thin horizontal line, arrowheads at both ends | p26 |
| 8 | connection | - | Bus <-> CPU, bus <-> MMS CACHE, bus <-> PIO CONTROL.(S) | thin vertical lines, arrowheads at both ends (3 times) | p26 |
| 9 | stacked box (2) | DMA CONTROL.(S) | DMA controllers | front box plus a back box shifted up-right | p26 |
| 10 | stacked box (2) | PIO CONTROL.(S) | PIO controllers | front box plus a back box shifted up-right | p26 |
| 11 | stacked box (2) | MEMORY MODULE(S) | Memory modules | front box plus a back box shifted up-right | p26 |

## Drawing (redrawn from the scan)

![Fig. I.2.4 redrawn](./p26-fig-I.2.4.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG + element table. A block diagram of one data path: no PlantUML and no WaveDrom.
- ND's hatching is drawn as an SVG pattern; the line spacing is not the scan's.

## Checked

- Checked against PDF page 26 (rendered at 400 dpi).
- Figure pages named on this page: [Fig. I.2.3](./p25-fig-I.2.3.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

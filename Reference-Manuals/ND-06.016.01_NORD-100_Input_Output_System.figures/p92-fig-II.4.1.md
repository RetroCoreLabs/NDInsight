# Figure II.4.1 - NORD-100 Priority Allocation Arbiter and the Bus Requests

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 92.
Back to the manual: [page 92](../ND-06.016.01_NORD-100_Input_Output_System.md#page-92)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG + element table. A circuit/block figure: no time order and no branches, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. II.4.1](./p92-fig-II.4.1.scan.png)

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | frame (dashed) | NORD-100 CPU MODULE | Everything on the CPU module | dashed top, dashed right side, dashed bottom; label bottom right inside | Fig. II.4.1 p92 |
| 2 | frame (dashed) | NORD-100 BUS | The bus side | dashed top and bottom lines to the right of the module frame; label inside, bottom | p92 |
| 3 | box | NORD-100 BUS PRIORITY ALLOCATION ARBITER | The BCU arbiter | solid box, heavier border | p92 |
| 4 | signal | CPU BUSRQ | CPU request, enters from the left | line with filled arrowhead into the arbiter | p92; p89-91 |
| 5 | box | REFRESH OSCILLATOR | Makes the refresh request | solid box | p92 |
| 6 | signal | RFREQ | Refresh request, from the oscillator up into the arbiter | line with filled arrowhead pointing up into the arbiter | p92 |
| 7 | signal | BREQ - DMA REQUEST | DMA request line on the bus, into the arbiter from the right | line from the WIRED OR circle, through a break mark, across the frame, filled arrowhead into the arbiter | p92 |
| 8 | resistor | Vcc / PULL UP RESISTOR | Pull-up from Vcc to the BREQ line, on the CPU module | small dot at Vcc, resistor box, junction dot on the BREQ line | p92 |
| 9 | break mark | - | The BREQ line continues further along the bus | two small curved strokes across the line | p92 |
| 10 | open circle | WIRED OR | Where the DMA controllers' outputs join the BREQ line | small hollow circle at the line end, arrow pointing up into it from the label WIRED OR | p92; bus-cycles doc 2.1 (pin Cc12) |

## Drawing (redrawn from the scan)

![Fig. II.4.1 redrawn](./p92-fig-II.4.1.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG + element table. A circuit/block figure: no time order and no branches, so no PlantUML and no WaveDrom.
- Nothing left out.

## Checked

- Checked against PDF page 92 (rendered at 400 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# Figure III.2.6 - PIO Interface Organization

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 111.
Back to the manual: [page 111](../ND-06.016.01_NORD-100_Input_Output_System.md#page-111)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG, element table. Block diagram: no PlantUML/WaveDrom.

## The original

![Scan of Fig. III.2.6](./p111-fig-III.2.6.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Source |
|---|---|---|---|---|
| 1 | brace + label | EXTERNAL CABLING TO DEVICE | Brace over connectors A and B | p111 |
| 2 | connector marks (2) | A; B | Bracket-shaped connector marks on the top edge of the device part | p111 |
| 3 | brace + label | NORD-100 BUS COMMUNICATION | Brace over connector C | p111 |
| 4 | connector mark | C | Bracket on the top edge of the bus control logic part | p111 |
| 5 | hollow double arrow (vertical) | - | Through connector C: two-way traffic between the NORD-100 bus and the bus control logic | p111 |
| 6 | box (4 rows) | DEVICE A; DEVICE B; DEVICE C; DEVICE D | Four stacked device parts | p111 |
| 7 | box | BUS CONTROL LOGIC | One box to the right of the four devices; the vertical divider runs through "CONTROL" in the scan | p111 |
| 8 | hollow double arrows (4, horizontal) | - | One per device, across the divider: two-way traffic device <-> bus control logic | p111 |

- Text p111: the bus control logic of a PIO module handles up to four devices.

## Drawing (redrawn from the scan)

![Fig. III.2.6 redrawn](./p111-fig-III.2.6.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG, element table. Block diagram: no PlantUML/WaveDrom.

## Checked

- Checked against PDF page 111.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

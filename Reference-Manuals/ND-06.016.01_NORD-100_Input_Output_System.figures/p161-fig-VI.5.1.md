# Figure VI.5.1 - Illustration - 1969 BEX ADAPTER and BEX Interconnection Cables

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 161.  
Back to the manual: [page 161](../ND-06.016.01_NORD-100_Input_Output_System.md#page-161)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.  
Views made: SVG + element table. A picture of parts and connections: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom. The scan is a picture (a drawing of real parts); the redraw keeps the parts, labels and arrows, not the shading.

## The original

![Scan of Fig. VI.5.1](./p161-fig-VI.5.1.scan.png)

## Phases

ND names no phase in this figure.

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | label | 1969 BEX ADAPTER | The adapter board; '1969' is part of its name as printed | text at the left end of the plug panel strip | Fig. VI.5.1 p161 |
| 2 | board | - | The adapter board with four connectors and screws | rectangle across the strip | p161 |
| 3 | connector | BOUT | Outgoing cable B, top left | connector with latches; arrow down into it from the plug above | p161 |
| 4 | connector | AOUT | Outgoing cable A, top right | same | p161 |
| 5 | connectors | BIN / AIN | Ingoing cables: BIN bottom left, AIN bottom right | arrows up into them from the plugs below | p161 |
| 6 | label | CABLES TO NEXT CRATE (AOUT, BOUT) | The two cables at the top | text between the top cables | p161 |
| 7 | label | CABLES FROM PREVIOUS CRATE (AIN, BIN) | The two cables at the bottom | text beside the bottom-left cable | p161 |
| 8 | two plugs + cables | - | Cable plugs for BOUT and AOUT, cables going up | plug with three round marks on top, two side latches, a flat cable | p161 |
| 9 | two plugs + cables | - | Cable plugs for BIN and AIN, cables going down | plug with three screw heads, two side latches, a flat cable | p161 |
| 10 | label + arrow | MOUNTED IN PLUG PANEL | The adapter sits in the plug panel at the rear of the cabinet (text p161) | leader with arrowhead up to the strip | p161 |

## Drawing (redrawn from the scan)

![Fig. VI.5.1 redrawn](./p161-fig-VI.5.1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: no steps in time, no branch and no signal timing in this figure.
- This is a picture of real parts; the shading, the cable twist and the latch details are simplified.
- Screws and plug marks are drawn as plain symbols.

## Open and inferred points

- Each plug carries one flat cable drawn as two or three converging lines; how many cables are bundled there is not stated (the text says two cables link the crates, A and B).
- The left end of the strip shows a hook shape just before 'ADAPTER'; read as a slot in the plug panel strip (INFERRED), like the one at the right end.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| plug panel strip with two end slots | yes | n/a | n/a |
| 1969 BEX ADAPTER label | yes | n/a | n/a |
| board with BOUT, AOUT, BIN, AIN connectors and screws | yes | n/a | n/a |
| four plugs with latches and cables; four arrows (two down, two up) | yes | n/a | n/a |
| CABLES TO NEXT CRATE (AOUT, BOUT) | yes | n/a | n/a |
| CABLES FROM PREVIOUS CRATE (AIN, BIN) | yes | n/a | n/a |
| MOUNTED IN PLUG PANEL with arrow | yes | n/a | n/a |

## Checked

- Checked against PDF page 161 (rendered at 300 dpi, small details at 900 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

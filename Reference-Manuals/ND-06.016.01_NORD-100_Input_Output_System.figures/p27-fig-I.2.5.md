# Figure I.2.5 - Organization of an I/O Device Controller Module

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 27.
Back to the manual: [page 27](../ND-06.016.01_NORD-100_Input_Output_System.md#page-27)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board layout: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.5](./p27-fig-I.2.5.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | board outline | COMPONENT SIDE | The module seen from the component side | large box; text bottom left | Fig. I.2.5 p27 |
| 🔹2 | plug | A | Device connector A (64 lines, use not defined by the bus) | flat box on the top edge, letter under it | p27; text p26/p27 |
| 🔹3 | plug | B | Device connector B (64 lines) | flat box on the top edge, letter under it | p27 |
| 🔹4 | plug | C | NORD-100 bus connector (96 pins) | flat box on the top edge, letter under it | p27; text p26 |
| 🔹5 | divider | - | Splits the device dependent part (left) from the standard part (right) | dashed vertical line from under the top edge to the bottom | p27 |
| 🔹6 | area text | One or more device controllers ** | Device dependent part; footnote ** below the figure | text, two stars raised | p27 |
| 🔹7 | area text | Standard * NORD-100 bus receivers/transmitters | Standard part with the bus handshake logic; footnote * below the figure | three lines, one star raised after 'Standard' | p27 |
| 🔹8 | brace + label | 128 lines for device connector | A and B together carry 128 lines | curly brace over A and B | p27 |
| 🔹9 | brace + label | NORD-100 bus connection | C goes to the bus | curly brace over C | p27 |
| 🔹10 | dimension | 280 mm | Board height | vertical arrows on the right | p27 |
| 🔹11 | dimension | 366.8 mm | Board length | horizontal arrows under the board | p27 |

## Drawing (redrawn from the scan)

![Fig. I.2.5 redrawn](./p27-fig-I.2.5.flow.svg)

## What the drawings cannot show exactly like ND

- No timing, no flow.

## Open points

- The dashed divider on the scan starts a little under the top edge (between B and C). Drawn from the top edge. Minor.

## Checked

- Checked against PDF page 27 (rendered at 400 dpi, element by element).

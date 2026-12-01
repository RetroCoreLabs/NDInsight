# PDF page 26: NORD-100 module outline with plugs A, B and C (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 26 (printed I-2-8).
Back to the manual: [page 26](../ND-06.016.01_NORD-100_Input_Output_System.md#page-26)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + element table. A drawing of a circuit board with its size: no steps, no paths, no timing, so no step table, no PlantUML and no WaveDrom.

## The original

![Scan of the drawing on PDF page 26](./p26-fig-u1.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | board outline | Component side | One NORD-100 module (circuit board) seen from the component side | rectangle; label in the middle | p26 |
| 2 | plug | A | Extra connector | open rectangle hanging under the top edge, left | p26 |
| 3 | plug | B | Extra connector | open rectangle under the top edge, middle | p26 |
| 4 | plug | C | Bus connector, 96 pins, defined by the NORD-100 backplane (bus) standard | open rectangle under the top edge, right | p26 figure; text p26 |
| 5 | brace + label | 128 lines with nondefined use | Covers A and B together. Text: one or two extra connectors, 128 lines in all, 64 in each | curly brace over A and B, tip up, label above | p26 figure and text |
| 6 | brace + label | NORD-100 bus connection | Covers C | curly brace over C, tip up, label above | p26 |
| 7 | dimension | 280 mm | Height of the board (edge with the plugs to the opposite edge) | vertical line right of the board, filled arrowhead at each end, label in a gap in the line; top and bottom edges carried on to the right as extension lines | p26 |
| 8 | dimension | 366.8 mm | Width of the board | horizontal line under the board, filled arrowhead at each end, label in a gap; left and right edges carried down as extension lines | p26 |
| 9 | corner ticks | - | Two slanted strokes through the bottom-left and bottom-right corners | one "\" at bottom left, one "/" at bottom right | p26 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 26](./p26-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Views made: SVG + element table. A drawing of a circuit board with its size: no steps, no paths, no timing, so no step table, no PlantUML and no WaveDrom.
- The plug positions and sizes are copied by eye from the scan; ND gives no measures for them.
- The corner ticks are drawn as ND drew them; what they mean is not said (OPEN).

## Open and inferred points

- OPEN: the two slanted strokes at the bottom corners are not explained in the text. They may be the usual drafting mark for a dimension end, or mark the board corners; not stated.
- OPEN: the drawing does not say which side of the board is the front panel side or the backplane side. The plugs sit on the top edge in the drawing, so that edge goes into the backplane (INFERRED from "NORD-100 bus connection" on C).

## Checked

- Checked against PDF page 26 (rendered at 400 dpi, details at higher zoom).

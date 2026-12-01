# Figure E.1 - Coordinate System on NORD-100 Modules

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 203 (manual page E-1).
Back to the manual: [page 203](../ND-06.016.01_NORD-100_Input_Output_System.md#page-203)

How to read this page: the scan is the authority. The table lists every mark; the drawing shows the same thing.
Views made: SVG + element table. A map of a card outline: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. E.1](./p203-fig-E.1.scan.png)

## What it shows

A NORD-100 card seen from the component side, plugs at the top edge (away from you). Rows A (at the plug edge) to H (towards you) are marked down the right short edge; columns 1 (right corner) to 28 (left corner) are marked along the near long edge. One chip is drawn black at the crossing of column 9 and row E, with dashed guide lines to the row letter E and down to the column number 9: "This integrated circuit is placed in position 9E". A position is named column number first, then row letter.

## Phases

None.

## Element table

| # | Element | ND text (verbatim) | Mark on the scan |
|---|---|---|---|
| 🔹1 | card outline | - | rectangle, solid |
| 🔹2 | plugs | plug A, plug B, plug C | three long narrow boxes on the top edge, A left, C right |
| 🔹3 | row letters | A, B, C, D, E, F, G, H | small letters down the right edge inside the card, A at top |
| 🔹4 | brace | rows marked with letters | curly brace outside the right edge, text to its right |
| 🔹5 | column numbers | 28 ... 10 9 8 ... 1 | a row of dots along the bottom edge; only 28, 10, 9, 8 and 1 are written; 1 at the right |
| 🔹6 | brace | columns marked with numbers | curly brace under the bottom edge, text under it |
| 🔹7 | chip | - | solid black rectangle at column 9, row E |
| 🔹8 | guide lines | - | dashed lines from the chip right to the row letter E (above and below it), and down to the column dots at 9 |
| 🔹9 | label | This integrated circuit is placed in position 9E | text with a thick arrow (filled head) to the chip |
| 🔹10 | note | NOTE: The module is seen from the component side. | text above the figure |

## Drawing (redrawn from the scan)

![Fig. E.1 redrawn](./p203-fig-E.1.flow.svg)

## What the drawings cannot show exactly like ND

- The braces are drawn simpler; spacing is not to scale.

## Open points

- The text on this page says the arrangement drawings in E.2 are drawn "with the plug edge to the left" (page E-2), while this figure has the plugs at the top. Both are as printed; the E.2 drawings do have the plug edge on the left, with A-H across the top and 1-28 down the side.
- The "10" in the column numbers is a little smudged on the scan ("1O"); read as 10.

## Checked

- Checked against PDF page 203 (rendered at 150 and 400 dpi).

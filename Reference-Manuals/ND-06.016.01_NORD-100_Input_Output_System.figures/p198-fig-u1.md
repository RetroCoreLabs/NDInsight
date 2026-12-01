# C.5 Switch setting on the Pertec magnetic tape module (3006)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 198.
Back to the manual: [page 198](../ND-06.016.01_NORD-100_Input_Output_System.md#page-198)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline with one switch: no steps, no timing.

## The original

![Scan, PDF page 198](./p198-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | thumbwheel | THUMBWHEEL SWITCH | One thumbwheel switch, top left | small square; L-shaped leader with filled arrowhead up into it | p198 |
| 🔹2 | leader | - | - | see 1 | p198 |
| 🔹3 | connectors | C   B   A | Edge connectors | three flat boxes on the bottom edge | p198 |

## Settings, as printed (the OCR text under the drawing is correct and stays)

| Switch pos | Device no. | Ident no. | |
|---|---|---|---|
| 2 | 520-527 | 3 | mag. tape 1 |
| 3 | 530-537 | 7 | mag. tape 2 |
| 2-15 | not used | | |

IOX address bit 15 active will inhibit this card.

## Drawing (redrawn from the scan)

![C.5 Switch setting on the Pertec magnetic tape module (3006) redrawn](./p198-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Nothing beyond the hand-drawn look of the original.

## Open points

- ND prints 'Switch pos 2' and 'Switch pos 3' for the two tape units, and then 'Switch pos 2-15: not used'. Both cannot be true. The disk module on the page before uses 0/1 and 2-15; maybe the tape lines should read 0/1 (or the last line 4-15). Printed as is. OPEN.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 198 (scan, the authority).

## Checked

- Checked against PDF page 198 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

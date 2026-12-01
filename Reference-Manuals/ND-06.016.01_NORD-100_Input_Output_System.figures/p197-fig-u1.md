# C.4 Switches on the 10MB disk module (3004)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 197.
Back to the manual: [page 197](../ND-06.016.01_NORD-100_Input_Output_System.md#page-197)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline with one switch: no steps, no timing.

## The original

![Scan, PDF page 197](./p197-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | thumbwheel | THUMBWHEEL SWITCH | One thumbwheel switch, top left on the board | small square; L-shaped leader from the label with filled arrowhead up into the square | p197 |
| 🔹2 | leader | - | - | see 1 | p197 |
| 🔹3 | connectors | C   B   A | Edge connectors | three flat boxes on the bottom edge | p197 |

## Settings, as printed (the OCR text under the drawing is correct and stays)

| Switch pos | Device no. | Ident no. | |
|---|---|---|---|
| 0 | 500-507 | 1 | disk system 1 |
| 1 | 510-517 | 5 | disk system 2 |
| 2-15 | not used | | |

IOX address bit 15 active will inhibit this card.

## Drawing (redrawn from the scan)

![C.4 Switches on the 10MB disk module (3004) redrawn](./p197-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Nothing beyond the hand-drawn look of the original.

## Open points

- None.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 197 (scan, the authority).

## Checked

- Checked against PDF page 197 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

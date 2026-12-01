# C.6 Switch setting on NORD-100 bus adapter (3008)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 198.
Back to the manual: [page 198](../ND-06.016.01_NORD-100_Input_Output_System.md#page-198)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline with a DIP switch and a close-up of it: no steps, no timing.

## The original

![Scan, PDF page 198](./p198-fig-u2.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | DIP switch | - | The DIP switch on the board | small square, upper left part of the board | p198 |
| 🔹2 | label | DIP SWITCH POS 8D | Its position code on the board | L-shaped leader, filled arrowhead down into the square | p198 |
| 🔹3 | arrow | - | Links the close-up to the switch | long thin line from the close-up box (at switch 2) to the right side of the square, filled arrowhead at the square | p198 |
| 🔹4 | close-up | 4 3 2 1 | Four switches, numbered 4 (top) to 1 (bottom). Each has a black part at its right end | box outside the board on the right; switch 4's black part is lighter/broken on the scan | p198 |
| 🔹5 | arrow | ON | ON is to the left | label 'ON' with a filled arrow pointing left, under the close-up | p198 |
| 🔹6 | connectors | C   B   A | Edge connectors | three flat boxes on the bottom edge | p198 |

## Settings, as printed

| Switch | State | Meaning |
|---|---|---|
| 1 | off | 0 ≤ device no. ≤ 3777, 0 ≤ ident no. ≤ 377 |
| 1 | on | 2000 ≤ device no. ≤ 3777, 400 ≤ ident no. ≤ 777 |
| 2 | off | normal |
| 2 | on | block all interfaces on this bus |
| 3 and 4 | - | not used |

IOX address bit 15 active will inhibit this card.

The OCR changed several '≤' into '<' in these lines; the table above follows the scan.

## Drawing (redrawn from the scan)

![C.6 Switch setting on NORD-100 bus adapter (3008) redrawn](./p198-fig-u2.flow.svg)

## What the drawings cannot show exactly like ND

- Nothing beyond the hand-drawn look of the original.

## Open points

- Switch 1 off is printed '0 ≤ device no. ≤ 3777', which overlaps the 'on' range 2000-3777. The same line for the local I/O bus (3009, next page) says 1777. Printed as is; 1777 is likely meant. OPEN.
- The black part of each switch in the close-up is at the right, away from ON. Whether black marks the lever (so all switches OFF as drawn) is not said. INFERRED: all off. Switch 4's black part prints lighter than the others. OPEN.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 198 (scan, the authority).

## Checked

- Checked against PDF page 198 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

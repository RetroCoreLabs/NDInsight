# C.7 Switch setting on local I/O bus (3009)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 199.
Back to the manual: [page 199](../ND-06.016.01_NORD-100_Input_Output_System.md#page-199)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline with a DIP switch and a close-up of it: no steps, no timing.

## The original

![Scan, PDF page 199](./p199-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | DIP switch | - | The DIP switch on the board | small square, lower right part of the board, just above connector A | p199 |
| 🔹2 | label | DIP SWITCH POS 8D | Position code, as printed beside the board switch | text inside the board, short arrow down into the square | p199 |
| 🔹3 | arrow | - | Links the close-up to the switch | thin line from the close-up box (at switch 2) to the square, filled arrowhead at the square | p199 |
| 🔹4 | close-up | POS 20B / 4 3 2 1 | Four switches 4 (top) to 1 (bottom), black part at the right end; the close-up is titled POS 20B | box outside the board on the right | p199 |
| 🔹5 | arrow | ON | ON is to the left | 'ON' with a filled arrow pointing left | p199 |
| 🔹6 | connectors | C   B   A | Edge connectors | three flat boxes on the bottom edge | p199 |

## Settings, as printed

| Switch | State | Meaning |
|---|---|---|
| 1 | off | 0 ≤ device no. ≤ 1777, 0 ≤ ident no. ≤ 377 |
| 1 | on | 2000 ≤ device no. ≤ 3777, 400 ≤ ident no. ≤ 777 |
| 2 | off | normal |
| 2 | on | block all interfaces on this bus |
| 3 and 4 | - | not used |

IOX address bit 15 active will block this card.

## Drawing (redrawn from the scan)

![C.7 Switch setting on local I/O bus (3009) redrawn](./p199-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Nothing beyond the hand-drawn look of the original.

## Open points

- The board label says POS 8D, the close-up says POS 20B. They cannot both be the position of one switch. Drawn as printed. OPEN.
- As on C.6: black part away from ON, so all switches off as drawn - INFERRED.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 199 (scan, the authority).

## Checked

- Checked against PDF page 199 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

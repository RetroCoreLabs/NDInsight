# C.2 Switches on floppy and 4 terminals module (3010)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 193.
Back to the manual: [page 193](../ND-06.016.01_NORD-100_Input_Output_System.md#page-193)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline with switch positions: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan, PDF page 193](./p193-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | thumbwheel | 1 | Thumbwheel 1 = Floppy disk system (C.2.1) | small square with '1', top left of the board | p193 |
| 🔹2 | thumbwheels | 2, 3 | Thumbwheel 2 = terminal group (C.2.2); 3 = initial baud rate (C.2.3) | two more squares to the right of 1 | p193 |
| 🔹3 | leader | THUMBWHEELS | One label pointing at all three | line from the label splits into three lines with filled arrowheads to the bottom of squares 1, 2 and 3 | p193 |
| 🔹4 | label | Selector switches for current loop/ RS232-C | Label for the four selector switches | three lines, written OUTSIDE the board on the right; a line runs from it left into the board | p193; text p194 |
| 🔹5 | switch | Lowest IOX address | Rightmost selector switch: the terminal with the lowest IOX address | fourth square; label to its right with a filled arrowhead pointing left | p193 |
| 🔹6 | switch | Highest IOX address | Leftmost selector switch | first square; label under it, arrow up | p193 |
| 🔹7 | switch | Second highest IOX | Second selector switch from the left | L-shaped leader from the label up into the second square | p193 |
| 🔹8 | switch | Second lowest IOX | Third selector switch from the left | short L-shaped leader up into the third square | p193 |
| 🔹9 | connectors | C   B   A | Edge connectors | three flat boxes on the bottom edge; the board outline runs between them | p193 |

## Legend under the drawing, as printed

1 = Floppy disk system
2 = terminal group
3 = initial band rate for terminals ('band' sic - ND means baud)

## C.2.1 1 Floppy Disk System (as printed)

| Thumbwheel 1 | Meaning |
|---|---|
| 0 | floppy system no. 1 (IOX 1560 - 1567, IDENT = 21) |
| 1 | floppy system no. 2 (IOX 1570 - 1577, IDENT = 22) |
| 2-15 | unused, will answer on IOX 0-7 |

The scan prints 'IOX' so that it looks like '10X' (one-zero-X); the OCR copied it as '10X'. It is IOX.

The settings for thumbwheels 2 and 3 are tables on PDF page 194 (C.2.2, C.2.3), which the OCR read correctly.

## Drawing (redrawn from the scan)

![C.2 Switches on floppy and 4 terminals module (3010) redrawn](./p193-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The arrowheads of the four selector leaders are drawn as filled heads; on the scan they are small and some are half hidden.

## Open points

- ND writes 'initial band rate' under the drawing and 'Initial Baud Rate' in C.2.3. Printed as is; 'band' is taken as a typo.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 193 (scan, the authority).

## Checked

- Checked against PDF page 193 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

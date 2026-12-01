# C.3 Switches on memory modules (3005)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 196.
Back to the manual: [page 196](../ND-06.016.01_NORD-100_Input_Output_System.md#page-196)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline: no steps, no timing.

## The original

![Scan, PDF page 196](./p196-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | toggle switch | - | A lever switch on the top edge. ND gives it no name or text | small box with a lever sticking up | p196 |
| 🔹2 | 2 lamps | - | Two lamp symbols (LEDs, INFERRED). Not named | two small bulb shapes with two legs each | p196 |
| 🔹3 | 4 lamps | - | Four more lamp symbols (INFERRED LEDs). Not named | four bulb shapes, a gap after the first two | p196 |
| 🔹4 | thumbwheels | LOWER LIMIT  MS  LS | Two digit switch for the lower limit: MS = most significant digit, LS = least (INFERRED meaning of MS/LS) | two joined boxes 'MS' 'LS'; one bracket from the label with two filled arrowheads, one into each box | p196 |
| 🔹5 | display | UPPER LIMIT | Shows the upper limit (text: 'automatically displayed') | box with three round bumps on its top edge; L-shaped leader with filled arrowhead | p196 |
| 🔹6 | connector | C | Only one edge connector is drawn, C, at the bottom left | one flat box | p196 |

## Text and table below the drawing

These stay in the manual as the OCR read them (checked against the scan: correct). Lower limit is a 2 digit octal number; upper limit is displayed by the module; the limits count in 16K units: Octal Address = 40,000 x limit.

## Drawing (redrawn from the scan)

![C.3 Switches on memory modules (3005) redrawn](./p196-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Lamp and lever shapes are simplified.

## Open points

- The toggle switch and the six lamps have no text in ND's drawing or on the page. What they do is OPEN.
- The upper limit 'display' is drawn as a box with three bumps; whether it is digit LEDs or lamps is not said. OPEN.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 196 (scan, the authority).

## Checked

- Checked against PDF page 196 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

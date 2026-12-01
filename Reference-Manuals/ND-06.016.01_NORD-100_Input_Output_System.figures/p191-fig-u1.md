# C.1 Switches on the CPU module (3002)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 191.
Back to the manual: [page 191](../ND-06.016.01_NORD-100_Input_Output_System.md#page-191)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + element table. A board outline that shows where two switches sit: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan, PDF page 191](./p191-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | box pair | ALD | Left of two small switch boxes on the top edge, near the middle. The ALD (Automatic Load Descriptor) switch; settings in C.1.1 | two joined small squares hanging down from the top edge; L-shaped leader with filled arrowhead from the label 'ALD' down into the left square | p191; meaning p192 |
| 🔹2 | label | CONSOLE | Right switch box: the console terminal speed switch; settings in C.1.2 | leader with filled arrowhead from the label 'CONSOLE' down into the right square | p191; p192 |
| 🔹3 | box | - | The right switch box itself | small square next to the ALD square | p191 |
| 🔹4 | connectors | C   B   A | The three edge connectors | three flat boxes under the bottom edge, letters C, B, A | p191 |


## Drawing (redrawn from the scan)

![C.1 Switches on the CPU module (3002) redrawn](./p191-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The board is drawn with straight lines of fixed width; ND's outline is hand-ruled. Sizes and positions are close, not measured.

## Open points

- The drawing does not say what kind of switch ALD and CONSOLE are (thumbwheel or other). The tables give 16 positions for ALD (only 2-15 listed) and 16 for CONSOLE (0-15), so a 16-position switch is INFERRED, not drawn.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 191 (scan, the authority).

## Checked

- Checked against PDF page 191 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

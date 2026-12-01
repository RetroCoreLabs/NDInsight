# Figure I.2.2 - 12 Position NORD-100 Crate Layout (Top View)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 20.
Back to the manual: [page 20](../ND-06.016.01_NORD-100_Input_Output_System.md#page-20)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG + element table. A mechanical layout drawing: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.2](./p20-fig-I.2.2.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | hatched band | - | Top of the left (power supply) part | diagonal hatch; a thin double line runs along the whole top edge | Fig. I.2.2 p20 |
| 🔹2 | small box | - (no label) | Not named by ND. OPEN | plain box hanging under the top hatch | p20 |
| 🔹3 | thin tall box | - (no label) | Not named by ND. OPEN | narrow box on the left outer edge | p20 |
| 🔹4 | area | POWER SUPPLY | Power supply inside the 12-position crate | text in the left part; no box of its own | p20; text p20 |
| 🔹5 | hatched band + line | - | Bottom of the left part | a thin line, then diagonal hatch | p20 |
| 🔹6 | thin hatched band (dots) | SLIDES ... (1 of 3) | Slide for module dependent cables | narrow band, fine hatch, small dots | p20 |
| 🔹7 | hatched band (dots) | SLIDES ... (2 of 3) | Slide for module dependent cables | band with hatch and dots | p20 |
| 🔹8 | hatched band (dots) | SLIDES ... (3 of 3) | Slide for module dependent cables, just above the backplane | band with hatch and dots | p20 |
| 🔹9 | backplane | NORD-100 BUS BACKPLANE | The printed bus backplane with the module positions | 12 double vertical lines (counted at 400 dpi), not numbered | p20 |
| 🔹10 | hatched band | - | Bottom of the right part | diagonal hatch | p20 |
| 🔹11 | dimension | 420mm | Crate height (depth, in this top view) | vertical arrows to two extension lines | p20 |
| 🔹12 | dimension | 510mm | Crate width | horizontal arrows to two extension lines | p20 |
| 🔹13 | label + 3 arrows | SLIDES FOR CONNECTION OF MODULE DEPENDENT CABLES | Names the three hatched slides | three arrows from one point to the right ends of the three slides | p20 |
| 🔹14 | label + arrow | NORD-100 BUS BACKPLANE | Names the backplane | one arrow into the right end of the backplane | p20 |

## Drawing (redrawn from the scan)

![Fig. I.2.2 redrawn](./p20-fig-I.2.2.flow.svg)

## What the drawings cannot show exactly like ND

- No timing, no flow.
- Hatch spacing and the dots on the slides are drawn evenly; ND's are hand-placed.
- The 12 backplane positions are drawn evenly spaced; on the scan the spacing varies a little.

## Open points

- The small box under the top-left hatch and the thin box on the left edge have no label. OPEN: what they are.
- '420mm' is drawn along the depth in a TOP view, but p21 uses '420mm' for the HEIGHT of a front view. As printed; OPEN which is meant.

## Checked

- Checked against PDF page 20 (rendered at 400 dpi, element by element).

# Figure I.2.7 - Configuration Example - Physical Layout in Card Crate

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 29.
Back to the manual: [page 29](../ND-06.016.01_NORD-100_Input_Output_System.md#page-29)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG + element table. A crate layout: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.7](./p29-fig-I.2.7.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | small box + lines | - (no label) | Same unnamed box as in Fig. I.2.2 (crate seen from the top). OPEN | plain box at the top of the left part | Fig. I.2.7 p29 |
| 🔹2 | area | POWER SUPPLY | Power supply in the 12-position crate | text in the left part; thin tall box on the left edge, short line near the bottom | p29 |
| 🔹3 | arrow, no label | - (no label) | Points at a hatched block next to the first module position. OPEN: no text belongs to it | long line from the left page margin with a big filled head; the hatched block has a thin box beside it | p29 |
| 🔹4 | hatched bands | - | The three slides of the crate (as in Fig. I.2.2) | three hatched bands across the module part | p29 |
| 🔹5 | dashed bounds + label | FREE POSITIONS | Empty positions in the crate | two dashed vertical lines with arrows out to them; thin double lines below (empty positions) | p29 |
| 🔹6 | thick line + label | NORD-100 CPU MODULE | CPU module in the first module position | thick vertical line; label line with arrowhead down onto it | p29 |
| 🔹7 | thick line + label | MMS & CACHE | Memory management and cache, next position | as above | p29 |
| 🔹8 | thick line + label | 10MB DISK CONTROLLER | Disk controller, next position | as above | p29 |
| 🔹9 | thick line + label | DATA ENTRY CONTROLLER | Data entry controller, next position | as above; label on two lines | p29 |
| 🔹10 | 2 thick lines + label | MEMORY MODULES | Two memory modules at the right end | one label line splits into two arrowheads | p29 |
| 🔹11 | black blocks | - (no label) | Four black blocks on the two memory modules, between the first two slides. OPEN what they are | filled rectangles | p29 |

## Drawing (redrawn from the scan)

![Fig. I.2.7 redrawn](./p29-fig-I.2.7.flow.svg)

## What the drawings cannot show exactly like ND

- No timing, no flow.
- Module positions are drawn at even spacing; the scan is hand-spaced.

## Open points

- An arrow from the left margin with no label points at a hatched block next to the CPU position. OPEN: what it marks.
- Four black blocks on the memory modules have no label. OPEN.
- How many free positions there are: the thin double lines between the dashed bounds are hand-drawn and the count does not settle it (6 modules + free should be 12). The redraw shows 5 thin double lines. OPEN.

## Checked

- Checked against PDF page 29 (rendered at 400 dpi, element by element).

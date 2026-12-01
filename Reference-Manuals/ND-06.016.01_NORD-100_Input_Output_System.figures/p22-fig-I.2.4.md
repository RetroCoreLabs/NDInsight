# Figure I.2.4 (page 22) - Cabinet Layout for a 21 Position NORD-100 Backplane System

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 22.
Back to the manual: [page 22](../ND-06.016.01_NORD-100_Input_Output_System.md#page-22)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG outline + element table. The original is a shaded perspective drawing of a real cabinet; the SVG gives only the parts and the three labels in their order, not the picture. No steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.4](./p22-fig-I.2.4.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | cabinet | - (no label) | Tall cabinet, drawn in perspective with the left side panel open | shaded line drawing | Fig. I.2.4 p22 |
| 🔹2 | name plate | NORSK DATA (with a logo before it; small text, OPEN) | Maker's plate on top of the front frame | small text on the top edge | p22 |
| 🔹3 | top bay | - (no label) | A unit above the power supply. Not named by ND. OPEN | drawn unit with front details | p22 |
| 🔹4 | unit + label line | POWER SUPPLY | The power supply, in the upper part of the cabinet | label to the right, line into the unit | p22; text p21 |
| 🔹5 | crate | 21 POSITION NORD-100 CRATE | The card crate of Fig. I.2.3 | label to the right, slanted line into the crate | p22 |
| 🔹6 | module, pulled out | NORD-100 MODULE REMOVED | One module drawn pulled out to the right of the crate | flat board drawn outside the cabinet front, dashed lines back to its slot | p22 |
| 🔹7 | unit under crate | - (no label) | Not named by ND. OPEN | drawn unit with a row of holes | p22 |
| 🔹8 | bottom unit | - (no label) | Not named by ND. OPEN | drawn unit with a row of buttons or lamps | p22 |
| 🔹9 | plinth | - (no label) | Cabinet base | wider base under the cabinet | p22 |

## Drawing (redrawn from the scan)

![Fig. I.2.4 redrawn](./p22-fig-I.2.4.flow.svg)

## What the drawings cannot show exactly like ND

- The original is a shaded perspective drawing. The SVG is an outline of the named parts in the same top-to-bottom order; it does not copy the picture. The scan is the authority.
- No timing, no flow.

## Open points

- The units above the power supply, under the crate and at the bottom are not named. OPEN.
- The small text on the name plate (a logo and 'NORSK DATA') is too small to read fully. OPEN.
- ND numbers two figures 'I.2.4' (this one on p22 and the DMA one on p26). As printed.

## Checked

- Checked against PDF page 22 (rendered at 400 dpi, element by element).

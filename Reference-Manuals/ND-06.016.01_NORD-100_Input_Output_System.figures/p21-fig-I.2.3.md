# Figure I.2.3 (page 21) - 21 Position NORD-100 Crate Layout (Front View)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 21.
Back to the manual: [page 21](../ND-06.016.01_NORD-100_Input_Output_System.md#page-21)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.
Views made: SVG + element table. A mechanical layout drawing: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.2.3](./p21-fig-I.2.3.scan.png)

## Phases

None. This is not a bus cycle or a sequence, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | hatched band | - | Top part of the crate | wide diagonal hatch with one dot | Fig. I.2.3 p21 |
| 🔹2 | hatched band | SLIDES ... (2 of 3) | Slide for module dependent cables (middle) | narrow hatched band with one dot | p21 |
| 🔹3 | plain bar | SLIDES ... (3 of 3) | Slide for module dependent cables, just above the backplane | thin plain (not hatched) bar | p21 |
| 🔹4 | backplane | NORD-100 BUS BACKPLANE | The bus backplane with the module positions | double vertical lines between positions | p21 |
| 🔹5 | numbers in hatched band | 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 | Position numbers under the backplane | 22 numbers printed over the bottom hatch (read at 400 dpi) | p21 |
| 🔹6 | dimension | 420mm | Crate height | vertical arrows | p21 |
| 🔹7 | dimension | 510mm | Crate width | horizontal arrows | p21 |
| 🔹8 | label + 3 arrows | SLIDES FOR CONNECTION OF MODULE DEPENDENT CABLES | Names the slides | three arrows from one point: to the top hatched band (1), the middle band (2) and the plain bar (3) | p21 |
| 🔹9 | label + arrow | NORD-100 BUS BACKPLANE (on the scan: 'NORD-100' / 'BUS BACKPLANE') | Names the backplane | one slanted arrow into the right end of the backplane | p21 |

## Drawing (redrawn from the scan)

![Fig. I.2.3 redrawn](./p21-fig-I.2.3.flow.svg)

## What the drawings cannot show exactly like ND

- No timing, no flow.
- The positions are drawn evenly; on the scan the double lines are hand-spaced.

## Open points

- The numbers under the backplane run 1 to 22, but the caption and text say 21 positions. Drawn as printed; OPEN which is right (the number line may include an end space).
- ND numbers two figures 'I.2.3' (this one on p21 and the PIO one on p25) and two 'I.2.4' (p22 and p26). Files are named by page so they do not clash. As printed; OPEN.
- The top SLIDES arrow points into the wide top hatched band, so ND counts that band as a slide. As printed.

## Checked

- Checked against PDF page 21 (rendered at 400 dpi, element by element).

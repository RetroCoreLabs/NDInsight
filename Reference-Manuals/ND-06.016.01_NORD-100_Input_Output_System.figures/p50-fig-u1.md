# PDF page 50: Control register format: bits 15-5 device dependent, bits 4-0 standard (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 50 (printed I-3-20).
Back to the manual: [page 50](../ND-06.016.01_NORD-100_Input_Output_System.md#page-50)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + field table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the drawing on PDF page 50](./p50-fig-u1.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | bit numbers | 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0 | Bit positions | row of numbers | p50 |
| 2 | word |  | The control register (= the A register before IOX load control register) | one empty box with ONE divider, between bit 5 and bit 4 | p50 |
| 3 | brace + label | Device dependent, format found in device's programming specifications | Bits 15-5 | brace under the box | p50 |
| 4 | brace + label | Standarized on ND produced PIO- and DMA interfaces | Bits 4-0 (spelling "Standarized" as printed; "PIO-" with a hyphen) | brace under the box | p50 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 50](./p50-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Views made: SVG + field table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.
- The bit numbers are spread evenly; on the scan the spacing is uneven.

## Open and inferred points

- None.

## Checked

- Checked against PDF page 50 (rendered at 400 dpi, details at higher zoom).

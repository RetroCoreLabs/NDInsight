# PDF page 32: IOX instruction format (octal 164000) (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 32 (printed I-3-2).
Back to the manual: [page 32](../ND-06.016.01_NORD-100_Input_Output_System.md#page-32)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + field table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the drawing on PDF page 32](./p32-fig-u1.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | text above | IOX <device register address> | How the instruction is written | text line above the drawing | p32 |
| 2 | bit numbers | 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0 | Bit positions over the word | row of numbers; spacing uneven on the scan | p32 |
| 3 | field | 1 1 1 0 1 | Bits 15-11: operation code | left part of the word box, one divider line after bit 11 | p32 |
| 4 | field | x x x x x x x x x x x | Bits 10-0: device register address, one x per bit (the last x touches the right edge of the box) | right part of the word box | p32 |
| 5 | label | Octal code 164 000₈ | The instruction with address 0 is 164000 octal (1 110 100 000 000 000 = 164000: checked) | right of the box, subscript 8 | p32 |
| 6 | brace + label | Operation code for micro program | Covers bits 15-11 | brace under the box, tip down | p32 |
| 7 | brace + label | Device register address specified by programmer | Covers bits 10-0 | brace under the box, tip down | p32 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 32](./p32-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Views made: SVG + field table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.
- The bit numbers are spread evenly; on the scan the spacing is uneven.

## Open and inferred points

- None.

## Checked

- Checked against PDF page 32 (rendered at 400 dpi, details at higher zoom).

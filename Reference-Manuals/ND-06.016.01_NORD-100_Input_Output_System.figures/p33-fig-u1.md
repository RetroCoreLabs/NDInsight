# PDF page 33: IOXT instruction format: T register and the instruction word (octal 150415) (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 33 (printed I-3-3).
Back to the manual: [page 33](../ND-06.016.01_NORD-100_Input_Output_System.md#page-33)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + field table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the drawing on PDF page 33](./p33-fig-u1.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | text above | LDT <device register address> / IOXT | The two instructions: load T, then IOXT | two text lines above the drawing | p33 |
| 2 | bit numbers | 15 14 13 12 ... 1 0 | Over the T register; numbers 11-2 not printed | numbers only at both ends | p33 |
| 3 | word | x x x x ............ x x | The T register, all 16 bits set by the programmer | one box, no dividers, dotted run between bit 12 and bit 1 | p33 |
| 4 | label | T register | Name of the upper word | right of the box | p33 |
| 5 | brace + label | Device register address specified by programmer | Covers all 16 bits of T | brace under the box | p33 |
| 6 | bit numbers | 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0 | Over the instruction word | full row | p33 |
| 7 | word | 1 1 0 1 0 0 0 1 0 0 0 0 1 1 0 1 | The IOXT instruction: fixed, no address bits | one box, no dividers | p33 |
| 8 | label | Octal code 150 415₈ | 1 101 000 100 001 101 = 150415 octal (checked) | right of the box, subscript 8 | p33 |
| 9 | brace + label | Operation code for microprogram | Covers all 16 bits | brace under the box; the word is printed damaged as "micror-program" | p33 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 33](./p33-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Views made: SVG + field table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.
- The bit numbers are spread evenly; on the scan the spacing is uneven.
- The damaged print "micror-program" is written "microprogram" in the drawing (see OPEN).

## Open and inferred points

- OPEN: the last label prints as "micror-program" (letters damaged in the print). We write "microprogram"; p32 has "micro program".

## Checked

- Checked against PDF page 33 (rendered at 400 dpi, details at higher zoom).

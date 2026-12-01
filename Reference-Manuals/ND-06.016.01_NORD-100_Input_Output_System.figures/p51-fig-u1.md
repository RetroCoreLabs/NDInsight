# PDF page 51: Interrupt on ready for transfer: control bit 0 AND status bit 3 (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 51 (printed I-3-21).
Back to the manual: [page 51](../ND-06.016.01_NORD-100_Input_Output_System.md#page-51)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + step table + element table. No PlantUML: this is one AND gate, not a sequence with paths. No WaveDrom: ND prints no timing. No phases: ND names none.

## The original

![Scan of the drawing on PDF page 51](./p51-fig-u1.scan.png)

## Phases

ND names no phases in this picture, so there are no phase colours.

## Step table

🔹n = step number, the same number as the blue pills in the drawing.

| # | Who | What happens | ND text / mark (verbatim) | Source |
|---|---|---|---|---|
| 🔹1 | program | Control register bit 0 is set to "1" (by IOX load control register). | Control register; 15 ... 0; cell "1" | p51 |
| 🔹2 | interface | The event (Ready for Transfer) sets status register bit 3 to "1". | Ready for Transfer -> arrow up into status bit 3; cell "1" | p51; p48 |
| 🔹3 | interface | Both bits feed the AND gate; when both are "1" the output INTERRUPT is on. | AND; INTERRUPT | p51 |

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | register (broken) | Control register | 15 at the left, 0 at the right | two pieces with slanted wavy break lines; right piece has one cell "1" | p51 |
| 2 | register (broken) | Status register | 15 at the left, 3 over the bit cell, 0 at the right | three pieces with wavy breaks; middle piece holds the bit cell "1"; the right piece has a short tick down from its top edge | p51 |
| 3 | label | Status register | Name above the status register | text above | p51 |
| 4 | line | - | Control bit 0 -> upper gate input | down from the cell, right to the gate; filled arrowhead at the gate | p51 |
| 5 | line | - | Status bit 3 -> lower gate input | up from the cell, right to the gate; filled arrowhead at the gate | p51 |
| 6 | gate | AND | AND gate, ND symbol | square box, a vertical line inside, a triangle pointing right; "AND" under it | p51 |
| 7 | output | INTERRUPT | Gate output | line to the right from the triangle tip; label above it | p51 |
| 8 | line | Ready for Transfer | The event that sets status bit 3 | from the left at the bottom, right, then up with a filled arrowhead into the cell; label at the far left, not touching the line | p51 |
| 9 | label | Status register | Name repeated under the right end | text | p51 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 51](./p51-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Views made: SVG + step table + element table. No PlantUML: this is one AND gate, not a sequence with paths. No WaveDrom: ND prints no timing. No phases: ND names none.
- The blue numbered pills are ours; ND has none.
- The wavy break lines are drawn as a smooth curve; ND's are hand drawn.

## Open and inferred points

- OPEN: the short vertical tick hanging from the top edge of the right piece of the status register (near bit 0) is not explained. It may be a cell line; not stated.
- The label prints "Ready for` Transfer" with a stray mark after "for"; we write "Ready for’ Transfer" in the drawing, as printed.

## Checked

- Checked against PDF page 51 (rendered at 400 dpi, details at higher zoom).

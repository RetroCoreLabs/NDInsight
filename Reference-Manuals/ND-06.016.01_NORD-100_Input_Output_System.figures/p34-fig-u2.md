# PDF page 34: IOXT input: even device register address in T, register to A (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 34 (printed I-3-4).
Back to the manual: [page 34](../ND-06.016.01_NORD-100_Input_Output_System.md#page-34)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + step table + element table + one PlantUML activity diagram (one path: the picture shows only this direction). No WaveDrom: ND prints no signal timing here. No phases: ND names none in these pictures, so there are no phase colours.

## The original

![Scan of the drawing on PDF page 34](./p34-fig-u2.scan.png)

## Phases

ND names no phases in this picture, so there are no phase colours.

## Step table

🔹n = step number, the same number as the blue pills in the drawing and the [n] in the activity diagram.

| # | Who | What happens | ND text / mark (verbatim) | Source |
|---|---|---|---|---|
| 🔹1 | CPU | IOXT sits in the instruction register; the T register, loaded before by LDT, holds the device register address, bit 0 = 0 (even). The IOXT box has no line in the drawing. | IOXT; Instruction register; T register: even device register address; x x ... x 0 | p34; LDT text p33 |
| 🔹2 | CPU -> I/O system | The address goes across the CPU / I/O SYSTEM line and picks out one register on a device. | solid arrow, filled head, into the box "Specified I/O device register" | p34 |
| 🔹3 | I/O system -> CPU | Input (address even): the content of that register is loaded into the A register. | line from the top edge of the device register box (no dot), up, left across the dashed line, down into A REGISTER, filled head | p34; text p34 |

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | title | IOXT Input: | Name of the picture | italic, above | p34 |
| 2 | divider | CPU \| I/O SYSTEM | Splits the CPU side (left) from the I/O system (right) | dashed vertical line; labels at the bottom and again at the top | p34 |
| 3 | register box | A REGISTER | CPU A register | plain box | p34 |
| 4 | word box | x x ... x 0 | The T register; numbers 15 and 1 0 above | plain box, label under it | p34 |
| 5 | box | IOXT | The IOXT instruction; label under it: "Instruction register" | plain box, no line to or from it | p34 |
| 6 | register box |  | The selected register on the device (empty box); label under it | plain box, right side | p34 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 34](./p34-fig-u2.flow.svg)

## Activity diagram

![Activity diagram](./p34-fig-u2.plantuml-in.svg)

Source: [p34-fig-u2.plantuml-in.puml](./p34-fig-u2.plantuml-in.puml)

## What the drawings cannot show exactly like ND

- Views made: SVG + step table + element table + one PlantUML activity diagram (one path: the picture shows only this direction). No WaveDrom: ND prints no signal timing here. No phases: ND names none in these pictures, so there are no phase colours.
- The line lengths and box sizes are copied by eye; ND drew no scale.
- The blue numbered pills are ours; ND has none.

## Open and inferred points

- OPEN: here the line to the A register starts at the top edge of the device register box with no dot; in the IOX input picture above it starts at a dot inside the box. Drawn as printed.
- OPEN: the IOXT box has no line to anything. The picture does not show how IOXT makes the CPU use T; the text (p33) only says T is loaded before IOXT.

## Checked

- Checked against PDF page 34 (rendered at 400 dpi, details at higher zoom).

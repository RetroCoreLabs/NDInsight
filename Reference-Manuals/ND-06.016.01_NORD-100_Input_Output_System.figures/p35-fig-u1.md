# PDF page 35: IOX output: odd device register address, A to register (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 35 (printed I-3-5).
Back to the manual: [page 35](../ND-06.016.01_NORD-100_Input_Output_System.md#page-35)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + step table + element table + one PlantUML activity diagram (one path: the picture shows only this direction). No WaveDrom: ND prints no signal timing here. No phases: ND names none in these pictures, so there are no phase colours.

## The original

![Scan of the drawing on PDF page 35](./p35-fig-u1.scan.png)

## Phases

ND names no phases in this picture, so there are no phase colours.

## Step table

🔹n = step number, the same number as the blue pills in the drawing and the [n] in the activity diagram.

| # | Who | What happens | ND text / mark (verbatim) | Source |
|---|---|---|---|---|
| 🔹1 | CPU | The IOX instruction holds the device register address in bits 10-0; bit 0 is 1 (odd). | IOX \| x x............ .....x 1; Odd device register address | p35 |
| 🔹2 | CPU -> I/O system | The address goes across the CPU / I/O SYSTEM line and picks out one register on a device. | solid arrow, filled head, into the box "Specified I/O device register" | p35 |
| 🔹3 | CPU -> I/O system | Output (address odd): the A register is written into that register. | line from a dot inside A REGISTER, up, right across the dashed line, down into the device register box, filled head | p35; text p35 |

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | title | IOX Output: | Name of the picture | italic, above | p35 |
| 2 | divider | CPU \| I/O SYSTEM | Splits the CPU side (left) from the I/O system (right) | dashed vertical line; labels at the bottom | p35 |
| 3 | register box | A REGISTER | CPU A register | plain box | p35 |
| 4 | word box | IOX \| x ... x 1 | The IOX instruction; divider after bit 11; numbers 15, 11 10 9, 1 0 above | box with one divider; no brace, label under it | p35 |
| 5 | register box |  | The selected register on the device (empty box); label under it | plain box, right side | p35 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 35](./p35-fig-u1.flow.svg)

## Activity diagram

![Activity diagram](./p35-fig-u1.plantuml-out.svg)

Source: [p35-fig-u1.plantuml-out.puml](./p35-fig-u1.plantuml-out.puml)

## What the drawings cannot show exactly like ND

- Views made: SVG + step table + element table + one PlantUML activity diagram (one path: the picture shows only this direction). No WaveDrom: ND prints no signal timing here. No phases: ND names none in these pictures, so there are no phase colours.
- The line lengths and box sizes are copied by eye; ND drew no scale.
- The blue numbered pills are ours; ND has none.

## Open and inferred points

- OPEN: the dot sits inside A REGISTER just right of the text; it marks where the data leaves A. No label.

## Checked

- Checked against PDF page 35 (rendered at 400 dpi, details at higher zoom).

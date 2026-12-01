# PDF page 34: IOX input: even device register address, register to A (no figure number in ND's manual)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 34 (printed I-3-4).
Back to the manual: [page 34](../ND-06.016.01_NORD-100_Input_Output_System.md#page-34)

ND printed no figure number and no caption for this drawing, so this page is named after the PDF page (u = unnumbered).

How to read this page: the scan is the authority. The tables say what each part is; the drawings show the same thing.
Views made: SVG + step table + element table + one PlantUML activity diagram (one path: the picture shows only this direction). No WaveDrom: ND prints no signal timing here. No phases: ND names none in these pictures, so there are no phase colours.

## The original

![Scan of the drawing on PDF page 34](./p34-fig-u1.scan.png)

## Phases

ND names no phases in this picture, so there are no phase colours.

## Step table

🔹n = step number, the same number as the blue pills in the drawing and the [n] in the activity diagram.

| # | Who | What happens | ND text / mark (verbatim) | Source |
|---|---|---|---|---|
| 🔹1 | CPU | The IOX instruction holds the device register address in bits 10-0; bit 0 is 0 (even). | IOX \| x x x .............. .... ..x 0; even device register address (bit 0 = "0") | p34 |
| 🔹2 | CPU -> I/O system | The address goes across the CPU / I/O SYSTEM line and picks out one register on a device. | solid arrow, filled head, into the box "specified I/O device register" | p34 |
| 🔹3 | I/O system -> CPU | Input (address even): the content of that register is loaded into the A register. | line from a dot inside the device register box, up, left across the dashed line, down into A REGISTER, filled head | p34; text p34 |

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | title | IOX Input: | Name of the picture | italic, above | p34 |
| 2 | divider | CPU \| I/O SYSTEM | Splits the CPU side (left) from the I/O system (right) | dashed vertical line; labels at the bottom | p34 |
| 3 | register box | A REGISTER | CPU A register | plain box | p34 |
| 4 | word box | IOX \| x ... x 0 | The IOX instruction; divider after bit 11; numbers 15, 11 10 9, 1 0 above | box with one divider; brace under the address part | p34 |
| 5 | register box |  | The selected register on the device (empty box); label under it | plain box, right side | p34 |

## Drawing (redrawn from the scan)

![Redrawn drawing, PDF page 34](./p34-fig-u1.flow.svg)

## Activity diagram

![Activity diagram](./p34-fig-u1.plantuml-in.svg)

Source: [p34-fig-u1.plantuml-in.puml](./p34-fig-u1.plantuml-in.puml)

## What the drawings cannot show exactly like ND

- Views made: SVG + step table + element table + one PlantUML activity diagram (one path: the picture shows only this direction). No WaveDrom: ND prints no signal timing here. No phases: ND names none in these pictures, so there are no phase colours.
- The line lengths and box sizes are copied by eye; ND drew no scale.
- The blue numbered pills are ours (they point to the step table); ND has none.

## Open and inferred points

- OPEN: the dot inside the device register box (where the line to A starts) has no label; it marks where the data leaves the register.

## Checked

- Checked against PDF page 34 (rendered at 400 dpi, details at higher zoom).

# Example 2: PIE and PID together give the running level PL = 12

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 68 (ND page I-4-4).
Back to the manual: [page 68](../ND-06.016.01_NORD-100_Input_Output_System.md#page-68)

The picture belongs to "Example 2:" on p68. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG and element table. A register picture: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of p68 figure](./p68-fig-u2.scan.png)

## Element table

🔹n = step number, the same number as in the drawings. The numbers mark the parts in the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | register + bit numbers | 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0 / 0 1 1 1 1 1 0 0 0 0 0 1 1 0 1 1 / PIE | PIE, the same value as Example 1 (076033 octal) | numbers above, box, label right | p68 |
| 🔹2 | register + bit numbers | 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0 / 0 0 0 1 1 1 0 0 0 0 0 0 1 0 0 1 / PID | PID: levels 12, 11, 10, 3 and 0 are active | numbers above, box, label right | p68 |
| 🔹3 | arrow | - | Bit 12 of both registers: a vertical line under PIE bit 12 with an arrowhead up into PIE and an arrowhead down towards PID bit 12; a dot in the middle | double-headed vertical arrow with a junction dot | p68 |
| 🔹4 | arrow + result | PL = 12 | From the dot a line goes right to "PL = 12": the running level | filled arrowhead | p68 |
| 🔹5 | word | and | Small word above the right end of the PID header (above the "0") | small type | p68 |

- Checked against the text under the picture: the highest bit that is 1 in both PIE and PID is 12, so level 12 runs; levels 11, 10, 3 and 0 wait.

## Drawing (redrawn from the scan)

![p68 figure redrawn](./p68-fig-u2.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: a register picture with no steps and no timing.

## Open and inferred points

- OPEN: where the word "and" belongs. It is printed small, above the "0" of the PID bit numbers, under "PL = 12". It reads like "PIE and PID give PL = 12", but its place on the page does not show that for sure.

## Checked

- Checked against PDF page 68 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

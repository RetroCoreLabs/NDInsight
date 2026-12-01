# Example 1: the PIE register after LDA (76033 / TRR PIE

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 68 (ND page I-4-4).
Back to the manual: [page 68](../ND-06.016.01_NORD-100_Input_Output_System.md#page-68)

The picture belongs to "Example 1:" on p68; the two program lines above it ("LDA (76033 % 76033 → A" and "TRR PIE % A → PIE") are real text, not part of the figure. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG and element table. A register picture: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of p68 figure](./p68-fig-u1.scan.png)

## Element table

🔹n = step number, the same number as in the drawings. The numbers mark the parts in the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | bit numbers | 15 14* 13 12 11 10 9 8 7 6 5 4 3 2 1 0 | Bit positions = program levels. The star on 14 points to the footnote "* Level 14 requires speical attention" (spelling as printed). | a small mark before the "1" (looks like "_1"): a speck, not a sign | p68 |
| 🔹2 | register contents | 0 1 1 1 1 1 0 0 0 0 0 1 1 0 1 1 | The value 076033 (octal) loaded into PIE. Checked: 076033 octal is exactly this bit pattern. | one long box | p68 |
| 🔹3 | label | PIE | The priority interrupt enable register | to the right of the box | p68 |

- The text under the picture says interrupt is enabled on levels 0, 1, 3, 4, 10, 11, 12, 13, 14*; that matches the 1 bits.

## Drawing (redrawn from the scan)

![p68 figure redrawn](./p68-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: a register picture with no steps and no timing.

## Checked

- Checked against PDF page 68 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

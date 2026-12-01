# The IDENT instruction format: IDENT in bits 15-6, the level PL in bits 5-0

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 74 (ND page I-4-10).
Back to the manual: [page 74](../ND-06.016.01_NORD-100_Input_Output_System.md#page-74)

The picture is under "Ident Instruction Format" and the line "IDENT PL xx % 10 ≤ xx ≤ 13" in section I.4.5.3 on p74. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG and element table. A bit format: no steps, no paths, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of p74 figure](./p74-fig-u1.scan.png)

## Element table

🔹n = step number, the same number as in the drawings. The numbers mark the parts in the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | field | 15 ... IDENT | Bits 15 to 6: the IDENT operation code | "15" at the top left, with the box's top line running under it | p74 |
| 🔹2 | field edge | 6 5 | Border between bit 6 and bit 5 | numbers printed close together over the dividing line | p74 |
| 🔹3 | field | PL ... 0 | Bits 5 to 0: the program level to search | "0" at the top right | p74 |
| 🔹4 | brace + note | Specified by programmer | The PL field is written by the programmer | brace under the PL field only | p74 |

- The line above the picture gives the allowed values: "IDENT PL xx % 10 ≤ xx ≤ 13".
- The bit pattern of the IDENT code itself is not given on this page.

## Drawing (redrawn from the scan)

![p74 figure redrawn](./p74-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: a bit format with no steps and no timing.

## Open and inferred points

- OPEN: the IDENT opcode bits are not printed here; this page only names the field.

## Checked

- Checked against PDF page 74 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

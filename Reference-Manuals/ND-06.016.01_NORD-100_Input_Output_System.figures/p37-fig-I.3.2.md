# Figure I.3.2 - Instruction IOXT Address Range

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 37 (printed I-3-7).
Back to the manual: [page 37](../ND-06.016.01_NORD-100_Input_Output_System.md#page-37)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. An address-range picture: no steps or signals in time, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.3.2](./p37-fig-I.3.2.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | bit numbers | 15 14 13 12 11 10 9 8 . . . . . 0 | Bit numbers over the 16-bit T register | small text above the word | Fig. I.3.2 p37 |
| 🔹2 | brace + label | Device register address in Tregister | Covers all 16 bits (spelling 'Tregister' as printed) | brace above the whole word, tip up | Fig. I.3.2 p37 |
| 🔹3 | field borders | - | Borders 15/14, 14/13, 13/12 dashed; 12/11 SOLID; 11/10, 10/9, 9/8 dashed | dashed and solid vertical lines | Fig. I.3.2 p37 |
| 🔹4 | field | C | Bit 10, the C bit (as in Fig. I.3.1) | C written close to the 10/9 border | Fig. I.3.2 p37 |
| 🔹5 | field | x x x . . . . . x | Bits 8-0: any value | x marks and dots | Fig. I.3.2 p37 |
| 🔹6 | brace + line | - | Brace under bits 9-0, line down; it becomes the vertical line all six rows join | brace tip down, thin vertical line | Fig. I.3.2 p37 |
| 🔹7 | code row | 0 0 0 0 0 0 x | Bits 15-9 = 000000x | seven columns of digits | Fig. I.3.2 p37 |
| 🔹8 | code row | 0 0 0 0 0 1 x | Bits 15-9 = 000001x | seven columns | Fig. I.3.2 p37 |
| 🔹9 | code range | 0 0 0 0 1 0 x . . . 0 1 1 1 1 1 x | From 000010x to 011111x | two rows with dots, closing brace on the right | Fig. I.3.2 p37 |
| 🔹10 | code row | 1 0 0 0 0 0 0 | Bits 15-9 = 1000000 | seven columns | Fig. I.3.2 p37 |
| 🔹11 | code range | 1 0 0 0 0 0 1 . . . 1 0 0 0 1 1 1 | From 1000001 to 1000111 | two rows with dots, closing brace | Fig. I.3.2 p37 |
| 🔹12 | code range | 1 0 0 1 0 0 0 . . . 1 1 1 1 1 1 1 | From 1001000 to 1111111. Second digit of the first row printed like a bold 'D' | two rows with dots, closing brace | Fig. I.3.2 p37 |
| 🔹13 | box | NORSK DATA INTERFACES | 0 - 1777 octal | box with brace on the left | Fig. I.3.2 p37 |
| 🔹14 | box | CUSTOMER INTERFACES | 2000 - 3777 octal ('INTERFACES' printed bold) | box with brace | Fig. I.3.2 p37 |
| 🔹15 | box | ILLEGAL | 4000 - 77777 octal | box with DASHED side lines | Fig. I.3.2 p37 |
| 🔹16 | box | SYSTEM CONTROL REGISTERS | 100000 - 100777 octal | box with brace | Fig. I.3.2 p37 |
| 🔹17 | box | RESERVED | 101000 - 107777 octal | box with brace | Fig. I.3.2 p37 |
| 🔹18 | box | NORSK DATA INTERFACES | 110000 - 177777 octal | box with brace | Fig. I.3.2 p37 |
| 🔹19 | address scale | Addresses 0 . . 1777(8) 2000(8) 3777(8) 4000(8) 77777(8) 100000(8) 100777(8) 101000(8) 107777(8) 110000(8) 177777(8) | Octal limits at the box borders; each border line runs out to the right | numbers with subscript 8 | Fig. I.3.2 p37 |
| 🔹20 | arrows | - | Each row: line to the vertical, junction DOT, arrowhead just after the dot, arrowhead at the brace of its box | 6 rows, filled heads, dots | Fig. I.3.2 p37 |

## Drawing (redrawn from the scan)

![Fig. I.3.2 redrawn](./p37-fig-I.3.2.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. An address-range picture: no steps or signals in time, so no PlantUML and no WaveDrom.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- The second digit of the first row of the last range looks like a bold 'D'. Read as 0 (it must be 0 for 110000 octal), so INFERRED.
- The bit labels and the field borders do not line up exactly on the scan; drawn one bit per field.

## Checked

- Checked against PDF page 37 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

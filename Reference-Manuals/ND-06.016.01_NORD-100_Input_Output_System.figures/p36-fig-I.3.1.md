# Figure I.3.1 - IOX Instruction Address Range

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 36 (printed I-3-6).
Back to the manual: [page 36](../ND-06.016.01_NORD-100_Input_Output_System.md#page-36)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. An address-range picture: no steps or signals in time, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.3.1](./p36-fig-I.3.1.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | bit numbers | 15   11 10   9   0 | Bit numbers over the 16-bit IOX instruction word | small text above the word | Fig. I.3.1 p36 |
| 🔹2 | brace + label | Device register address | Covers bits 10-0: the device register address is the low 11 bits of the IOX instruction | brace above bits 10-0, tip up, label above | Fig. I.3.1 p36 |
| 🔹3 | field | IOX | Bits 15-11: the IOX operation code | solid box | Fig. I.3.1 p36 |
| 🔹4 | field | C | Bit 10. Solid line on its left, DASHED line on its right (to bits 9-0) | solid left border, dashed right border | Fig. I.3.1 p36 |
| 🔹5 | field | x x x x . . . . . . x x | Bits 9-0: any value | x marks and dots | Fig. I.3.1 p36 |
| 🔹6 | brace + line | - | Brace under bits 9-0 with a vertical line down through both rows | brace tip down, thin vertical line | Fig. I.3.1 p36 |
| 🔹7 | dotted line | - | Dots from the C field down to the two C value labels | dotted vertical line | Fig. I.3.1 p36 |
| 🔹8 | arrow row | C = "0" | Line from the label, arrowhead at the vertical line, then on to an arrowhead at the upper brace: C = 0 gives the Norsk Data range | two filled arrowheads, no junction dot | Fig. I.3.1 p36 |
| 🔹9 | arrow row | C = "1" | Same for C = 1: gives the customer range | two filled arrowheads, no junction dot | Fig. I.3.1 p36 |
| 🔹10 | box | ADDRESSES DEFINED BY NORSK DATA DESIGNED INTERFACES | Addresses 0 - 1777 octal | upper half of a tall box | Fig. I.3.1 p36 |
| 🔹11 | box | ADDRESSES LEFT OPEN FOR CUSTOMER DESIGNED INTERFACES | Addresses 2000 - 3777 octal | lower half; the dividing line runs out to the right past the box | Fig. I.3.1 p36 |
| 🔹12 | address scale | ADDRESS 0 . . . 1777(8) 2000(8) . . . 3777(8) | Address numbers at the right of the box (octal) | column of numbers and dots | Fig. I.3.1 p36 |
| 🔹13 | braces | - | One brace left of each box half, tip pointing left at the arrow | two vertical braces | Fig. I.3.1 p36 |

## Drawing (redrawn from the scan)

![Fig. I.3.1 redrawn](./p36-fig-I.3.1.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. An address-range picture: no steps or signals in time, so no PlantUML and no WaveDrom.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- None. All marks are readable at 400 dpi.

## Checked

- Checked against PDF page 36 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# Figure I.3.3 - Device Register Address Calculation - Illustration

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 39 (printed I-3-9).
Back to the manual: [page 39](../ND-06.016.01_NORD-100_Input_Output_System.md#page-39)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. An address-format picture: no steps or signals in time, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.3.3](./p39-fig-I.3.3.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | label | IOX | Free label above the IOX word | plain text, top left | Fig. I.3.3 p39 |
| 🔹2 | bit numbers | 15   11 10 9   0 | Bit numbers over the IOX word | small text | Fig. I.3.3 p39 |
| 🔹3 | field | IOX | Bits 15-11: IOX operation code | box | Fig. I.3.3 p39 |
| 🔹4 | field | 0 | Bit 10 = 0 (the C bit, Norsk Data range) | narrow box | Fig. I.3.3 p39 |
| 🔹5 | field | DEV. NO. | Device number part of the address | box | Fig. I.3.3 p39 |
| 🔹6 | field | REG. NO.* | Register number part; the asterisk refers to note 16 | box | Fig. I.3.3 p39 |
| 🔹7 | line + arrow | Device Number | From the brace over DEV. NO. up and right, arrowhead at the top of the register box: the device number picks the first register of the group | filled arrowhead | Fig. I.3.3 p39 |
| 🔹8 | line + arrow | - | From the brace over REG. NO. up and right to an arrowhead at the brace left of the register box: the register number picks one register in the group | filled arrowhead | Fig. I.3.3 p39 |
| 🔹9 | brace | - | Brace left of the register box, tip left | vertical brace | Fig. I.3.3 p39 |
| 🔹10 | box | Registers assigned one I/O interface | The register group of one interface | box; both side lines dashed in the middle | Fig. I.3.3 p39 |
| 🔹11 | scale | Reg. No. 0 . . . 3(8) to 17(8) | Register numbers in the group: 0 up to 3 or up to 17 octal (4 to 16 registers) | numbers right of the box | Fig. I.3.3 p39 |
| 🔹12 | label | or IOXT | The same address in an IOXT T register | plain text | Fig. I.3.3 p39 |
| 🔹13 | dashed lines | - | Three dashed verticals from the IOX word down to the IOXT word at bit 9 left edge, the DEV/REG border and bit 0 | dashed | Fig. I.3.3 p39 |
| 🔹14 | bit numbers | 15 14 13 12 11   10   9   0 | Bit numbers over the IOXT word | small text | Fig. I.3.3 p39 |
| 🔹15 | word | 0 0 0 0 0 0 \| DEV. NO. \| REG.NO.* | IOXT form: bits 15-10 all zero, then DEV. NO. and REG.NO. | box with three fields | Fig. I.3.3 p39 |
| 🔹16 | note | The field REG. NO. may be from 2 to 4 bits depending on the numbers of registers assigned the specified device. | Explains the asterisk | small text right of the IOX word | Fig. I.3.3 p39 |

## Drawing (redrawn from the scan)

![Fig. I.3.3 redrawn](./p39-fig-I.3.3.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. An address-format picture: no steps or signals in time, so no PlantUML and no WaveDrom.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- The bit where DEV. NO. ends and REG. NO. starts is not printed; it moves with the number of registers (2 to 4 REG. NO. bits, note on the figure).

## Checked

- Checked against PDF page 39 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

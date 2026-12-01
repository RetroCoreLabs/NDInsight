# Figure I.4.3 - NORD-100 External Interrupt Handling

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 72 (printed I-4-8).
Back to the manual: [page 72](../ND-06.016.01_NORD-100_Input_Output_System.md#page-72)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. A block diagram of the level logic: ND gives no order of steps and no signal timing for it, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.4.3](./p72-fig-I.4.3.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | register | PIE 15 14 13 12 11 10 | Enable register, bits 15-10 shown; torn bottom (lower bits not drawn) | tall 3-D bar, torn end | Fig. I.4.3 p72 |
| 🔹2 | register | PID 15 14 13 12 11 10 | Detect register, bits 15-10 shown; torn bottom | tall 3-D bar, torn end | Fig. I.4.3 p72 |
| 🔹3 | input | A-REG. | A register into PIE: one vertical line with an arrow into each bit 15-10 (loaded by program) | line with 6 filled heads | Fig. I.4.3 p72 |
| 🔹4 | input | A-REG. | A register line up along the right side of PID (PID can also be set by program) | vertical line, arrow up from the label | Fig. I.4.3 p72 |
| 🔹5 | interrupt line | OPTION | Line into PID bit 15 | line, slanted end, filled arrowhead | Fig. I.4.3 p72 |
| 🔹6 | interrupt line | INTERNAL * INTERRUPT | Line into PID bit 14 (asterisk = footnote 22) | line, slanted end, arrowhead | Fig. I.4.3 p72 |
| 🔹7 | interrupt line | REAL TIME CLOCK. | Line into PID bit 13 | line, slanted end, arrowhead | Fig. I.4.3 p72 |
| 🔹8 | interrupt line | INPUT DEVICE | Line into PID bit 12 | line, slanted end, arrowhead | Fig. I.4.3 p72 |
| 🔹9 | interrupt line | MASS STORAGE | Line into PID bit 11 | line, slanted end, arrowhead | Fig. I.4.3 p72 |
| 🔹10 | interrupt line | OUTPUT DEVICE | Line into PID bit 10 | line, slanted end, arrowhead | Fig. I.4.3 p72 |
| 🔹11 | mark | - | Under each PID input 14-10: a short slanted line ending in a dot | small mark, meaning not printed | Fig. I.4.3 p72 |
| 🔹12 | brace | EXTERNAL INTERRUPTS | Groups the six interrupt lines | brace on the right | Fig. I.4.3 p72 |
| 🔹13 | gates | AND (6) | One AND per level, in a staircase; bit n of PIE and bit n of PID go to AND n (lines meet at the top of each box) | six small 3-D boxes, only the lowest labelled AND, wavy break on its left | Fig. I.4.3 p72 |
| 🔹14 | lines | - | AND outputs down into PRIORITY ENCODER | thin faint lines, small arrowheads | Fig. I.4.3 p72 |
| 🔹15 | output | Enabled Level Detection | A line taken from the lowest AND output across to the right | filled arrowhead | Fig. I.4.3 p72 |
| 🔹16 | block | PRIORITY ENCODER | Wavy break on the left (more levels not drawn) | 3-D bar | Fig. I.4.3 p72 |
| 🔹17 | brace | select level with the highest priority | Explains the encoder | brace right of the encoder | Fig. I.4.3 p72 |
| 🔹18 | output | Level with highest priority | Encoder result: a line across to the right, also tapped down into COMPARE | filled arrowhead | Fig. I.4.3 p72 |
| 🔹19 | register | CURRENT LEVEL | Fed by four encoder output lines | 3-D bar | Fig. I.4.3 p72 |
| 🔹20 | block | COMPARE ≠ | Compares the new level (left input) with CURRENT LEVEL (right input, from a line joining the current level outputs) | 3-D box | Fig. I.4.3 p72 |
| 🔹21 | outputs | Register select bits (PL0-3) | Four outputs of CURRENT LEVEL | four arrows into a brace | Fig. I.4.3 p72 |
| 🔹22 | output | DIFF = INTERRUPT | COMPARE output: a difference means an interrupt | line, label, arrow down | Fig. I.4.3 p72 |
| 🔹23 | footnote | * Internal interrupt LEVEL 14 NO CONNECT error, IOX-timeout is one source. | Footnote for INTERNAL INTERRUPT | text below | Fig. I.4.3 p72 |

## Drawing (redrawn from the scan)

![Fig. I.4.3 redrawn](./p72-fig-I.4.3.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. A block diagram of the level logic: ND gives no order of steps and no signal timing for it, so no PlantUML and no WaveDrom.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- Which line feeds which PID bit: each label sits above its line, and each line's slanted end goes to the bit one row lower than the label's line. Read as OPTION->15, INTERNAL INTERRUPT->14, REAL TIME CLOCK->13, INPUT DEVICE->12, MASS STORAGE->11, OUTPUT DEVICE->10. That matches Fig. I.4.2 and the text on page 71, so the reading is INFERRED but checked. (The OCR text shifted them by one level.)
- The short slanted line with a dot under PID inputs 14-10 is not explained. OPEN.
- The thin lines from the AND gates and from the encoder are faint on the scan; whether they are dashed cannot be told. Drawn thin solid. OPEN.
- Footnote says level 14 is internal interrupt with NO CONNECT error as one source; page 71 calls level 14 'power failure'. Drawn as printed; OPEN.

## Checked

- Checked against PDF page 72 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

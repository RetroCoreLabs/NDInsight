# Figure I.4.1 - External Interrupt System

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 67 (printed I-4-3).
Back to the manual: [page 67](../ND-06.016.01_NORD-100_Input_Output_System.md#page-67)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. A block diagram of registers and buses: ND gives no order of steps and no signal timing for it, so no PlantUML and no WaveDrom. The page is printed sideways; the scan crop is turned upright.

## The original

![Scan of Fig. I.4.1](./p67-fig-I.4.1.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | register | PIE | Priority Interrupt Enable, 16 bits | block with dark right edge | Fig. I.4.1 p67 |
| 🔹2 | register | PID | Priority Interrupt Detect, 16 bits | block with dark right edge | Fig. I.4.1 p67 |
| 🔹3 | register | M P I D S | Small register between IDB and PID, letters stacked. Not explained in the legend | narrow block with dark edge | Fig. I.4.1 p67 |
| 🔹4 | bus | IDB | IDB <-> PIE, both ways | double line, hollow heads at both ends | Fig. I.4.1 p67 |
| 🔹5 | bus width | 16 | PIE -> AND, 16 lines | circle on the bus | Fig. I.4.1 p67 |
| 🔹6 | bus width | 16 | PID -> AND, 16 lines | circle | Fig. I.4.1 p67 |
| 🔹7 | lines | Hardware Interrupts | One line splitting into four small arrows into PID (levels set by hardware) | thin line, 4 small filled heads | Fig. I.4.1 p67 |
| 🔹8 | gate | A N D | PIE AND PID, bit by bit | block | Fig. I.4.1 p67 |
| 🔹9 | bus width | 16 | AND -> Priority Encoder | circle, hollow head | Fig. I.4.1 p67 |
| 🔹10 | block | Priority Encoder | Picks the highest active level | large block | Fig. I.4.1 p67 |
| 🔹11 | bus width | PK 4 | Priority code, 4 lines, into PIL | circle labelled PK; branch point (black square) after it | Fig. I.4.1 p67 |
| 🔹12 | register | P I L | Program level | block | Fig. I.4.1 p67 |
| 🔹13 | bus | - | Branch of PK down and right into the lower input of Compare | double line, hollow head | Fig. I.4.1 p67 |
| 🔹14 | bus width | 4 | PIL -> Level Control, 4 lines; branch point (black square) before it | circle, hollow head, label 'Level Control' | Fig. I.4.1 p67 |
| 🔹15 | register | P V L | Previous program level, fed from the PIL branch | block | Fig. I.4.1 p67 |
| 🔹16 | bus | IDB | PVL -> IDB | double line, hollow head | Fig. I.4.1 p67 |
| 🔹17 | block | Compare | Compares PIL with PK (upper input from PIL branch, lower from PK branch) | block | Fig. I.4.1 p67 |
| 🔹18 | line | Fetch | Fetch signal into the second AND | thin line, small filled head | Fig. I.4.1 p67 |
| 🔹19 | line | ION | ION signal into the second AND | thin line, small filled head | Fig. I.4.1 p67 |
| 🔹20 | gate | A N D | Compare result AND Fetch AND ION | block, three inputs | Fig. I.4.1 p67 |
| 🔹21 | output | Pointer to Microprogram for change of program level | AND output | thin arrow, small head | Fig. I.4.1 p67 |
| 🔹22 | legend | Fetch: Instruction fetch / IDB: Internal Data Bus / ION: Interrupt System Active / PID: Priority Interrupt Detect / PIE: Priority Interrupt Enable / PK: Priority Code / PIL: Program Level / PVL: Previous Program Level | Legend under the drawing | two text columns | Fig. I.4.1 p67 |

## Drawing (redrawn from the scan)

![Fig. I.4.1 redrawn](./p67-fig-I.4.1.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. A block diagram of registers and buses: ND gives no order of steps and no signal timing for it, so no PlantUML and no WaveDrom. The page is printed sideways; the scan crop is turned upright.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- What the small register 'M P I D S' is, is not in the legend. The letters are read as M, P, I, D, S (the P is half covered). OPEN.
- The width of the PIL -> PVL and PIL -> Compare branches is not marked; drawn as the same 4-line bus (INFERRED from the circle on Level Control).
- The Compare output line has a small filled arrowhead into the AND; read at 400 dpi.

## Checked

- Checked against PDF page 67 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

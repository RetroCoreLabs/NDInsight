# Figure I.4.2 - (no title printed) NORD-100 interrupt level assignment under SINTRAN III

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 70 (printed I-4-6).
Back to the manual: [page 70](../ND-06.016.01_NORD-100_Input_Output_System.md#page-70)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. A table-like picture of levels: no steps or signals, so no PlantUML and no WaveDrom. ND prints only 'Figure I.4.2', no title; the name used here comes from section I.4.3's heading.

## The original

![Scan of Fig. I.4.2](./p70-fig-I.4.2.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | level numbers | 15 ... 0 | Program levels, one row each, numbers on the left | column of numbers | Fig. I.4.2 p70 |
| 🔹2 | row | Extremely fast user interrupts | Level 15 | row | Fig. I.4.2 p70 |
| 🔹3 | row | Internal interrupts | Level 14 | row | Fig. I.4.2 p70 |
| 🔹4 | row | Real-time clock | Level 13 | row | Fig. I.4.2 p70 |
| 🔹5 | row | Input devices | Level 12 | row | Fig. I.4.2 p70 |
| 🔹6 | row | Mass storage devices | Level 11 | row | Fig. I.4.2 p70 |
| 🔹7 | row | Output devices | Level 10 | row | Fig. I.4.2 p70 |
| 🔹8 | field | Direct tasks | Levels 9-5 share one field; short marks at 9, 8, 7, 6; the text sits at level 7 | one tall field with short ticks | Fig. I.4.2 p70 |
| 🔹9 | row | I/O Monitor calls | Level 4 | row | Fig. I.4.2 p70 |
| 🔹10 | row | SINTRAN III Monitor | Level 3 | row | Fig. I.4.2 p70 |
| 🔹11 | row | Direct Task | Level 2 | row | Fig. I.4.2 p70 |
| 🔹12 | row | Real-time and Background | Level 1 | row | Fig. I.4.2 p70 |
| 🔹13 | row | Idle Loop | Level 0 (printed 'Idle Loop') | row | Fig. I.4.2 p70 |

## Drawing (redrawn from the scan)

![Fig. I.4.2 redrawn](./p70-fig-I.4.2.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. A table-like picture of levels: no steps or signals, so no PlantUML and no WaveDrom. ND prints only 'Figure I.4.2', no title; the name used here comes from section I.4.3's heading.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- Level 2 says 'Direct Task' but the text under the figure says SINTRAN III uses levels 0, 1, 3, 4 and 10-14 (not 2). Drawn as printed; OPEN.
- The figure has no title, only 'Figure I.4.2'.

## Checked

- Checked against PDF page 70 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

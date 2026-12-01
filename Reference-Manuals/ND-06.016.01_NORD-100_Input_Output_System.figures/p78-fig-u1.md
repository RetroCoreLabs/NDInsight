# Interrupt generation on level 11: interface registers, the AND gate onto BINT11, the PID register and the CPU's three checks

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 78 (ND page I-4-14).
Back to the manual: [page 78](../ND-06.016.01_NORD-100_Input_Output_System.md#page-78)

ND printed the italic title "Interrupt Generation Level 11" above the drawing; it is a title, not a numbered caption. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG, step table, PlantUML (one per path: nothing happens, level change, wait). No WaveDrom: see below.

## The original

![Scan of p78 figure](./p78-fig-u1.scan.png)

ND's title above the drawing: *Interrupt Generation Level 11*

## Phases

ND marks one stretch by name: the brace "HARDWARE DECODED" covers the three diamonds and their four end boxes. That is coloured ⬛ teal (the colour used for HARDWARE DECODED on the other figure pages). Rows 1-8 (interface, bus and the PID register) have no ND name: ⬜ grey.

## Step table

🔹n = step number, the same number as in the drawings. ⬛ = DECODED BY HARDWARE / HARDWARE DECODED (teal in the drawings), ⬜ = no ND phase name (grey).

| # | Phase | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|
| 🔹1 | ⬜ none | interface | Interrupt enable: bit 0 of the control register is 1 (INTEN). The line from it goes left and down to the upper gate input. | INTEN; register with "1" in the bit 0 cell, bit numbers 0, 1, 2 on the right, dashed line, torn break, lower piece; label CONTROL REGISTER under it | p78; text p76: bit 0 (and 1) set in the control register |
| 🔹2 | ⬜ none | interface | Ready for transfer: bit 3 of the status register is 1 (RFT). | bit numbers 0, 1, 2, 3 on the right; "1" in the bit 3 cell; torn break; lower piece; label STATUS REGISTER under it | p78; text p76: RFT = status bit 3 |
| 🔹3 | ⬜ none | interface | What sets RFT on this interface: WCZ from WORD COUNTER, arrow into the bit 3 cell. | WORD COUNTER; WCZ | p78 |
| 🔹4 | ⬜ none | interface | RFT line from bit 3 to the lower gate input. | RFT | p78 |
| 🔹5 | ⬜ none | interface | AND gate: BINT only when both INTEN and RFT are 1. | AND (box with a "<" mark in its left half) | p78; text p53: RFT and control bit 0 give interrupt |
| 🔹6 | ⬜ none | interface -> bus | The gate drives the bus interrupt line for level 11. Arrowhead on the bus signal line. | BINT11 | p78 |
| 🔹7 | ⬜ none | bus -> CPU | The bus line runs down between the two dashed bus edges into the CPU frame: arrowhead at the frame line, a short dashed piece, a second arrowhead. | NORD-100 BUS; IN CPU | p78 |
| 🔹8 | ⬜ none | CPU | PID bit 11 is set: the bit cell holds "1"; the rest of the register is dashed with a torn break. | PID; no bit number printed above the cell | p78 |
| 🔹9 | ⬛ HARDWARE DECODED | CPU | Is the interrupt system on? | ION? | p78; text p76: not noticed unless ION |
| 🔹10 | ⬛ HARDWARE DECODED | CPU | NO: nothing happens (arrow into the box). | NO; DO NOTHING | p78 |
| 🔹11 | ⬛ HARDWARE DECODED | CPU | YES (printed on the line from 9): is level 11 enabled in PIE? | PIE / Bit 11 ="1"  (a speck before "=" on the scan) | p78 |
| 🔹12 | ⬛ HARDWARE DECODED | CPU | NO: nothing happens (arrow into the box). | NO; DO NOTHING | p78 |
| 🔹13 | ⬛ HARDWARE DECODED | CPU | (no YES label printed): is the running level PL already 11 or higher? (≥ is drawn as ">" with a line under it) | PL ≥ 11 | p78; text p68: running level = highest bit set in both PIE and PID |
| 🔹14 | ⬛ HARDWARE DECODED | CPU | NO (PL below 11): change to level 11. ND draws this line WITHOUT an arrowhead. | NO; INITIATE / LEVEL / CHANGE | p78 |
| 🔹15 | ⬛ HARDWARE DECODED | CPU | YES: keep the request; it is served when PL drops below 11. | SAVE INT.REQ. / & WAIT UNTIL / PL < 11 | p78 |

Legend printed in the figure, verbatim:

- WCZ: word counter is zero
- RFT: ready for transfer (bit 3 in status register)

Text around the figure: p76 (I.4.5.5.2) says the interfaces are enabled by setting bit 0 (and 1) in their control registers, and "The following illustrations show how enabled interfaces generate interrupts on the levels 10, 11 and 12."

## Drawing (redrawn from the scan)

![p78 figure redrawn](./p78-fig-u1.flow.svg)

## Activity diagrams

Source (PlantUML): [change](./p78-fig-u1.plantuml-change.puml), [nothing](./p78-fig-u1.plantuml-nothing.puml), [wait](./p78-fig-u1.plantuml-wait.puml).

![Activity diagram: change](./p78-fig-u1.plantuml-change.svg)

![Activity diagram: nothing](./p78-fig-u1.plantuml-nothing.svg)

![Activity diagram: wait](./p78-fig-u1.plantuml-wait.svg)

## What the drawings cannot show exactly like ND

- No timing view. The figure has no time axis and neither it nor the text gives signal timing; a waveform would be invented.
- PlantUML cannot draw a line without an arrowhead: the NO line into the level-change box (row 14) has no arrowhead in ND's figure; the diagram says so in the branch label.
- PlantUML has no registers, gate or bus edges; the interface part is written as boxes with the facts in words (rows 1-8).
- The ≥ sign is drawn by ND as ">" with a line under it; written as ≥ here.
- Compared with level 10: no bit number over the PID cell, no YES label between the PIE and PL diamonds, the brace says "HARDWARE DECODED", the PL diamond has no "IS".

## Open and inferred points

- OPEN: the AND gate symbol is a box split in two with a "<" mark in the left half. It is read as AND from its label; the symbol itself is not the usual ND gate shape.
- OPEN: the torn (wavy) breaks only mean "register continues"; how many bits the registers have is not shown here.
- INFERRED: the step order 1 -> 15 follows the arrows; ND gives no step numbers.

## Checked

- Checked against PDF page 78 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

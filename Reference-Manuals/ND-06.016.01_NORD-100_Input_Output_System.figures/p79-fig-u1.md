# Interrupt generation on level 12: interface registers, the AND gate onto BINT12, the PID register and the CPU's three checks

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 79 (ND page I-4-15).
Back to the manual: [page 79](../ND-06.016.01_NORD-100_Input_Output_System.md#page-79)

ND printed the italic title "Interrupt Generation Level 12" above the drawing; it is a title, not a numbered caption. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG, step table, PlantUML (one per path: nothing happens, level change, wait). No WaveDrom: see below.

## The original

![Scan of p79 figure](./p79-fig-u1.scan.png)

ND's title above the drawing: *Interrupt Generation Level 12*

## Phases

ND marks one stretch by name: the brace "DECODED BY HARDWARE" covers the three diamonds and their four end boxes. That is coloured ⬛ teal (the colour used for HARDWARE DECODED on the other figure pages). Rows 1-8 (interface, bus and the PID register) have no ND name: ⬜ grey.

## Step table

🔹n = step number, the same number as in the drawings. ⬛ = DECODED BY HARDWARE / HARDWARE DECODED (teal in the drawings), ⬜ = no ND phase name (grey).

| # | Phase | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|
| 🔹1 | ⬜ none | interface | Interrupt enable: bit 0 of the control register is 1 (INTEN). The line from it goes left and down to the upper gate input. | INTEN; register with "1" in the top cell, no bit numbers, dashed line, torn break, lower piece; label "Input Control Register" to its right | p79; text p76: bit 0 (and 1) set in the control register |
| 🔹2 | ⬜ none | interface | Ready for transfer: bit 3 of the status register is 1 (RFT). | no bit numbers and no name printed; "1" in a cell part way down (the legend says RFT is bit 3); torn break; lower piece | p79; text p76: RFT = status bit 3 |
| 🔹3 | ⬜ none | interface | What sets RFT on this interface: DA from INPUT DATA REGISTER, arrow into the bit 3 cell. | INPUT DATA REGISTER; DA | p79 |
| 🔹4 | ⬜ none | interface | RFT line from bit 3 to the lower gate input. | RFT | p79 |
| 🔹5 | ⬜ none | interface | AND gate: BINT only when both INTEN and RFT are 1. | AND (box with a "<" mark in its left half) | p79; text p53: RFT and control bit 0 give interrupt |
| 🔹6 | ⬜ none | interface -> bus | The gate drives the bus interrupt line for level 12. Arrowhead on the bus signal line. | BINT12 | p79 |
| 🔹7 | ⬜ none | bus -> CPU | The bus line runs down between the two dashed bus edges into the CPU frame: arrowhead at the frame line, a short dashed piece, a second arrowhead. | NORD-100 BUS; IN CPU | p79 |
| 🔹8 | ⬜ none | CPU | PID bit 12 is set: the bit cell holds "1"; the rest of the register is dashed with a torn break. | PID; "12" printed above the cell | p79 |
| 🔹9 | ⬛ DECODED BY HARDWARE | CPU | Is the interrupt system on? | ION ? | p79; text p76: not noticed unless ION |
| 🔹10 | ⬛ DECODED BY HARDWARE | CPU | NO: nothing happens (arrow into the box). | NO; DO NOTHING | p79 |
| 🔹11 | ⬛ DECODED BY HARDWARE | CPU | YES (printed on the line from 9): is level 12 enabled in PIE? | IS / PIE.BIT 12="1" | p79 |
| 🔹12 | ⬛ DECODED BY HARDWARE | CPU | NO: nothing happens (arrow into the box). | NO; DO NOTHING | p79 |
| 🔹13 | ⬛ DECODED BY HARDWARE | CPU | (no YES label printed): is the running level PL already 12 or higher? (≥ is drawn as ">" with a line under it) | IS / PL ≥ 12 | p79; text p68: running level = highest bit set in both PIE and PID |
| 🔹14 | ⬛ DECODED BY HARDWARE | CPU | NO (PL below 12): change to level 12. ND draws this line WITHOUT an arrowhead. | NO; START LEVEL / CHANGE | p79 |
| 🔹15 | ⬛ DECODED BY HARDWARE | CPU | (no YES label printed): keep the request; it is served when PL drops below 12. | SAVE THE INTER- / RUPT UNTIL / PL < 12 | p79 |

Legend printed in the figure, verbatim:

- DA : Data Available
- RFT : Ready for transfer,bit 3 in status register
- INTEN : Internai enable  (as printed; "Internal"? - see open points)
- PL : Current running level
- BINT12 : Interrupt.request level 12

Text around the figure: p76 (I.4.5.5.2) says the interfaces are enabled by setting bit 0 (and 1) in their control registers, and "The following illustrations show how enabled interfaces generate interrupts on the levels 10, 11 and 12."

## Drawing (redrawn from the scan)

![p79 figure redrawn](./p79-fig-u1.flow.svg)

## Activity diagrams

Source (PlantUML): [change](./p79-fig-u1.plantuml-change.puml), [nothing](./p79-fig-u1.plantuml-nothing.puml), [wait](./p79-fig-u1.plantuml-wait.puml).

![Activity diagram: change](./p79-fig-u1.plantuml-change.svg)

![Activity diagram: nothing](./p79-fig-u1.plantuml-nothing.svg)

![Activity diagram: wait](./p79-fig-u1.plantuml-wait.svg)

## What the drawings cannot show exactly like ND

- No timing view. The figure has no time axis and neither it nor the text gives signal timing; a waveform would be invented.
- PlantUML cannot draw a line without an arrowhead: the NO line into the level-change box (row 14) has no arrowhead in ND's figure; the diagram says so in the branch label.
- PlantUML has no registers, gate or bus edges; the interface part is written as boxes with the facts in words (rows 1-8).
- The ≥ sign is drawn by ND as ">" with a line under it; written as ≥ here.
- Compared with level 10: no bit numbers on the interface registers, the status register has no name, only the first YES label is printed, the boxes read "START LEVEL CHANGE" and "SAVE THE INTER- RUPT UNTIL PL < 12", and the legend adds PL and BINT12.

## Open and inferred points

- OPEN: the AND gate symbol is a box split in two with a "<" mark in the left half. It is read as AND from its label; the symbol itself is not the usual ND gate shape.
- OPEN: the torn (wavy) breaks only mean "register continues"; how many bits the registers have is not shown here.
- INFERRED: the step order 1 -> 15 follows the arrows; ND gives no step numbers.
- OPEN: the legend says "INTEN : Internai enable". The letter after "Interna" looks like "i" on the scan; it is probably "Internal". Page 77 calls INTEN "interrupt enable". Which one ND meant is not settled here; both are kept as printed.
- OPEN: the DA arrow ends a little to the right of the status register, not on a numbered bit; the legend says RFT is bit 3.

## Checked

- Checked against PDF page 79 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

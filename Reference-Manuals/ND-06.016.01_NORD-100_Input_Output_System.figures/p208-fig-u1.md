# Arrangement drawing - FLOPPY AND 4 TERM. INTERFACE (ID.NO. 322610)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 208 (manual page E-6), Section E.2 ARRANGEMENT DRAWINGS EXAMPLES.
Back to the manual: [page 208](../ND-06.016.01_NORD-100_Input_Output_System.md#page-208)

How to read this page: the scan is the authority. The table gives the type printed at each chip place, as read from a 400 dpi render. Unreadable entries are marked OPEN, never guessed.
Views made: chip-place table + SVG redraw of the board with the places. A placement map: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the arrangement drawing 322610](./p208-fig-u1.scan.png)

## What it shows

An arrangement drawing is a map of one card seen from the component side, plug edge to the left (text on page E-2). It shows the FLOPPY AND 4 TERM. INTERFACE card (ID.NO. 322610). The top rows (1-5) hold bus drivers (8835, 8837) and bus logic. Rows 6-16 hold four terminal channels: for each, a 643-1, a pair of 75-150P, an "AMP 53921-1", an OPT (CNY17/III opto-coupler) pair and a 40-pin IM6402 UART (rows 7, 9, 11, 13), plus VP 12/12 parts at 60x-70x. A 4,9152 MHz oscillator is at row 7, 90x. Rows 18-28 hold the floppy part: four "Ami S2114L-1P" (1K x 4 static RAM) at 50x, 74LS245 bus buffers at 30x, and 74LS logic.

## Phases

None. This is a placement map, not a sequence.

## Chip places

Columns: ND prints hole marks 1x, 10x ... 90x across the top and 1y ... 130y down the right, and row numbers 1..28 at the right edge. Chips do not sit in eight fixed columns on this card, so each chip is given under the nearest top mark (INFERRED where it sits between two). Rows 1 (top) to 28 (bottom). "-" = no chip drawn there. "^ (same part)" = covered by a larger part named above or to the left. "*" before or after a type is ND's socket mark.

| Row | 10x | 20x | 30x | 40x | 50x | 60x | 70x | 80x | 90x |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 8837 | 7438 | - | 74LS157 | 74LS32 | - | - | - | - |
| 2 | 8835 | 74S260 | 74LS08 | 74LS02 | 74LS14 | - | RN2 4310B-101-102 | - | - |
| 3 | 8835 | 74LS374 | - | - | 74LS10 | - | 74LS20 | - | - |
| 4 | 8835 | 74LS244 | RN1 4306R-101-102 | 74LS02 | 74LS244 | - | 25LS2521 | - | 00800A * |
| 5 | 8835 | - | - | 74LS374 | 74LS244 | - | 25LS2521 | - | 00900A * |
| 6 | 75154 | 74LS490 | 7438 | 74LS04 | MC14536 | - | - | 74LS74 | - |
| 7 | 643-1 | 2x 75-150P | AMP 53921-1 | IM6402 * [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS670 | 4,9152 MHz |
| 8 | 74LS08 | 2x OPT | 74LS32 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS670 | 4702 * |
| 9 | 643-1 | 2x 75-150P | AMP 53921-1 | IM6402 * [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS259 | 8098 |
| 10 | 75154 | 74LS490 | 74LS14 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS139 | 74LS138 |
| 11 | 74LS266 | 74LS153 | 74LS157 | IM6402 * [covers 2 col x 2 rows] | ^ (same part) | - | 25LS2539 [covers 2 col x 1 rows] | ^ (same part) | 74LS157 |
| 12 | 75154 | 74LS490 | 74LS14 | ^ (same part) | ^ (same part) | - | - | 74LS74 | 74LS00 |
| 13 | 643-1 | 2x 75-150P | AMP 53921-1 | IM6402 * [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS08 | 7489 |
| 14 | 74LS08 | 2x OPT | 74LS32 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS32 | 74LS74 |
| 15 | 643-1 | 2x 75-150P | AMP 53921-1 | 74LS257 | - | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS00 | 74LS157 * |
| 16 | 75154 | 74LS490 | 74LS08 | 74LS257 | - | ^ (same part) | ^ (same part) | 74LS74 | 74LS193 * |
| 17 | - | - | - | - | - | - | - | - | - |
| 18 | RN3 4306R-101-102 | - | RN4 4310R-101-822 [covers 2 col x 1 rows] | ^ (same part) | - | - | 74LS00 | - | - |
| 19 | - | - | 74LS245 | - | Ami S2114L-1P | - | 74LS74 | - | 74LS38 |
| 20 | 74LS240 | - | 74LS245 | - | Ami S2114L-1P | - | 74LS00 | - | - |
| 21 | 74LS00 | - | 74LS374 | - | - | - | 74LS04 | - | - |
| 22 | 74LS173 | - | 74LS245 | - | Ami S2114L-1P | - | 74LS08 | - | - |
| 23 | 8835 | - | 74LS245 | - | Ami S2114L-1P | - | 74LS08 | RN5 4310R-101-822 [covers 2 col x 1 rows] | ^ (same part) |
| 24 | 8835 | - | 00700A * | - | 74LS393 | - | 74LS00 | - | - |
| 25 | 74LS14 | - | - | 74LS10 | 74LS51 | - | 74LS74 | - | 74LS74 |
| 26 | 7438 | - | - | 74LS27 | 74LS74 | - | 74LS08 | - | 74LS32 |
| 27 | 7438 | - | 25LS2538 * | - | 74LS32 | - | 74LS04 | - | 74LS00 |
| 28 | 74LS08 | - | - | 74LS04 | 74LS74 | - | 74LS123 | - | - |

## Other marks on the drawing (as printed)

- Title block: NORSK DATA A.S, TITLE FLOPPY AND 4 TERM. INTERFACE, ID.NO. 322610, CARD PRINT N N.
- Hole marks 1x..90x across the top, 1y..130y down the right, row numbers 1..28 at the right edge.
- Left edge: connector strips "PI96B30P00F00" (C, top), "PI96B32P00F00" (B, middle) and "PI96B32P00F00" (A, bottom).
- Right side: three "EECO 217057 GF" thumbwheel switches TH1 (row 3), TH2 (row 6), TH3 (row 9).
- Transistor "2N3906" (T10) near row 6, 30x.
- Legend: "OPT = CNY17/III", "* = Socket", "R2, 5, 7, 8, 10, 12, 15, 18 560 ohm", "R3, 4, 9, 11, 13, 14, 17, 19: 470 ohm".
- Many small resistors, capacitors and diodes (1N4151, 1N4148) are drawn with names and values; not listed one by one.

## Change record (as printed)

| CORRECTIONS WITHOUT ECO: NO. | DESCRIPTION | DATE / SIGN |
|---|---|---|
| 80-28 | NUMBER OF SOCKETS CHANGED | 14/11/80 / BW |

CORRECTIONS ACCORDING TO ECO: empty. DESIGNED BY PHE - DRAWN BY AL - DATE 04/11/80 - PRINT NO. 3010.

## Drawing (redrawn from the scan)

![Board 322610 redrawn](./p208-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The small parts (resistors, capacitors, diodes, LEDs, test points) and the hole grid are not redrawn; they are listed above where they carry a label.
- Every chip is drawn the same size per place; ND draws 14-, 16-, 20-, 24- and 40-pin outlines at their real size and some chips offset by half a place.

## Open points

- The "column" is the nearest hole mark at the top (10x..90x); chips on this card do not sit in eight fixed columns.
- 5, 90x reads "00900A *" while 4, 90x reads "00800A *" (on 322613 both are 00800A). Drawn as printed.
- 8, 90x reads "4702 *"; the same place on 322613 reads "34702 *". Drawn as printed.
- "75-150P" is printed in pairs in the 20x place; what part this is, the drawing does not say.

## Checked

- Checked against PDF page 208 (rendered at 400 dpi, read in ten tiles, place by place).

# Arrangement drawing - 8-TERMINAL INTERFACE (ID.NO. 322613)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 209 (manual page E-7), Section E.2 ARRANGEMENT DRAWINGS EXAMPLES.
Back to the manual: [page 209](../ND-06.016.01_NORD-100_Input_Output_System.md#page-209)

How to read this page: the scan is the authority. The table gives the type printed at each chip place, as read from a 400 dpi render. Unreadable entries are marked OPEN, never guessed.
Views made: chip-place table + SVG redraw of the board with the places. A placement map: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the arrangement drawing 322613](./p209-fig-u1.scan.png)

## What it shows

An arrangement drawing is a map of one card seen from the component side, plug edge to the left (text on page E-2). It shows the 8-TERMINAL INTERFACE card (ID.NO. 322613). Rows 1-5 are the same bus part as on 322610 (8835/8837 drivers, 25LS2521 comparators, 00800A). Rows 6-16 and again 18-28 are two identical blocks of four terminal channels each: per channel a 643-1, a 75-150P pair, an "AMP 53921-1", an OPT (CNY17/III) pair and a 40-pin "* IM6402" UART, with VP 12/12 parts at 60x-70x and 74LS670/74LS259/8098 at 80x-90x. Eight IM6402 in all.

## Phases

None. This is a placement map, not a sequence.

## Chip places

Columns: ND prints hole marks 1x, 10x ... 90x across the top and 1y ... 130y down the right, and row numbers 1..28 at the right edge. Chips do not sit in eight fixed columns on this card, so each chip is given under the nearest top mark (INFERRED where it sits between two). Rows 1 (top) to 28 (bottom). "-" = no chip drawn there. "^ (same part)" = covered by a larger part named above or to the left. "*" before or after a type is ND's socket mark.

| Row | 10x | 20x | 30x | 40x | 50x | 60x | 70x | 80x | 90x |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 8837 | 7438 | - | 74LS157 | 74LS32 | - | - | - | - |
| 2 | 8835 | 74S?60 (middle digit smudged) OPEN | 74LS08 | 74LS02 | 74LS14 | - | RN2 4310R-101-472 | - | - |
| 3 | 8835 | 74LS374 | - | 74278 | 74LS10 | - | 74LS20 | 74S32 | - |
| 4 | 8835 | 74LS244 | RN1 4306R-101-102 | 74S02 | 74LS244 | - | 25LS2521 | - | 00800A * |
| 5 | 8835 | - | - | 74LS374 | 74LS244 | - | 25LS2521 | - | 00800A * |
| 6 | 75154 | 74LS490 | 7438 | 74LS04 | MC14536 | - | - | 74LS74 | - |
| 7 | 643-1 | 2x 75-150P | AMP 53921-1 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS670 | 4,9152 MHz |
| 8 | 74LS08 | 2x OPT | 74LS32 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS670 | 34702 * |
| 9 | 643-1 | 2x 75-150P | AMP 53921-1 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS259 | 8098 |
| 10 | 75154 | 74LS490 | 74LS14 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS139 | 74LS138 * |
| 11 | 74LS266 | 74LS153 | 74LS157 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | - | 25LS2539 [covers 2 col x 1 rows] | ^ (same part) | 74LS157 |
| 12 | 75154 | 74LS490 | 74LS14 | ^ (same part) | ^ (same part) | - | - | 74LS74 | 74LS00 |
| 13 | 643-1 | 2x 75-150P | AMP 53921-1 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS08 | 7489 |
| 14 | 74LS08 | 2x OPT | 74LS32 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS32 | 74LS74 |
| 15 | 643-1 | 2x 75-150P | AMP 53921-1 | 74LS257 | - | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS00 | 74LS157 * |
| 16 | 75154 | 74LS490 | 74LS08 | 74LS257 | - | ^ (same part) | ^ (same part) | 74LS74 | 74LS193 * |
| 17 | - | 74LS244 | - | - | - | - | - | - | - |
| 18 | 75154 | 74LS490 | 7438 | 74LS04 | - | - | - | 74LS74 | - |
| 19 | 643-1 | 2x 75-150P | AMP 53921-1 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS670 | - |
| 20 | 74LS08 | 2x OPT | 74LS32 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS670 | 34702 * |
| 21 | 643-1 | 2x 75-150P | AMP 53921-1 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS259 | 8098 |
| 22 | 75154 | 74LS490 | 74LS14 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS139 | 74LS138 * |
| 23 | 74LS266 | 74LS153 | 74LS157 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | - | 25LS2539 [covers 2 col x 1 rows] | ^ (same part) | 74LS157 |
| 24 | 75154 | 74LS490 | 74LS14 | ^ (same part) | ^ (same part) | - | - | 74LS74 | 74LS00 |
| 25 | 643-1 | 2x 75-150P | AMP 53921-1 | * IM6402 [covers 2 col x 2 rows] | ^ (same part) | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS08 | 7489 |
| 26 | 74LS08 | 2x OPT | 74LS32 | ^ (same part) | ^ (same part) | ^ (same part) | ^ (same part) | 74LS32 | 74LS74 |
| 27 | 643-1 | 2x 75-150P | AMP 53921-1 | 74LS257 | - | VP 12/12 [covers 2 col x 2 rows] | ^ (same part) | 74LS00 | 74LS157 * |
| 28 | 75154 | 74LS490 | 74LS08 | 74LS257 | - | ^ (same part) | ^ (same part) | 74LS74 | 74LS193 * |

## Other marks on the drawing (as printed)

- Title block: NORSK DATA A.S, TITLE 8-TERMINAL INTERFACE, ID NO 322613, CARD PRINT K H.
- Hole marks 1x..90x across the top, 1y..130y down the right, row numbers 1..28 at the right edge.
- Left edge: connector strips "PI96B30P00F00" (C), "PI96B32P00F00" (B), "PI96B32P00F00" (A).
- Right side: four "EECO 217057GF" thumbwheel switches with the labels "DEVICE NUMBER GROUP A" (rows 2-4), "DEVICE NUMBER GROUP B" (rows 5-7), "DEVICE NUMBER GROUP B" (rows 8-10) and "DEVICE NUMBER GROUP A" (rows 20-22).
- Legend: "C3,C6 = 1000pF", "D1-D8 = 1N4151", "OPT = CNY17/III", "* = SOCKET", "R6,7,9,10,14,16,18,20,24,26,27,28,29,31,35,36 : 470 ohm", "R5,8,11,12,13,15,17,19,21,22,23,25,30,32,33,34 : 560 ohm".
- Many small resistors, capacitors and diodes are drawn with names and values; not listed one by one.

## Change record (as printed)

| CORRECTIONS ACCORDING TO ECO: NO. | DATE / SIGN | VERSION |
|---|---|---|
| 100-118 | 02/09/80 / BW | HH -> JH |
| 100-137 | 10/12/80 / AL | JH -> KH |

| CORRECTIONS WITHOUT ECO: NO. | DESCRIPTION | DATE / SIGN |
|---|---|---|
| 80-30 | Value of C7 added. | 21.11.80 / (signature) |

DESIGNED BY PHE - DRAWN BY AL - DATE 02/09/80 - PRINT NO. 3013.

## Drawing (redrawn from the scan)

![Board 322613 redrawn](./p209-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The small parts (resistors, capacitors, diodes, LEDs, test points) and the hole grid are not redrawn; they are listed above where they carry a label.
- Every chip is drawn the same size per place; ND draws 14-, 16-, 20-, 24- and 40-pin outlines at their real size and some chips offset by half a place.

## Open points

- The "column" is the nearest hole mark at the top (10x..90x).
- 2, 20x: "74S?60" - middle digit smudged (322610 has 74S260 here).
- Two switches are both labelled "DEVICE NUMBER GROUP B" (rows 5-7 and 8-10) and two "GROUP A" (rows 2-4 and 20-22). Drawn as printed.
- 8 and 20, 90x read "34702 *" (322610 reads "4702 *"). Drawn as printed.

## Checked

- Checked against PDF page 209 (rendered at 400 dpi, read in ten tiles, place by place).

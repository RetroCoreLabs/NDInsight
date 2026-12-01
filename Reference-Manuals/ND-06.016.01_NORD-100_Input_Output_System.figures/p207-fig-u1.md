# Arrangement drawing - 64K DYNAMIC RAM (ID.NO. 322605)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 207 (manual page E-5), Section E.2 ARRANGEMENT DRAWINGS EXAMPLES.
Back to the manual: [page 207](../ND-06.016.01_NORD-100_Input_Output_System.md#page-207)

How to read this page: the scan is the authority. The table gives the type printed at each chip place, as read from a 400 dpi render. Unreadable entries are marked OPEN, never guessed.
Views made: chip-place table + SVG redraw of the board with the places. A placement map: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the arrangement drawing 322605](./p207-fig-u1.scan.png)

## What it shows

An arrangement drawing is a map of one card seen from the component side, plug edge to the left (text on page E-2). It shows the 64K DYNAMIC RAM card (ID.NO. 322605). The right four chip columns, rows 6-28, are 88 memory chips marked M (= MK4116-3, a 16K x 1 dynamic RAM): four columns of 22. The left four columns hold the control logic: 74S/74LS buffers (74LS240, 74S241, 74S373), decoders (74S138), parity chips (74S280 x 7), adders (74LS283), and four 4116R-001-330 resistor packs in row 4. A "STRAP PLUG *" is at 3, column 4; a "VP5" (two rows high) at 27, column 2.

## Phases

None. This is a placement map, not a sequence.

## Chip places

Columns: hole marks 1x, 10x, 20x ... 90x across the top and 1y ... 130y down the right; row numbers 1..28 are printed at the right edge. The chip columns 1..8 are counted from the plug edge (left); ND prints no letters A-H on this drawing. Nearest top marks: col 1 = 10x, 2 = 20x, 3 = 30x, 4 = 40x, 5 = 50x, 6 = between 60x and 70x, 7 = 80x, 8 = 90x. Rows 1 (top) to 28 (bottom). "-" = no chip drawn there. "^ (same part)" = covered by a larger part named above or to the left. "*" before or after a type is ND's socket mark.

| Row | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| 1 | 74S74 | 74S112 | 74S112 | 74S04 | 74S158 | 74S00 | 74S00 | - |
| 2 | 74S10 | 74S112 | 74S40 | 74S151 | 74S40 | 74S40 | 74S37 | 74LS10 |
| 3 | 74LS393 | 74LS240 | 74S10 | STRAP PLUG * | 74LS132 | 74S240 | 4116R-001-330 | 74S240 |
| 4 | 74S64 | 74LS240 | 74S38 | 74S240 | 4116R-001-330 | 4116R-001-330 | 4116R-001-330 | 4116R-001-330 |
| 5 | 74LS240 | 74S373 | 74LS373 | L-21-46 | - | - | - | - |
| 6 | - | - | - | - | M | M | M | M |
| 7 | 74LS240 | 74S373 | 74LS373 | 7425 | M | M | M | M |
| 8 | 74S241 | - | - | 7425 | M | M | M | M |
| 9 | 74LS04 | 74S86 | 74S138 | 74LS30 | M | M | M | M |
| 10 | 74S241 | 74S86 | 74S138 | 74S373 | M | M | M | M |
| 11 | 74S241 | 74S86 | 74S138 | - | M | M | M | M |
| 12 | - | 74S86 | 74S138 | 74S133 | M | M | M | M |
| 13 | - | - | - | - | M | M | M | M |
| 14 | 74S00 | 74LS02 | 74S32 | 74S280 | M | M | M | M |
| 15 | - | 74S02 | 74LS174 | 74S280 | (large filled dot, no chip) | M | M | M |
| 16 | 74LS08 | - | 74S30 | 74S373 | M | M | M | M |
| 17 | 74S51 | 4116R-001-121 | 74S10 | - | M | M | M | M |
| 18 | 74LS132 | 74LS27 | 74S280 | 74S280 | M | M | M | M |
| 19 | 74LS02 | 74LS04 | - | 74S280 | M | M | M | M |
| 20 | 74LS283 | 74LS240 | 74S280 | 74S280 | M | M | M | M |
| 21 | 74LS283 | 74LS244 | RN4 4308R-101-472 | RN2 4308R-101-102 | M | M | M | M |
| 22 | 74S133 | (four small circles) | RN1 4308R-101-472 | 67S380 | M | M | M | M |
| 23 | 74S32 | 74LS283 | 74LS157 | 74LS248 | M | M | M | M |
| 24 | 74LS283 | 74S00 | - | - | M | M | M | M |
| 25 | - | - | 74LS74 | - | M | M | M | M |
| 26 | - | - | - | - | M | M | M | M |
| 27 | - | VP5 [covers 1 col x 2 rows] | 74LS123 | 74LS123 | M | M | M | M |
| 28 | - | ^ (same part) | - | - | M | - | - | - |

## Other marks on the drawing (as printed)

- Title block: NORSK DATA A.S, TITLE 64K DYNAMIC RAM, ID.NO. 322605, CARD PRINT H H.
- Hole marks across the top: 1x, 10x, 20x ... 90x; down the right: 1y, 10y ... 130y, 139y. Row numbers 1..28 printed at the right edge.
- Left edge: connector strip "PI96B30P00F00", letters C, B, A.
- Top right: "PNT1".."PNT4" with "TEST HOOKS".
- Right side: "SECME SW1" (row 11), "T1, T2 2x RED LED" (rows 12-13), "RN3 4308R-101-271" and "T3..T6 4x YELLOW LED" (rows 15-17), "TH1, TH2 2x EECO 217C57F815" (rows 19-21, the last part is hard to read), "OP1" with "HP5082-7433" and "AUGAT 516-AG7D" (rows 22-24).
- Bottom: "Drop tantal 10uF", "22uF/15V", "200ns STRAP PLUG" (a drawing of a strap plug), "3x 22uF/15V", "3x 47uF/15V".
- Legend: "x = 100nF Ceramic", a symbol "= CUT TRACK", "* = SOCKET", "M = MK4116-3".
- Many small resistors (R3..R22) and capacitors (C2..C23) are drawn with names and values; not listed one by one.

## Change record (as printed)

Both correction tables are empty. DESIGNED BY PJJ - DRAWN BY BW - DATE 02/12/80 - PRINT NO. 3005.

## Count

M (MK4116-3) places counted on the drawing: 22 in column 5 (rows 6-28 without 15) and 22 in each of columns 6, 7, 8 (rows 6-27): 88 in all, four columns of 22.

## Drawing (redrawn from the scan)

![Board 322605 redrawn](./p207-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The small parts (resistors, capacitors, diodes, LEDs, test points) and the hole grid are not redrawn; they are listed above where they carry a label.
- Every chip is drawn the same size per place; ND draws 14-, 16-, 20-, 24- and 40-pin outlines at their real size and some chips offset by half a place.

## Open points

- The column numbers 1..8 are ours (counted from the plug edge); ND prints no letters on this drawing. Column 6 sits between the 60x and 70x marks.
- 15 col 5: a large filled dot, no chip; the M column skips this row. Drawn as printed.
- 22 col 2: four small circles side by side; what they are is not said.
- The EECO switch number at TH1/TH2 reads "217C57F815"; not fully readable.
- 22D is printed "67S380" (as on the CPU card).

## Checked

- Checked against PDF page 207 (rendered at 400 dpi, read in ten tiles, place by place).

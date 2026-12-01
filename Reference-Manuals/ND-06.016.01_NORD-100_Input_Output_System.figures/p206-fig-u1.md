# Arrangement drawing - 10M BYTE DISK CONTROLLER (ID.NO. 322604)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 206 (manual page E-4), Section E.2 ARRANGEMENT DRAWINGS EXAMPLES.
Back to the manual: [page 206](../ND-06.016.01_NORD-100_Input_Output_System.md#page-206)

How to read this page: the scan is the authority. The table gives the type printed at each chip place, as read from a 400 dpi render. Unreadable entries are marked OPEN, never guessed.
Views made: chip-place table + SVG redraw of the board with the places. A placement map: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the arrangement drawing 322604](./p206-fig-u1.scan.png)

## What it shows

An arrangement drawing is a map of one card seen from the component side, plug edge to the left (text on page E-2). It shows the 10M BYTE DISK CONTROLLER card (ID.NO. 322604). The left two columns hold the bus drivers and receivers (8835, 8838, 8837) and counters (74LS163A); "*" parts (75452 drivers, see the legend) fill the lower left. Four 9403 parts (larger, two rows high) sit at 8C-D, 8E, 10C-D, 10E. The rest is 74LS logic. "S.B." (place for a separation button) is at 15E; a 10MHz oscillator at 28D.

## Phases

None. This is a placement map, not a sequence.

## Chip places

Columns: hole numbers 1, 10, 20, 30, 40, 50, 70, 80, 90 across top and bottom, each with a tiny letter A..H beside 10..90; the chip column under each letter is INFERRED. Row numbers 1..28: only 24..28 are printed small at the right edge; the rest are counted from the top (INFERRED). Rows 1 (top) to 28 (bottom). "-" = no chip drawn there. "^ (same part)" = covered by a larger part named above or to the left. "*" before or after a type is ND's socket mark.

| Row | A | B | C | D | E | F | G | H |
|---|---|---|---|---|---|---|---|---|
| 1 | 74S260 | 74LS04 | 74LS08 | 74LS132 | 74LS10 | 74S132 | 74LS86 | 74LS164 (socket mark) |
| 2 | 74LS32 | 74S74 | 74LS367 | 74LS74 | 74LS74 | 74LS02 | 74LS158 | 74LS10 |
| 3 | 8835 | 8838 | - | - | - | 74LS04 | 74LS51 | - |
| 4 | 8838 | 74LS163A | 74LS244 (last digit smudged) OPEN | 74LS26? (smudged, 74LS266 or 74LS268) OPEN | 74LS266 | 74LS11 | 74LS74 | - |
| 5 | 8835 | 74LS163A | 74LS174 | 74LS174 | 01200A.. (rest smudged) OPEN | 74LS04 | 74LS27 | - |
| 6 | 8835 | 74LS244 | 74LS191 | 74LS191 | 74LS00 | 74LS08 | 74LS74 | - |
| 7 | 8835 | 8835 | 74LS191 | 74LS191 | 74LS138 (socket mark) | 74LS10 | 74LS04 | - |
| 8 | 8835 | 74LS163A | 9403 [covers 2 col x 2 rows] | ^ (same part) | 9403 [covers 1 col x 2 rows] | 74LS21 | 74LS04 | 74LS51 |
| 9 | 8835 | 74LS163A | ^ (same part) | ^ (same part) | ^ (same part) | 74LS32 | 74LS02 | - |
| 10 | 74LS244 | - | 9403 [covers 2 col x 2 rows] | ^ (same part) | 9403 [covers 1 col x 2 rows] | 74LS74 | 74LS158 | 74LS11 |
| 11 | 74LS163A | 74LS257 | ^ (same part) | ^ (same part) | ^ (same part) | 74LS32 | 74LS74 | 74LS132 |
| 12 | 74LS163A | 74LS257 | 74LS193 | - | - | 74LS20 (socket mark) | 74LS04 | 74LS02 |
| 13 | - | 74LS279 | 74LS244 | 74LS193 | 74LS273 | 74LS244 | 74LS299 | 74LS08 |
| 14 | - | 74LS279 | 74LS244 (last digit smudged) OPEN | 74LS175 | - | 74LS273 | - | 74LS299 |
| 15 | 74LS365 | 74LS367 | 74LS132 | 74LS123 | S.B. | 74LS138 | - | - |
| 16 | 74LS32 | 74LS30 | 74LS00 | 74LS54 | 74LS04 | 74LS10 | - | - |
| 17 | - | - | 74LS123 | 74LS74 | 74LS00 | 74LS123 | - | 74LS365 |
| 18 | - | - | 74LS123 (socket mark) | 74LS157 | 74LS161 | 74LS54 | 74S11 | - |
| 19 | 75450 | 74LS04 | 74LS138 | 74LS51 | 74LS00 | 74LS27 | 74LS02 | RN7 4308R-101-471 |
| 20 | * | * | 74LS04 | 74LS02 | 74LS74 | 74LS51 | 74LS00 | - |
| 21 | * | * | - | 74LS27 | 74LS27 | 74LS04 | 9401 | - |
| 22 | * | 8837 | - | 74LS123 | 74LS08 | 74LS51 | 74LS02 | - |
| 23 | RN2, RN3 4308R-101-102 | 8837 | 74LS74 | 74LS74 | 74LS51 | 74LS04 | 74LS54 | - |
| 24 | * | - | 74LS165 | 7425 | 74LS04 | 74LS32 | 74LS00 | 74LS151 (socket mark) |
| 25 | * | * | 74LS85 | 74LS165 | 74LS86 | 74LS10 | 74LS138 | - |
| 26 | RN4, RN5 4308R-101-102 | 8837 | 74LS123 | 74LS95B | 74LS161 | 74LS20 | 74LS11 | 74LS163A |
| 27 | * | * | - | - | 74LS04 | 74LS30 | - | - |
| 28 | * | RN6 4308R-101-101 | 7414 | 10MHz | 74LS163A | 74LS163A | 74LS163A | - |

## Other marks on the drawing (as printed)

- Title block: NORSK DATA A.S, TITLE 10M BYTE DISK CONTROLLER, ID.NO. 322604, CARD PRINT N M.
- Left edge: connector strips with "PI96B30P00F00" (top) and "PI96B30P00F00" (bottom) written along them; letters B and A at the left edge.
- Right side: "EECO 217057GF" thumbwheel switch beside rows 8-9; a 560 ohm resistor; "RED" LED (row 17) and "5x YELLOW" LEDs (rows 18-21); "STRAP" (row 22); "TP2" and "TP1" test points (row 23-24); a column of four small boxes (the first with an arrow) lower right.
- Legend: "* = 75452", "** = SOCKET", "S.B. = PLACE FOR SEPARATION BUTTON".
- Resistor network "4308-101-121" written vertically along the left (rows 20-25).
- Many small resistors and capacitors between the chips are drawn; not listed one by one.

## Change record (as printed)

| CORRECTIONS ACCORDING TO ECO: NO. | DATE / SIGN. | VERSION |
|---|---|---|
| 100-108 | 01/07/80/AL | MM -> NM |

CORRECTIONS WITHOUT ECO: empty. DESIGNED BY AF/HS - DRAWN BY AL - DATE 21/04/80 - PRINT NO. 3004.

## Drawing (redrawn from the scan)

![Board 322604 redrawn](./p206-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The small parts (resistors, capacitors, diodes, LEDs, test points) and the hole grid are not redrawn; they are listed above where they carry a label.
- Every chip is drawn the same size per place; ND draws 14-, 16-, 20-, 24- and 40-pin outlines at their real size and some chips offset by half a place.

## Open points

- The column letters: the tiny letters next to the hole numbers 10..90 read A, B, C, D, E, F, G, H; the chip columns are matched to them by position (INFERRED). There is no 60 mark printed.
- The row numbers 1..23 are not printed; they are counted from the top. 24..28 are printed small at the right edge.
- 4C and 14C: "74LS24?" - last digit smudged (244 or 242).
- 4D: "74LS26?" - smudged (266 or 268).
- 5E: "01200A" followed by a smudge.
- 18G is printed "74S11" (not 74LS11). Drawn as printed.
- "*" parts at 20A-B, 21A-B, 22A, 24A, 25A-B, 27A-B, 28A: the legend says * = 75452.

## Checked

- Checked against PDF page 206 (rendered at 400 dpi, read in ten tiles, place by place).

# Arrangement drawing - NORD-100 CPU (ID.NO. 322602)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 205 (manual page E-3), Section E.2 ARRANGEMENT DRAWINGS EXAMPLES.
Back to the manual: [page 205](../ND-06.016.01_NORD-100_Input_Output_System.md#page-205)

How to read this page: the scan is the authority. The table gives the type printed at each chip place, as read from a 400 dpi render. Unreadable entries are marked OPEN, never guessed.
Views made: chip-place table + SVG redraw of the board with the places. A placement map: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the arrangement drawing 322602](./p205-fig-u1.scan.png)

## What it shows

An arrangement drawing is a map of one card seen from the component side, plug edge to the left (text on page E-2). It shows the NORD-100 CPU card (ID.NO. 322602). Rows 1-4 hold small logic (74S/74LS gates, flip-flops). Columns C and D, rows 5-20, hold 16 sockets ("*" in column C and "* M15" ... "* M0" in column D): the microprogram memory places. Four 40-pin "* Am 2901 B" bit-slice parts sit in columns G-H at rows 5, 7, 9 and 11. "* IM 6402" (a UART) is at 15A-B, two "* Am 2914" at 21A-B and 23A-B, "Am2913" at 23D, and three "* 74S482" at 18E-20E. MAP0-MAP2 are sockets at 18B-20B. The crystal "2,4576 Mc" is at 28A.

## Phases

None. This is a placement map, not a sequence.

## Chip places

Columns: letters A-H printed across the top of the drawing. Rows 1 (top) to 28 (bottom). "-" = no chip drawn there. "^ (same part)" = covered by a larger part named above or to the left. "*" before or after a type is ND's socket mark.

| Row | A | B | C | D | E | F | G | H |
|---|---|---|---|---|---|---|---|---|
| 1 | 74S132 | 74LS14 | 74LS74 | 74LS00 | 74LS175 | 74S08 | 74LS51 | 74S10 |
| 2 | 7438 | 74S241 | 74LS10 | 74H60 | 74S74 | 74S32 | 74S20 | ?-??? 002-561 OPEN |
| 3 | 7438 | 74S32 | 74S74 | 74S113 | 74S02 | 74LS02 | 74S10 | 74LS74 |
| 4 | 74LS174 | 74S00 | 74S02 | 74S153 | 74LS399 | 74S04 | 74LS51 | 74S182 |
| 5 | 74LS373 | 74LS373 | * | * M15 | * | 74S374 | * Am 2901 B [covers 2 col x 2 rows] | ^ (same part) |
| 6 | 74S240 | 74S240 | * | * M14 | * | 74S08 | ^ (same part) | ^ (same part) |
| 7 | 67S380 | 67S380 | * | * M13 | * | 74H52 | * Am 2901 B [covers 2 col x 2 rows] | ^ (same part) |
| 8 | 74LS374 | 74LS374 | * | * M12 | * | 74S153 | ^ (same part) | ^ (same part) |
| 9 | 74LS374 | 74LS374 | * | * M11 | 74S374 | 74LS377 | * Am 2901 B [covers 2 col x 2 rows] | ^ (same part) |
| 10 | * 74S299 | * 74S299 | * | * M10 | 74S138 | 74S138 | ^ (same part) | ^ (same part) |
| 11 | Am 29LS18 | Am 29LS18 | * | * M9 | 74S20 | 74S374 | * Am 2901 B [covers 2 col x 2 rows] | ^ (same part) |
| 12 | 74LS373 | ?? 29LS18 OPEN | * | * M8 | 74LS377 | - | ^ (same part) | ^ (same part) |
| 13 | 74LS245 | 74LS245 | * | * M7 | 4116R-002 103 1k | 74S00 | 74S153 | Am74S253 / 74LS253 |
| 14 | 74LS244 | 74LS374 | * | * M6 | Am 25LS253? OPEN | 74S02 | Am2918 | 74S251 |
| 15 | * IM 6402 [covers 2 col x 2 rows] | ^ (same part) | * | * M5 | S.B. | Am74S253 / 74LS253 | 74S153 | 74S251 |
| 16 | ^ (same part) | ^ (same part) | * | * M4 | 74LS244 | 74LS153 | Am2918 | 74LS153 |
| 17 | 74LS374 | 74LS374 | * | * M3 | 74LS244 | 74LS153 | Am2918 | 74LS153 |
| 18 | 74LS374 | * MAP2 | * | * M2 | * 74S482 | 74LS377 | 74LS669 | 74LS669 |
| 19 | 74LS374 | * MAP1 | * | * M1 | * 74S482 | 74LS273 | 74LS32 | 74S251 |
| 20 | 74LS374 | * MAP0 | * | * M0 | * 74S482 | 74S04 | 74S00 | 74S251 |
| 21 | * Am 2914 [covers 2 col x 2 rows] | ^ (same part) | 74S240 | Am74S253 / 74LS253 | 74LS378 | 74S157 | 74S32 | 74S158 |
| 22 | ^ (same part) | ^ (same part) | * Am25LS2538 | Am74S253 / 74LS253 | 74LS125 | 74LS02 | 74LS04 | 74S00 |
| 23 | * Am 2914 [covers 2 col x 2 rows] | ^ (same part) | * Am25LS2538 | Am2913 | 7405 | 74S174 | 74LS153 | 74S74 |
| 24 | ^ (same part) | ^ (same part) | 74S240 | 74LS377 | 74LS163 | 74S32 | L-21-46 | 74LS51 |
| 25 | 643-1 | VP 12/12 [covers 1 col x 2 rows] | 74120 | 7413 | 74LS14 | 74LS02 | 74S40 | 74S00 |
| 26 | * (CNY17/..) OPEN | ^ (same part) | 74120 | 74S08 | 74LS08 | 74S74 | 74LS74 | 74S138 |
| 27 | - | 4702 | 74LS393 | 7407 | 74LS00 | 74LS10 | 74S32 | 74S138 |
| 28 | ERIE 2245 2,4576 Mc | 4702 (and a small round part marked with a circle-slash, PHILIPS 2222 809 07015) | 74LS74 | 74LS74 | 74LS393 | 74LS04 | 74132 | 74LS32 |

## Other marks on the drawing (as printed)

- Title block: NORSK DATA A.S, TITLE NORD-100 CPU, ID.NO. 322602, CARD PRINT N E.
- Left edge: three connector strips labelled C (top), B (middle), A (bottom); text "3 x BURNDY PI96B30P00F00" written along the left edge.
- Top right: LEDs "MONSANTO RED MV57124", "GREEN MV52124"; "+ = SHORT LEAD"; a 180 ohm resistor.
- Right side: "2 x EECO 217057 6F" (two thumbwheel switches beside rows 13-15).
- Right side: "S.B. = PLACE FOR SEPARATION BUTTON" and a column of four small boxes (the first with an arrow).
- Bottom left: "GROUND STRAP TO BE SOLDERED AT TOP OF CAN", a side view of the crystal can "2,4576 Mc" with "ISOLATING TAPE" and "PRINT"; "PHILIPS 2222 809 07015" points at the small round part at row 28.
- Bottom right: "BZX55C2V7 or BZX79C2V7" (zener diodes near row 28, columns F-G).
- Legend: diode symbol = 1N4148; capacitor symbol = 100 nF DECOUPL. CAPACITOR B37985-J5104-K000; * = SOCKET TO BE MOUNTED.
- "S: IN = CONSOLE AS TT1", "S: OUT = CONSOLE NOT AS TT1".
- Resistor networks "4310R-101-472" (two, under the first Am 2914), "4310R-101-472" (two, under the second Am 2914), "4310R-101-102" (beside row 26), "4308R-101-561" (left edge, row 18).
- Many small resistors and capacitors between the chips (values such as 1k, 15k, 330, 470, 560, 10 uF, 100 pF, 2,2 nF, 56 pF) are drawn; they are not listed one by one here.

## Change record (as printed)

| CORRECTIONS ACCORDING TO ECO: NO. | DATE / SIGN. | VERSION |
|---|---|---|
| 100-4 | 13.2.79 / (signature) | |
| 100-14 | 28.05.79 / (signature) | EE -> FE |
| 100-48 Rev.B | 08.12.80 / (signature) | FE -> GE |
| 100-49 | 22.10.79 / (signature) | GE -> HE |
| 100-65 | 13.12.79 / (signature) | HE -> JE |

| CORRECTIONS WITHOUT ECO: NO. | DESCRIPTION | DATE / SIGN. |
|---|---|---|
| 79-01 | Equiv. added on IC in 13H, 15F, 21D, 22D | 06.11.79 / (signature) |
| 79-05 | 74LS669A changed to 74LS669. 74S207 and 74LS208 removed. | 23.11.79 / (signature) |
| 80-07 | 74LS153 in 23G placed on socket. | 28/04/80 / BW |

DESIGNED BY I.B. - DRAWN BY (signature) - DATE 13.2.79 - PRINT NO. 3002.

The two "Corrections without ECO" lines give three checks of the column/row reading: 13H, 15F, 21D and 22D are exactly the four "Am74S253 / 74LS253" places, 23G is a 74LS153, and the text on page E-2 says position 9E is a 74S374 - all match the table above.

## Drawing (redrawn from the scan)

![Board 322602 redrawn](./p205-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- The small parts (resistors, capacitors, diodes, LEDs, test points) and the hole grid are not redrawn; they are listed above where they carry a label.
- Every chip is drawn the same size per place; ND draws 14-, 16-, 20-, 24- and 40-pin outlines at their real size and some chips offset by half a place.

## Open points

- 2H: a part with "002-561" on its second line; the first line is not readable (resistor network code, not read).
- 12B: "29LS18" with a smudged prefix (11A and 11B read "Am 29LS18").
- 14E: "Am 25LS253?" - the last digit is cut by the drawing; 22C and 23C read "Am25LS2538".
- 26A: a small part marked "*" with a label like "CNY17/.." above it; the label is not fully readable.
- 7A and 7B are printed "67S380" (not 74S380). Drawn as printed.

## Checked

- Checked against PDF page 205 (rendered at 400 dpi, read in ten tiles, place by place).

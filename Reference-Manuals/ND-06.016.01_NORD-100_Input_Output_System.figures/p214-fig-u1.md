# NORD-100 backplane table: which signal is on which pin

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 214 (printed page F-2).  
Back to the manual: [page 214](../ND-06.016.01_NORD-100_Input_Output_System.md#page-214)

No figure number in ND's manual: the caption is "NORD-100 Backplane Table". The name `p214-fig-u1` is ours.

How to read this page: the scan is the authority. The table below was read cell by cell from the scan at 400 dpi. Views made: the table as Markdown, and an SVG copy of the grid. No flowchart, PlantUML or WaveDrom: the page has no steps and no timing.

## The original

![Scan of the backplane table on p214](./p214-fig-u1.scan.png)

## In words

Each card slot has a 96-pin connector: three rows a, b and c, pins 1 to 32. For each pin ND gives the signal name, the SOURCE (who drives it) and USED (who reads it). The codes are C = CPU or Bus Receiver, M = Memory, I = I/O interface, P = Power supply unit, E = Future extensions only, X = Bus expander. A cell with two or three letters means all of those units (for example CMI = CPU, memory and I/O).

- Pins 1-2, 11, 24-32 on all three rows: ground and power (GND, +5V, +15V, -15V, An. Return, +12V, POW. SENSE, 5V St.by). Source is the power supply.
- Pins 3-10: the 24-line data and address bus. Row c carries the even bits BD 0-14, row a the odd bits BD 1-15, row b BD 16-23. Every unit drives and reads them.
- Pins 12-23: the control lines (requests, interrupts, handshake, the INGRANT/OUTGRANT, INIDENT/OUTIDENT and INCONTR/OUTCONTR daisy chains, and the CPU-crate lines LOAD, RESTART, RUN, CONTINUE, STOP).
- Pins 13-14 (a and c): PA 0-3, the card position code. The SOURCE cell is empty; only USED (I) is filled.

## The table (read from the scan)

"(empty)" = the cell is printed empty.

| Pin | a | Source | Used | b | Source | Used | c | Source | Used |
|---|---|---|---|---|---|---|---|---|---|
| 1 | GND | P | CMI | GND | P | CMI | GND | (empty) | (empty) |
| 2 | +5V | P | CMI | +5V | P | CMI | +5V | (empty) | (empty) |
| 3 | BD 1 | CMI | CMI | BD 16 | CMI | CMI | BD 0 | CMI | CMI |
| 4 | BD 3 | CMI | CMI | BD 17 | CMI | CMI | BD 2 | CMI | CMI |
| 5 | BD 5 | CMI | CMI | BD 18 | CMI | CMI | BD 4 | CMI | CMI |
| 6 | BD 7 | CMI | CMI | BD 19 | CMI | CMI | BD 6 | CMI | CMI |
| 7 | BD 9 | CMI | CMI | BD 20 | CMI | CMI | BD 8 | CMI | CMI |
| 8 | BD 11 | CMI | CMI | BD 21 | CMI | CMI | BD 10 | CMI | CMI |
| 9 | BD 13 | CMI | CMI | BD 22 | CMI | CMI | BD 12 | CMI | CMI |
| 10 | BD 15 | CMI | CMI | BD 23 | CMI | CMI | BD 14 | CMI | CMI |
| 11 | GND | P | CMI | GND | P | CMI | GND | P | CMI |
| 12 | BREF | C | M | LOAD | I | C | BREQ | I | C |
| 13 | PA 1 | (empty) | I | RESTART | I | C | PA 0 | (empty) | I |
| 14 | PA 3 | (empty) | I | RUN | C | I | PA 2 | (empty) | I |
| 15 | BINT 10 | I | C | CONTINUE | I | C | BINT 11 | I | C |
| 16 | BINT 12 | I | C | STOP | I | C | BINT 13 | I | C |
| 17 | PANREQ | I | C | BLANK | I | I | BINT 15 | I | C |
| 18 | BINPUT | CI | CM | BPERR | M | CX | BDAP | CI | MI |
| 19 | BDRY | MI | CI | BINACK | C | I | BIOXE | C | I |
| 20 | BAPR | CI | MI | BMCL | CI | CMI | BMEM | C | MI |
| 21 | INCONTR | E | E | BERROR | E | E | OUTCONTR | E | E |
| 22 | INIDENT | CI | I | BCRQ | E | E | OUTIDENT | CI | I |
| 23 | INGRANT | CI | I | BMINH | P | CM | OUTGRANT | CI | I |
| 24 | GND | P | CMI | GND | P | CMI | GND | P | CMI |
| 25 | +15V | P | CMI | +15V | P | CMI | +15V | P | CMI |
| 26 | An. Return | P | I | An. Return | P | I | An. Return | P | I |
| 27 | -15V | P | CMI | -15V | P | CMI | -15V | P | CMI |
| 28 | +12V | P | CI | +12V | P | CI | +12V | P | CI |
| 29 | POW. SENSE | P | CI | POW. SENSE | P | CI | POW. SENSE | P | CI |
| 30 | 5V St.by | P | CM | 5V St.by | P | CM | 5V St.by | P | CM |
| 31 | +5V | P | CMI | +5V | P | CMI | +5V | P | CMI |
| 32 | GND | P | CMI | GND | P | CMI | GND | P | CMI |

Codes for SOURCE and USED (printed under the table): C = CPU or Bus Receiver; M = Memory; I = I/O interface; P = Power supply unit; E = Future extensions only; X = Bus expander. "All logic signals have active low TTL levels."

## Drawing (the grid redrawn)

![Backplane table redrawn](./p214-fig-u1.table.svg)

Grey = power and ground pins, green = BD lines (our shading, not ND's).

## What the drawing cannot show exactly like ND

- ND's table has double rule lines between the a, b and c groups; the SVG draws a thin second line.
- Stray pen marks on the scan (ticks next to many CMI cells in rows 3-11, a dot before CI at c18, a dash after P at b25, a stroke under the + of +12V at a28) are not drawn. They look like copy marks, not text.

## Open points

- **c1 and c2 (GND, +5V on row c)**: SOURCE and USED are printed empty, while the same pins on rows a and b say P / CMI. Drawn as printed; we do not know if this is a gap or means something.
- **a12 BREF**: this name is not in the alphabetical signal list on p215-p218, so ND gives no description of it. Source C, used M.
- **a17 PANREQ**: not in the alphabetical signal list either.
- **b18 BPERR / M / CX**: printed in a different, bolder typeface than the rest of the table (looks pasted in later). USED "CX" = CPU and bus expander.
- **c18 BDAP SOURCE**: reads "CI"; a dot or mark stands just before the C. Read as CI.
- **a28 +12V**: there is a short stroke under the "+", so it may read "±12V". Rows b and c print plain "+12V". Read as +12V.
- **Table against the signal list**: the table says "+12V" and "5V St.by"; the list on p218 says "+5V Standby" and "+12V Standby", and says +12V standby "requires battery backup". The list also names SPARE ("Not assigned"), but no pin in the table is called SPARE.
- **b17 BLANK**: SOURCE I, USED I. The list on p216 says it is "generated by monitoring device". Drawn as printed.

## Checked

- Checked against PDF page 214 (400 dpi page, every cell read in three zoomed crops: rows 1-10, 11-23, 24-32). All 32 x 9 cells compared with the OCR text; the OCR table was wrong in rows 1-2 (c), 12-23 (names and columns shifted) and is replaced.

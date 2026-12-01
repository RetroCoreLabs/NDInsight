# C.2 current loop / RS-232-C - hex switch and component house

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 195.
Back to the manual: [page 195](../ND-06.016.01_NORD-100_Input_Output_System.md#page-195)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: SVG + table. Two jumper patterns in a 16-pin component house: no steps, no timing.

## The original

![Scan, PDF page 195](./p195-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## Element table

🔹n = the number in the blue pill on the drawing.

| # | Element | ND text (verbatim) | What it is | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | pattern | Selects current loop | Four straight links, each joining a top pin to the pin straight under it | 8 dots per row; links in columns 3, 4, 6, 7 (counted from the left) | p195 |
| 🔹2 | pattern | Selects RS-232-C | Four slanted links | top col 2 to bottom col 1; top col 3 to bottom col 4; top col 5 to bottom col 6; top col 8 to bottom col 7 | p195 |

## Text above the drawing, as printed

This description is correct for the 2 position switch.

If a hexadecimal switch is used:

| Hex switch | Selects |
|---|---|
| 0 | current loop |
| F | RS232-C |

If component houses are used: see the drawing.

## Links in pin numbers

ND only prints '16' at the top left and '1' at the bottom left. The pin numbers below follow the usual 16-pin numbering (1-8 along the bottom left to right, 9-16 along the top right to left) - INFERRED, not printed.

| Setting | Column links (top col -> bottom col) | Pins (INFERRED) |
|---|---|---|
| Current loop | 3-3, 4-4, 6-6, 7-7 | 14-3, 13-4, 11-6, 10-7 |
| RS-232-C | 2-1, 3-4, 5-6, 8-7 | 15-1, 14-4, 12-6, 9-7 |

## Drawing (redrawn from the scan)

![C.2 current loop / RS-232-C - hex switch and component house redrawn](./p195-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Dots and links are drawn on an even grid; ND's are hand-placed.

## Open points

- The pin numbers other than 16 and 1 are not printed; the pin list above is INFERRED from the normal 16-pin numbering.

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 195 (scan, the authority).

## Checked

- Checked against PDF page 195 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

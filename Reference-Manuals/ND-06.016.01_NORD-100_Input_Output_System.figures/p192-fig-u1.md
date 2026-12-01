# C.1.1 ALD - Automatic Load Descriptor (table)

Manual: ND-06.016.01 NORD-100 Input/Output System, Appendix C, PDF page 192.
Back to the manual: [page 192](../ND-06.016.01_NORD-100_Input_Output_System.md#page-192)

How to read this page: the scan is the authority. The tables say what each part is; the drawing shows the same thing.
Views made: Table only. The OCR copy of this table drops a cell (row 7, UNLOCK and Load = 'Nothing'), so the whole table is given again from the scan. No drawing: a table needs none.

## The original

![Scan, PDF page 192](./p192-fig-u1.scan.png)

## Phases

None. This is a switch setting, not a bus cycle, so there are no phases and no step order.

## The table, as printed

Column heads verbatim. The I12 column is printed without a radix; the values look octal (1560, 20500) - INFERRED, ND does not say. Empty cells are empty on the scan.

| ALD | I12 | LOCK and Standby Power OK | LOCK and Standby Power not OK | UNLOCK and Load |
|---|---|---|---|---|
| 15 | 0 | Start in address 20 | Stop | Nothing |
| 14 | 1560 | Start in address 20 | Binary load from 1560 | Binary load from 1560 |
| 13 | 20500 | Start in address 20 | Mass load from 500 | Mass load from 500 |
| 12 | 21540 | Start in address 20 | Mass load from 1540 | Mass load from 1540 |
| 11 | 400 | Start in address 20 | Binary load from 400 | Binary load from 400 |
| 10 | 1600 | Start in address 20 | Binary load from 1600 | Binary load from 1600 |
| 9 |  | Start in address 20 |  |  |
| 8 |  | Start in address 20 |  |  |
| 7 | 100000 | Stop | Stop | Nothing |
| 6 | 101560 | Binary load from 1560 | Binary load from 1560 | Binary load from 1560 |
| 5 | 120500 | Mass load from 500 | Mass load from 500 | Mass load from 500 |
| 4 | 121540 | Mass load from 1540 | Mass load from 1540 | Mass load from 1540 |
| 3 | 100400 | Binary load from 400 | Binary load from 400 | Binary load from 400 |
| 2 | 101600 | Binary load from 1600 | Binary load from 1600 | Binary load from 1600 |

Positions 0 and 1 are not in the table.

## What the drawings cannot show exactly like ND

- Nothing beyond the hand-drawn look of the original.

## Open points

- Positions 0 and 1 are not in ND's table. What they do is not printed. OPEN.
- Positions 9 and 8: the two right columns are empty on the scan. Whether that means 'Stop', 'Nothing' or 'not used' is not printed. OPEN.
- I12 has no radix printed; octal is INFERRED from the digits (no 8 or 9 appears).

## Sources

- ND-06.016.01 NORD-100 Input/Output System (1980), Appendix C, PDF page 192 (scan, the authority).

## Checked

- Checked against PDF page 192 (rendered at 150 and 300 dpi, 600 dpi for small marks), element by element.

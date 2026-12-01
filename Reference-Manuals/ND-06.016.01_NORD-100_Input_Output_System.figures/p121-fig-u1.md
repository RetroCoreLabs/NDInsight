# IDENT PLxx instruction format

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 121.  
Back to the manual: [page 121](../ND-06.016.01_NORD-100_Input_Output_System.md#page-121)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p121-fig-u1` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + element table. A bit format: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the figure on p121](./p121-fig-u1.scan.png)

## Phases

ND names no phase in this figure.

## Element table

🔹n = element number, the same number as the blue pills in the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | bit numbers | 15 ... 6 5 ... 0 | Bit 15 at the left; the field split is between bits 6 and 5 | numbers above the box | p121 |
| 🔹2 | field | IDENT | Bits 15-6: the IDENT operation code | left box | p121 |
| 🔹3 | field + brace | PL / Specified by programmer | Bits 5-0: the PL part, which the programmer sets (the level, 'PLxx') | right box; a brace under it and the words under the brace | p121 |

## Drawing (redrawn from the scan)

![Redrawn](./p121-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Nothing left out.

## Open and inferred points

- The bit values of the IDENT code and how PL encodes levels 10-13 are not on this page.

## Checked

- Checked against PDF page 121 (400 dpi page, 1200 dpi crops). Marks ticked: numbers 15, 6, 5, 0; box split in two: IDENT, PL; brace under PL; 'Specified by programmer'.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# E.3 Notation of signals to and from NORD-100 modules

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 210 (manual page E-8). No figure number or caption; the section heading is "E.3 NOTATION OF SIGNALS TO AND FROM NORD-100 MODULES".
Back to the manual: [page 210](../ND-06.016.01_NORD-100_Input_Output_System.md#page-210)

How to read this page: the scan is the authority. The tables list every mark; the drawing shows the same thing.
Views made: SVG + tables. A legend of symbols: no steps, no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the E.3 page](./p210-fig-u1.scan.png)

## What it shows

How the schematics mark a signal that leaves or enters a card. A card is drawn from the COMPONENT SIDE with its three plugs A (top), B and C (bottom) on the right edge; at plug A three columns of dots are marked "cba". Beside each plug is a symbol: a flat hexagon beside A, a rectangle beside B, and an ellipse beside C with the text "NORD-100 BACKPLANE (BUS)". The examples show the pin name written inside the symbol: plug letter (capital), pin row (a, b or c, small letter), pin number.

## Phases

None.

## Symbols

| Plug | Symbol drawn beside it | Text beside the symbol |
|---|---|---|
| A (top) | flat hexagon | (none) |
| B (middle) | rectangle | (none) |
| C (bottom) | ellipse | NORD-100 BACKPLANE (BUS) |

## Examples (as printed)

| Signal | Symbol | Text in the symbol | Reads as |
|---|---|---|---|
| DB 15 with subscript 0 | ellipse | Ca.23 | plug C, row a, pin 23 (with a dot after "a" on the scan) |
| RDAT 7 with subscript 1 | hexagon | Ab12 | plug A, row b, pin 12 |
| CH. 6 | rectangle | Bc18 | plug B, row c, pin 18 |

Each example symbol has a short line going right, as on a schematic.

## Drawing (redrawn from the scan)

![E.3 redrawn](./p210-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Sizes are not to scale.

## Open points

- The page does not say in words what the hexagon and the rectangle mean; only the ellipse has a label. That the shape tells the plug (A = hexagon, B = rectangle, C = ellipse) is read from where they are drawn and from the three examples (Ab12 in a hexagon, Bc18 in a rectangle, Ca.23 in an ellipse) - INFERRED, but every example agrees.
- "Ca.23" has a dot that the other two examples do not have. Drawn as printed.
- The subscripts 0 and 1 (DB 15<sub>0</sub>, RDAT 7<sub>1</sub>) are ND's active-level marks; this page does not explain them.

## Checked

- Checked against PDF page 210 (rendered at 150 and 400 dpi).

# Figure III.2.8 - IOX/IOXT Device Register Address Format as it Appears to Hardware

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 115.
Back to the manual: [page 115](../ND-06.016.01_NORD-100_Input_Output_System.md#page-115)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG, field table. Format diagram: no PlantUML/WaveDrom.

## The original

![Scan of Fig. III.2.8](./p115-fig-III.2.8.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Source |
|---|---|---|---|---|
| 1 | bit numbers | 15 .........11  10  9 ......... 0 | Above the word: 15..11, 10, 9..0 | p115 |
| 2 | field | EXTENDED | Bits 15-11. Brace below, line down to note 6 | p115 |
| 3 | field | C | Bit 10. Line down to note 7 | p115 |
| 4 | field | DEVICE NO . | From bit 9 down to the register number field; brace below, line to note 8 | p115 |
| 5 | field | REG.NO. | Lowest bits; small brace below, line to note 9. For a two-channel interface: 3 bits (text p115) | p115 text and figure |
| 6 | note | EXTENDED DEVICE ADDR. (IOXT)SHOULD BE ZERO FOR CURENT EXSISTING DEVICES - ALL ZEROs -> OK | Spelling as printed (CURENT, EXSISTING). The all-zero test gives the OK signal of Figs. III.2.9/III.2.10 | p115 |
| 7 | note | C SHOULD BE ZERO |  | p115 |
| 8 | note | DEVICE NO. USED TO FIND DEVICE EQUAL |  | p115 |
| 9 | note | REGISTER NO. IN SELECTED DEVICE i.e. NOT USED TO FIND DEVICE EQUAL |  | p115 |

## Drawing (redrawn from the scan)

![Fig. III.2.8 redrawn](./p115-fig-III.2.8.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG, field table. Format diagram: no PlantUML/WaveDrom.

## Open and inferred points

- OPEN: the bit where DEVICE NO. ends and REG.NO. starts is not printed. The text says three register number bits for a two-channel interface, so REG.NO. = bits 2-0 and DEVICE NO. = bits 9-3 there (INFERRED); other interfaces may differ.
- OPEN: Fig. III.2.9 shows the latch fed with bits 10..0 and C inside "DEVICE REG. ADDRESS"; whether C takes part in the compare is not stated ("C SHOULD BE ZERO").

## Checked

- Checked against PDF page 115.
- Figure pages named on this page: [Fig. III.2.9](./p117-fig-III.2.9.md), [Fig. III.2.10](./p118-fig-III.2.10.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

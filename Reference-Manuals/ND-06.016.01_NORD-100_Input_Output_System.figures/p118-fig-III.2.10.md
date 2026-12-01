# Figure III.2.10 - Device Identification Logic on Multi Device I/O Interfaces (PIO Interfaces) (printed sideways)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 118.
Back to the manual: [page 118](../ND-06.016.01_NORD-100_Input_Output_System.md#page-118)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG, element/connection table. Block diagram: no PlantUML/WaveDrom.

## The original

![Scan of Fig. III.2.10](./p118-fig-III.2.10.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Source |
|---|---|---|---|---|
| 1 | bus (double line, cross-hatched part) | NORD-100 BUS BD0-23 | Across the top | p118 |
| 2 | hollow double arrow (vertical) | - | Bus <-> transceiver, crossing the dashed frame | p118 |
| 3 | dashed frame | - | Whole interface, top-right corner cut off at an angle | p118 |
| 4 | 3-D box | DATA/ADDRESS TRANCEIVER (sic) | Controls: ENABLE OUT (arrow in from the left, a short arrow down beside it), ENABLE IN (arrow in from the right, a short arrow up beside it) | p118 |
| 5 | cross-hatched bus | INTERNAL DEVICE BUS | Down from the transceiver | p118 |
| 6 | hatched bus | DATA TO/FROM DEVICE REGISTERS | Branch to the right, ends in a break mark in the device-dependent part | p118 |
| 7 | hollow head | 11-15 | Into ALL ZERO DETECT | p118 |
| 8 | 3-D box | ALL ZERO DETECT | Thin arrow down into the OK field | p118 |
| 9 | 3-D register | O K | DEV. REG. ADDR. / DEV. NO. | REG.NO.; 10 ... 0 | Dashed line between the top and bottom rows; fed by a hollow arrow from the internal bus | p118 |
| 10 | pin circle + line | BAPR; Ca.20 | From backplane pin circle Ca.20 into the register (no arrowhead) | p118 |
| 11 | thin arrow | OK | Down out of the OK field | p118 |
| 12 | hatched bus + hollow head | DEVICE REGISTER NO. | REG.NO. -> REGISTER NO. DECODER (crosses the dashed divider) | p118 |
| 13 | 3-D box | REGISTER NO. DECODER | Outputs: four arrows, dots, one arrow; brace: CLOCK/ENABLE SIGNALS TO SELECTED REGISTER | p118 |
| 14 | hatched bus + hollow head | IOX DEV. NO. | DEV. NO. -> COMPARE box | p118 |
| 15 | 3-D box | THUMB WHEEL SELECT DEV. NO. | Hollow arrow PROM ADDRESS to the PROM | p118 |
| 16 | 3-D box | DEVICE NUMBER PROM | Hollow arrow INTERFACE DEV. NO. to the compare box | p118 |
| 17 | 3-D box | COMPARE FOR EQUAL DEVICE NUMBER |  | p118 |
| 18 | 3-D box | AND | Inputs: OK (arrow), BIOXE from pin circle Cc19 (arrow). Output ENABLE COMPARE up into the compare box | p118 |
| 19 | thin arrow + dot | DEVICE EQUAL -START I/O CYCLE ON EQUAL DEVICE | Compare output right; from a junction dot a line goes up and right, arrow up into the decoder | p118 |
| 20 | dashed divider + dashed legend boxes | DEVICE INDEPENDENT PART; DEVICE IDEPENDENT (sic) PART A, B, C or D | Dashed vertical line: left = device independent (shared), right = one copy per device A-D | p118 |

- Pin circles Ca.20 (BAPR) and Cc19 (BIOXE) agree with the App. F pin table (a20, c19) per ND-100-BUS-CYCLES.md.

## Drawing (redrawn from the scan)

![Fig. III.2.10 redrawn](./p118-fig-III.2.10.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG, element/connection table. Block diagram: no PlantUML/WaveDrom.
- OPEN - the figure shows ONE thumbwheel, PROM and comparator on the device independent side, but the text on p115 says each device has its own PROM, thumbwheel and comparator; drawn exactly as printed.

## Open and inferred points

- The right-hand legend is printed "DEVICE IDEPENDENT"; from the text (p115: one PROM, thumbwheel and comparator per peripheral) it means DEVICE DEPENDENT (INFERRED).
- OPEN: the figure shows ONE thumbwheel, PROM and comparator on the device independent side, but the text on p115 says each device has its own PROM, thumbwheel and comparator; drawn exactly as printed.

## Checked

- Checked against PDF page 118.
- Figure pages named on this page: [Fig. III.2.9](./p117-fig-III.2.9.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

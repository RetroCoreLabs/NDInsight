# Figure IV.2.6 - IDENT Control Logic Implemented on Single Device Controllers (DMA Controllers)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 131.
Back to the manual: [page 131](../ND-06.016.01_NORD-100_Input_Output_System.md#page-131)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: A block/circuit diagram: SVG + a table of every block, signal and connection. No PlantUML or WaveDrom: it has no sequence of steps; the order in time is Figs. IV.2.3 and IV.2.5.

## The original

![Scan of Fig. IV.2.6](./p131-fig-IV.2.6.scan.png)

## Phases

ND names no phase in this figure.

## Element table (every block, signal and connection)

| # | Path | Who | What happens / element | ND text (verbatim) | Source |
|---|---|---|---|---|---|
| 1 | - | bus | Hatched NORD-100 bus band carrying a PLXX box, break marks at both ends. Three taps down: #1 (solid hatch, double-headed hatched arrow), #2 and #N (dashed hatch) | NORD-100 BUS; PLXX | Fig. IV.2.6 p131 |
| 2 | - | frames | Three stacked frames: #N, # 2, and the front one labelled IN INTERFACE # 1 | # N; # 2; IN INTERFACE # 1 | Fig. IV.2.6 p131 |
| 3 | - | interface | ADDRESS/DATA TRANCEIVER (sic, 3-D) between the bus tap and the internal bus; hatched double-headed arrows above and below | ADDRESS/DATA TRANCEIVER | Fig. IV.2.6 p131 |
| 4 | - | interface | Hatched INTERNAL DEVICE ADDRESS/DATA BUS going right, with break mark | INTERNAL DEVICE ADDRESS/DATA BUS | Fig. IV.2.6 p131 |
| 5 | - | interface | Bits 11-15 (hollow arrow) into ALL ZERO; ALL ZERO arrow down into the OK field | 11-15; ALL ZERO | Fig. IV.2.6 p131 |
| 6 | - | interface | Hatched path down with a hatched arrowhead into the address buffer (bit marks 10....5....0) | 10; 5; 0 | Fig. IV.2.6 p131 |
| 7 | - | interface | Address register (3-D): OK field, DEVICE ADDRESS / BUFFER on top, dashed split, lower part PLXX | O K; DEVICE ADDRESS; BUFFER; PLXX | Fig. IV.2.6 p131 |
| 8 | - | interface | BAPR. arrow into the register's right end (clocks it) | BAPR. | Fig. IV.2.6 p131; p129 |
| 9 | - | interface | DEVICE INTERRUPT STATUS line with arrow into the register at bit 0 end (latched with BAPR) | DEVICE INTERRUPT STATUS | Fig. IV.2.6 p131; p129 |
| 10 | - | interface | Latched status (arrow from the register) and INTERRUPT ON LEVEL into an AND gate (3-D); output arrow STOP IDENT | AND; INTERRUPT ON LEVEL; STOP IDENT | Fig. IV.2.6 p131; p130 |
| 11 | - | interface | Hatched path from the register down; branch '0-5 (PLXX)' with hollow arrowhead into INTERRUPT ON LEVEL CHECK (3-D); its output line up to the AND as INTERRUPT ON LEVEL | 0-5 (PLXX); INTERRUPT ON LEVEL CHECK | Fig. IV.2.6 p131 |
| 12 | - | interface | The hatched path also goes right to a break mark and a brace: TO IOX DEVICE IDENTIFICATION LOGIC | TO IOX DEVICE IDENTIFICATION LOGIC | Fig. IV.2.6 p131; p129 |
| 13 | - | interface | THUMB-WHEEL ADDR. (hollow arrow, break mark at its start) and IDENT (arrow) into DEVICE NUMBER PROM (3-D) | THUMB- WHEEL ADDR.; IDENT; DEVICE NUMBER PROM | Fig. IV.2.6 p131; p130 |
| 14 | - | interface | PROM output (hatched) right to the brace (to IOX identification logic) and down with a hatched arrowhead into BUFFER | IDENT CODE OUTPUT FROM DEV. NO. PROM; PROM ADDR. =TH. WHEEL + IDENT | Fig. IV.2.6 p131 |
| 15 | - | interface | IDENT also goes (junction dot) to the BUFFER's top as its enable (arrow) | IDENT | Fig. IV.2.6 p131 |
| 16 | - | interface | BUFFER (vertical, 3-D) output: hatched path left, up the left side and right with a hatched arrowhead into the internal bus = ident code onto BD | B U F F E R | Fig. IV.2.6 p131; p130 |
| 17 | - | interface | Pin circle Ca.22 BINIDENT -> junction dot -> INVERT (3-D, triangle) -> BINIDENT -> AND (3-D) -> IDENT (arrow) | Ca.22; BINIDENT; INVERT; AND; IDENT | Fig. IV.2.6 p131; p130 |
| 18 | - | interface | STOPIDENT -> junction dot -> AND (second input) and OR (first input) | STOPIDENT | Fig. IV.2.6 p131; p130 |
| 19 | - | interface | Ca.22 (not inverted) -> OR (second input); OR output (plain line) -> pin circle Cc22 BOUTIDENT | OR; Cc22; BOUTIDENT | Fig. IV.2.6 p131; p130 |

## Drawing (redrawn from the scan)

![Fig. IV.2.6 redrawn](./p131-fig-IV.2.6.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: A block/circuit diagram: SVG + a table of every block, signal and connection. No PlantUML or WaveDrom: it has no sequence of steps; the order in time is Figs. IV.2.3 and IV.2.5.
- No PlantUML or WaveDrom: it has no sequence of steps; the order in time is Figs. IV.2.3 and IV.2.5.

## Open and inferred points

- The left vertical line of the IN INTERFACE # 1 frame and the long left hatched return path are both drawn; the frame line ends at the bottom left with a short horizontal (frame corner).
- Whether the INVERT really is an inverter on an active-low pin (Ca.22 BINIDENT is active low) is INFERRED from the text; the figure only says INVERT.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| hatched bus, PLXX box, break marks, three taps (one solid, two dashed hatch) | yes | n/a | n/a |
| stacked frames # N, # 2, IN INTERFACE # 1 | yes | n/a | n/a |
| 3-D boxes: TRANCEIVER, register, AND (x2), INTERRUPT ON LEVEL CHECK, DEVICE NUMBER PROM, BUFFER, INVERT, OR | yes | n/a | n/a |
| plain box ALL ZERO; ellipses Ca.22, Cc22 | yes | n/a | n/a |
| hatched paths and hatched arrowheads; hollow arrows 11-15, 0-5 (PLXX), THUMB-WHEEL ADDR. | yes | n/a | n/a |
| thin arrows: BAPR., DEVICE INTERRUPT STATUS, register -> AND, INTERRUPT ON LEVEL -> AND, AND -> STOP IDENT, IDENT -> PROM, IDENT -> BUFFER | yes | n/a | n/a |
| gate wiring with 3 junction dots (IDENT, Ca.22, STOPIDENT) | yes | n/a | n/a |
| brace and TO IOX DEVICE IDENTIFICATION LOGIC; PROM note text | yes | n/a | n/a |

## Checked

- Checked against PDF page 131 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. IV.2.3](./p125-fig-IV.2.3.md), [Fig. IV.2.5](./p128-fig-IV.2.5.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

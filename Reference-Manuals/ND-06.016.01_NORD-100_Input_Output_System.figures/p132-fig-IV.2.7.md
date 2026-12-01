# Figure IV.2.7 - IDENT Control Logic Implemented on Multi Device Controllers (PIO Interfaces)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 132.
Back to the manual: [page 132](../ND-06.016.01_NORD-100_Input_Output_System.md#page-132)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: A block/circuit diagram: SVG + table of every block, signal and connection. No PlantUML or WaveDrom (no sequence; the order in time is Figs. IV.2.3/IV.2.5).

## The original

![Scan of Fig. IV.2.7](./p132-fig-IV.2.7.scan.png)

## Phases

ND names no phase in this figure.

## Element table (every block, signal and connection)

| # | Path | Who | What happens / element | ND text (verbatim) | Source |
|---|---|---|---|---|---|
| 1 | - | interface | Hatched double-headed arrow TO/FROM NORD-100 BUS; a hatched path from the left comes in with a hatched arrowhead | TO/FROM NORD-100 BUS | Fig. IV.2.7 p132 |
| 2 | - | interface | Register (3-D) with bit marks 10....5....0 and a torn (zig-zag) part: fields OK, (gap), PLXX, INT A, INT B, and dashed INT C, INT D | OK; PLXX; INT A; INT B; INT C; INT D | Fig. IV.2.7 p132 |
| 3 | - | interface | BAPR arrow into the register's left end | BAPR | Fig. IV.2.7 p132 |
| 4 | - | devices | INTERRUPT STATUS ON DEVICE A (solid) and B (solid), C and D (dashed) come from the right and go down with arrows into INT A..D | INTERRUPT STATUS ON DEVICE A | Fig. IV.2.7 p132 |
| 5 | - | interface | AND gates (3-D): A, B solid; two dashed. Each gets INT x (arrow down) and x INT ON LEVEL (arrow down) | AND | Fig. IV.2.7 p132 |
| 6 | - | interface | AND outputs A, B (solid), C, D (dashed) into DEVICE INTERRUPT PRIORITY ENCODER (3-D) | A; B; C; D; DEVICE INTERRUPT PRIORITY ENCODER | Fig. IV.2.7 p132; p130 |
| 7 | - | interface | Encoder output on the left: arrow down STOPIDENT IF ANY INPUT IS ACTIVE | STOPIDENT IF ANY INPUT IS ACTIVE | Fig. IV.2.7 p132 |
| 8 | - | interface | Encoder outputs at the bottom: 2 solid + 2 dashed lines to the right with arrows: LINE SPES. DEVICE TO ANSWER (sic) | LINE SPES. DEVICE TO ANSWER | Fig. IV.2.7 p132 |
| 9 | - | interface | Hatched path down from the PLXX field (break mark at its bottom), branch right along the device columns; hollow arrows up into two INTERRUPT ON LEVEL CHECK boxes (3-D) | INTERRUPT ON LEVEL CHECK | Fig. IV.2.7 p132 |
| 10 | - | devices | Check outputs up and left: A INT ON LEVEL, B INT. ON LEVEL into the AND gates | A INT ON LEVEL; B INT. ON LEVEL | Fig. IV.2.7 p132 |
| 11 | - | devices | Dashed vertical lines split the columns DEVICE A / DEVICE B / DEVICE C, D (labels top and bottom); the bus band ends in a break mark | DEVICE A; DEVICE B; DEVICE C, D | Fig. IV.2.7 p132 |
| 12 | - | interface | DEV. NO. PROM A and DEV. NO. PROM B: hatched outputs right with break marks, tap down into BUFF; BUFF A output = hatched hollow arrow into the left hatched bus; BUFF B output = plain hollow arrow; a dashed line goes on below BUFF B (C, D) | DEV. NO. PROM A; DEV. NO. PROM B; BUFF | Fig. IV.2.7 p132 |
| 13 | - | interface | Box INT. ON LEVEL ? (3-D): STOPIDENT arrow in at the top, pin Ca.22 BINIDENT line in from the left, line out to pin Cc22 BOUTIDENT, arrow down IDENT | STOPIDENT; INT. ON LEVEL ?; Ca.22; BINIDENT; Cc22; BOUTIDENT; IDENT | Fig. IV.2.7 p132; p130 |

## Drawing (redrawn from the scan)

![Fig. IV.2.7 redrawn](./p132-fig-IV.2.7.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: A block/circuit diagram: SVG + table of every block, signal and connection. No PlantUML or WaveDrom (no sequence; the order in time is Figs. IV.2.3/IV.2.5).
- No PlantUML or WaveDrom (no sequence; the order in time is Figs. IV.2.3/IV.2.5).

## Open and inferred points

- How the PROMs get their IDENT/thumbwheel inputs and BUFF enables is not drawn here (only in Fig. IV.2.6).
- The BUFF B output arrow is drawn hollow-plain, BUFF A hatched; whether that means anything is not stated.
- The hatched path between register and device checks has a break mark at its lower end (continues, not drawn).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| TO/FROM NORD-100 BUS hatched double arrow; left hatched path with hatched arrowhead; long left hatched line | yes | n/a | n/a |
| register with OK, torn part, PLXX, INT A, INT B, dashed INT C, INT D, bit marks | yes | n/a | n/a |
| BAPR arrow | yes | n/a | n/a |
| 4 status lines from the right (2 solid, 2 dashed) with arrowheads | yes | n/a | n/a |
| 4 AND gates (2 solid, 2 dashed), 8 input arrows | yes | n/a | n/a |
| encoder, inputs A B C D, STOPIDENT IF ANY INPUT IS ACTIVE, 4 output lines LINE SPES. DEVICE TO ANSWER | yes | n/a | n/a |
| 2 INTERRUPT ON LEVEL CHECK boxes on the hatched branch, hollow arrows up; A INT ON LEVEL, B INT. ON LEVEL lines | yes | n/a | n/a |
| dashed column lines, DEVICE A/B/C, D labels top and bottom, INTERRUPT STATUS ON DEVICE A label | yes | n/a | n/a |
| DEV. NO. PROM A/B, BUFF x2, hatched vs plain hollow output arrows, dashed continuation | yes | n/a | n/a |
| INT. ON LEVEL ? box with Ca.22 / Cc22 pins, STOPIDENT in, IDENT out | yes | n/a | n/a |

## Checked

- Checked against PDF page 132 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. IV.2.3](./p125-fig-IV.2.3.md), [Fig. IV.2.5](./p128-fig-IV.2.5.md), [Fig. IV.2.6](./p131-fig-IV.2.6.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# Figure III.2.2 - NORD-100 Instruction Entry Point Generation (printed sideways)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 103.
Back to the manual: [page 103](../ND-06.016.01_NORD-100_Input_Output_System.md#page-103)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: SVG, element table. Block diagram: no PlantUML/WaveDrom (no steps in time; the two paths are shown by the dashed map-to-microprogram arrows).

## The original

![Scan of Fig. III.2.2](./p103-fig-III.2.2.scan.png)

## Element table

| # | Kind | ND text (verbatim) | What it is / connects to | Source |
|---|---|---|---|---|
| 1 | box | PRIV. INSTR. NOT LEGAL | Left of the dashed MMS line. Line to the upper marked entry of the micro-address map, arrowhead at the map, junction dot where the IDB riser meets it | p103 |
| 2 | box | PRIV. INSTR. IS LEGAL | Same, to the lower marked map entry, junction dot on the riser | p103 |
| 3 | dashed line + label | DECODED ON MMS MODULE | Dashed vertical line with a dashed foot to the left: everything left of it is on the MMS module | p103 |
| 4 | 3-D block | MICRO-ADDRESS MAP; 3777 (top); 0 (bottom) | Map table, addresses 0..3777 (octal, INFERRED from ND habit). Two thin marked entries, one per PRIV box; each entry ends in a dot on its right edge | p103 |
| 5 | line | IDB 0-15 riser | Plain line from the IDB 0-15 bus up the left side to both PRIV lines (two junction dots): opcode bits and the legal/not legal bit together form the map address (text p101) | p103; text p101 |
| 6 | solid arrows (2) | - | From each marked map entry (dot) to box MICRO-PROGRAM SEQUENCER | p103 |
| 7 | box | MICRO- PROGRAM SEQUENCER | Takes the map output | p103 |
| 8 | hollow wide arrow | MICRO ADDRESS | Wide hollow arrow out of the sequencer to the right | p103 |
| 9 | 3-D block | MICRO PROGRAM; 63 (left), 0 (right) | Microprogram store, 64-bit words. Drawn with two wavy breaks | p103 |
| 10 | entry | ERROR | Upper entry of the microprogram | p103 |
| 11 | entry | EXECUTE PRIVILEGD INSTRUCTION  (sic: PRIVILEGD) | Lower entry, below the first break | p103 |
| 12 | dashed arrow | - | Upper (NOT LEGAL) map entry -> ERROR (the map points there; text p101) | p103; text p101 |
| 13 | dashed curved arrow | - | Lower (IS LEGAL) map entry -> EXECUTE PRIVILEGD INSTRUCTION | p103 |
| 14 | curved solid arrow | - | From a dot in the ERROR entry to bit 6 of the interrupt register | p103 |
| 15 | 3-D register (broken) | INTERNAL INTERRUPT DETECT REGISTER -11D; bit 6 = PI | PI = privileged instruction fault bit (INFERRED from the name) | p103 |
| 16 | 3-D register | GPR; 15 .. 0; "GPR holds instruction to be executed" | Double-headed arrow between GPR and IDB 0-15 | p103 |
| 17 | bus line | IDB 0-15 | Internal data bus, from DBR left to the riser (item 5) | p103 |
| 18 | 3-D register | DBR (letters stacked D B R) | Fed from the right by an arrow labelled NORD-100 BUS / INSTRUCTIONS FROM MAIN MEMORY; output to IDB | p103 |
| 19 | 3-D register | MMR (letters stacked M M R) | Fed from the right by INSTRUCTIONS FROM CACHE; output left and up into IDB with an arrowhead on IDB | p103 |
| 20 | legend | GPR: General Purpose holding Register / DBR: Data Buffer Register / MMR: Memory Management to CPU communication Register | Text under the figure | p103 |

## Drawing (redrawn from the scan)

![Fig. III.2.2 redrawn](./p103-fig-III.2.2.flow.svg)

## What the drawings cannot show exactly like ND

- No timing view. Views made: SVG, element table. Block diagram: no PlantUML/WaveDrom (no steps in time; the two paths are shown by the dashed map-to-microprogram arrows).

## Open and inferred points

- INFERRED: 3777 is octal (map of 2048 entries). The figure does not say.
- INFERRED: PI in the -11D register is the privileged-instruction interrupt bit; the figure only prints "PI" at bit 6.
- OPEN: "-11D" after the register name is printed as is; its meaning (internal interrupt level/code) is not explained on p103.

## Checked

- Checked against PDF page 103.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

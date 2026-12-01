# BEX data register formats: lower limit, upper limit and base, PEA and PES

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 158.  
Back to the manual: [page 158](../ND-06.016.01_NORD-100_Input_Output_System.md#page-158)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p158-fig-u1` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + element table. A bit format: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom. The two sentences printed between the formats are real text and stay in the manual.

## The original

![Scan of the figure on p158](./p158-fig-u1.scan.png)

## Phases

ND names no phase in this figure.

## Element table

🔹n = element number, the same number as the blue pills in the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | format | 15 / 8 7 / 0; NOT ASSIGNED | LOWER LIMIT*; READ/WRITE LOWER LIMIT | Bits 15-8 not assigned, bits 7-0 lower limit; read and write | box row 1; label at the right | p158 |
| 🔹2 | format | NOT ASSIGNED | UPPER LIMIT*; READ/WRITE UPPER LIMIT | Bits 7-0 upper limit; read and write | box row 2 | p158 |
| 🔹3 | format | NOT ASSIGNED | BASE*; WRITE BASE | Bits 7-0 base; write only (no READ printed) | box row 3 | p158 |
| 🔹4 | format | 15 / 0; LEAST  MEMORY ADDRESS; READ PEA | All 16 bits: low part of the failing memory address | one box; label at the right | p158 |
| 🔹5 | format | 15 14 13 12 / 8 7 / 0; F | D | FA | C4 .............. C0 | Most Memory Address; READ PES | Bit 15 F (fetch), 14 D (DMA), 13 FA (fatal), 12-8 syndrome C4..C0, 7-0 high part of the address | one box in five fields; label at the right | p158; bit text under the figure |

## Drawing (redrawn from the scan)

![Redrawn](./p158-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- Nothing left out.

## Open and inferred points

- OPEN: 'Most Memory Address' has 8 bits and 'LEAST MEMORY ADDRESS' 16, giving a 24-bit address; the text does not say how many of the 8 high bits are used.

## Checked

- Checked against PDF page 158 (400 dpi page, 1200 dpi crops). Marks ticked: three-row box with 15 / 8 7 / 0 and the stars; labels READ/WRITE LOWER LIMIT, READ/WRITE UPPER LIMIT, WRITE BASE; PEA box with 15 / 0 and READ PEA; PES box with 15 14 13 12 / 8 7 / 0, five fields and the dotted C4 .... C0, READ PES.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

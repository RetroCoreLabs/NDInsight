# Figure VI.3.1 - Memory Address Routing

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 150.  
Back to the manual: [page 150](../ND-06.016.01_NORD-100_Input_Output_System.md#page-150)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.  
Views made: SVG + element table. A picture of parts and connections: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom. The address test and the sum the BEX makes are text on p151, not drawn; they are listed under 'Facts from the text'.

## The original

![Scan of Fig. VI.3.1](./p150-fig-VI.3.1.scan.png)

## Phases

ND names no phase in this figure.

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | crate (3-D box) | - | One card crate | box with top face and right side face; a narrow band down its left side | Fig. VI.3.1 p150 |
| 2 | label + arrow | BEX MODULE | The BEX card | bold vertical line just inside the left band; leader with filled arrowhead from the label to the line's top | p150 |
| 3 | label + arrow | NORD-100 CARD CRATE | The crate | leader with filled arrowhead to the crate's top edge | p150 |
| 4 | two dashed lines | - | Two dashed horizontal lines across the crate (cards, INFERRED; not named) | dashed, from the BEX line to the right side | p150 |
| 5 | backplane + label | NORD-100 BUS BACKPLANE | The backplane of the crate | rectangle near the bottom with two slots at the left and two at the right; plain leader (no arrowhead) from the label to the right-hand slot pair | p150 |
| 6 | arrow + text | CRATE ADDRESS | The BEX puts a crate address on the crate's own backplane | arrow from the BEX line to the right, through the two left slots; text right of the arrowhead | p150 |
| 7 | line + arrow | PRESENTED ADDRESS | The address on the bus reaches this crate's BEX | line from the left; a small hump where it meets the vertical; arrow up into the crate at the BEX line | p150 |
| 8 | arrow | TO NEXT CRATE | The same address goes on to the next crate | line continues right with a filled arrowhead | p150 |

## Facts from the text (not drawn in the figure)

- All crates see the memory address at the same time; every BEX tests it in parallel (p151).
- Test, as printed on p151: LL ≤ PRESENTED ADDRESS < UL (the OCR text of p151 wrote '<' for the first sign).
- Only one BEX should find the address between its limits; that BEX starts a memory cycle in its crate (p151).
- CRATE ADDR. = PRESENTED ADDR. − LL + BASE (p151). Below 1 M word LL is set equal to BASE, so CRATE ADDR. = PRESENTED ADDR. (p151).
- A BEX in a crate without memory should have its limit registers set to 0 (p150).

## Drawing (redrawn from the scan)

![Fig. VI.3.1 redrawn](./p150-fig-VI.3.1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: no steps in time, no branch and no signal timing in this figure.
- The hump where PRESENTED ADDRESS meets the vertical line is drawn as a small arc, as on the scan.

## Open and inferred points

- The two dashed horizontal lines in the crate are not named in the figure or the text; read as cards (INFERRED).
- The narrow band down the crate's left side is not named (crate side wall, INFERRED).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| crate with top and side face, left band | yes | n/a | n/a |
| bold BEX line and BEX MODULE leader with arrowhead | yes | n/a | n/a |
| NORD-100 CARD CRATE leader with arrowhead | yes | n/a | n/a |
| two dashed lines | yes | n/a | n/a |
| backplane with 2 + 2 slots, NORD-100 BUS BACKPLANE leader without arrowhead | yes | n/a | n/a |
| CRATE ADDRESS arrow | yes | n/a | n/a |
| PRESENTED ADDRESS line, hump, arrow up, TO NEXT CRATE arrow | yes | n/a | n/a |

## Checked

- Checked against PDF page 150 (rendered at 300 dpi, small details at 900 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

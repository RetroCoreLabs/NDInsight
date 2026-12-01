# Figure VI.5.2 - Illustration – BEX Internal Wiring

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 162.  
Back to the manual: [page 162](../ND-06.016.01_NORD-100_Input_Output_System.md#page-162)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + element table. A picture of parts and how they are placed: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom. The SVG is a plan redraw of a 3-D drawing: parts and what joins what follow the scan, shapes are simplified.

## The original

![Scan of the figure on p162](./p162-fig-VI.5.2.scan.png)

## Phases

ND names no phase in this figure.

## Element table

🔹n = element number, the same number as the blue pills in the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | crate | NORD-100 CARD CRATE | The card crate, seen from below/behind; edges drawn torn at the left and top | outline with torn edges | Fig. VI.5.2 p162 |
| 🔹2 | connector | B | Connector B on the crate (left) | flat connector under the crate | p162 |
| 🔹3 | connector | A | Connector A on the crate (right) | flat connector under the crate | p162 |
| 🔹4 | dimension x2 | ≈10 cm | Each termination plug sits about 10 cm from the crate connector | two-headed arrow between connector and plug, on each cable | p162; text p162 |
| 🔹5 | label + 2 arrows | TERMINATION PLUGS | One plug across each internal cable | two arrows from the label to the two plugs | p162 |
| 🔹6 | label + 2 arrows | INTERNAL 1:1 CABLE | Two flat cables from the crate connectors to the adapter; B's cable goes to the lower adapter connector, A's to the upper | two arrows from the label into the two cables; wavy breaks near the far ends | p162 |
| 🔹7 | cable ends | - | Each internal cable ends in a connector that plugs into the adapter | two long connector bodies against the adapter bar | p162 |
| 🔹8 | label + arrow | 1969 BEX ADAPTER (mounted in plug panel) | The adapter board in the plug panel | arrow from the label to the lower end of the long bar | p162 |
| 🔹9 | arrow | - | An arrow with no label points down at the upper end of the adapter bar | plain arrow from the top | p162 |
| 🔹10 | label + cables | EXTERNAL 1.1 CABLES FROM A CRATE | Two external cables (connector with a round cable) plug into the other side of the adapter | two connectors, each with two cable lines going off right | p162 |

## Drawing (redrawn from the scan)

![Redrawn](./p162-fig-VI.5.2.flow.svg)

## What the drawings cannot show exactly like ND

- The 3-D look (slant, thickness, round external cables) is not copied; the SVG is a flat plan.
- Cable widths and curves are simplified.

## Open and inferred points

- OPEN: 'EXTERNAL 1.1 CABLES' - the scan shows one dot, where the internal label has '1:1'. Copied as printed; it may be a lost dot.
- OPEN: '1969' in '1969 BEX ADAPTER' is read at 1200 dpi; the second digit is faint.
- OPEN: the arrow at the top right has no label; what it points at (the adapter bar, or a connector on it) is not said.
- OPEN: which adapter connector is AIN and which BIN, and which is the A or B side, is not marked in the figure.

## Checked

- Checked against PDF page 162 (400 dpi page, 1200 dpi crops). Marks ticked: crate outline with torn edges and NORD-100 CARD CRATE; connectors B and A; two internal flat cables; two termination plugs and two ≈10 cm arrows; TERMINATION PLUGS label with two arrows; INTERNAL 1:1 CABLE label with two arrows; wavy cable breaks and two cable-end connectors; adapter bar, 1969 BEX ADAPTER (mounted in plug panel) and its arrow; unlabelled arrow at the top right; two external connectors with cables and EXTERNAL 1.1 CABLES FROM A CRATE; caption.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

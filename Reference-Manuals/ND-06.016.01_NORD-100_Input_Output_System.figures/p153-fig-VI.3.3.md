# Figure VI.3.3 - Upper Left Corner of a BEX Module seen from the Top of the Module

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 153.  
Back to the manual: [page 153](../ND-06.016.01_NORD-100_Input_Output_System.md#page-153)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + element table. A picture of parts and how they are placed: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom.

## The original

![Scan of the figure on p153](./p153-fig-VI.3.3.scan.png)

## Phases

ND names no phase in this figure.

## Element table

🔹n = element number, the same number as the blue pills in the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | card edge | - | The top edge of the BEX card seen end-on, with a small tab at the left end; the right end is drawn torn (the card goes on) | long bar; small tab at the left; wavy end at the right | Fig. VI.3.3 p153 |
| 🔹2 | six switches | - | Six switch bodies, each a square with a round knob | six squares with a circle | p153 |
| 🔹3 | brace + labels | Most  Least / Lower Limit Switches | Switches 1-2: lower limit, most then least significant | 'Most' and 'Least' over a brace, label under it | p153 |
| 🔹4 | brace + labels | Most  Least / Upper Limit Switches | Switches 3-4: upper limit | same | p153 |
| 🔹5 | brace + labels | Most  Least / Base switches | Switches 5-6: base | same; ND writes 'switches' in lower case here | p153 |
| 🔹6 | display + brace | Lower Limit Display | First display: a box holding a three-digit display | box with inner frame and three circles; brace and label | p153 |
| 🔹7 | display + brace | Upper Limit Display | Second display | same | p153 |
| 🔹8 | display + brace | Base Display | Third display | same | p153 |

## Drawing (redrawn from the scan)

![Redrawn](./p153-fig-VI.3.3.flow.svg)

## What the drawings cannot show exactly like ND

- The shading and the slight perspective of the bar are not copied.

## Open and inferred points

- The task note said Fig. VI.3.2 shows these parts 'in another order'. Checked against both scans: the left-to-right order is the same in both (lower, upper, base switches; lower, upper, base displays). What differs is the view (front against top edge), the layout (two groups against one row), the labels (MSS/LSS against Most/Least, 'Lower Limit' against 'Lower Limit Switches'), and that VI.3.3 leaves out the thumbwheel, LED and toggle switches.
- The display in VI.3.2 is drawn as a package with pins; in VI.3.3 as a box with three circles. Whether each circle is one digit is INFERRED from 'three-digit' look only.

## Checked

- Checked against PDF page 153 (400 dpi page, 1200 dpi crops). Marks ticked: bar with left tab and torn right end; six switch squares with circles; Most/Least x3 and three braces with labels; three display boxes with three circles, three braces and labels; caption.
- The front view of the same card: [Fig. VI.3.2](./p152-fig-VI.3.2.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

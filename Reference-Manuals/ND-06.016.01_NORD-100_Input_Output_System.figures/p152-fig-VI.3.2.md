# Figure VI.3.2 - Physical Placement of Switches and Indicators on a BEX Module

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 152.  
Back to the manual: [page 152](../ND-06.016.01_NORD-100_Input_Output_System.md#page-152)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.  
Views made: SVG + element table. A picture of parts and connections: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. VI.3.2](./p152-fig-VI.3.2.scan.png)

## Phases

ND names no phase in this figure.

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | board outline | - | The BEX card seen from the front (component side, INFERRED) | top edge drawn as two lines; side edges; bottom edge with connectors | Fig. VI.3.2 p152 |
| 2 | six switches | MSS LSS MSS LSS MSS LSS | Three pairs of switches, each pair a most and a least significant switch | six upright boxes, text turned a quarter turn | p152 |
| 3 | braces + labels | Lower Limit / Upper Limit / Base | Which pair sets which register | a brace under each pair, label under the brace; one arrow up to each label | p152 |
| 4 | leader | LOWER/UPPER LIMIT AND BASE ADDRESS SWITCHES | Names the six switches | line from the label left, then up to the Upper Limit arrow; a cross-line joins the Lower Limit and Base arrows | p152 |
| 5 | display + leader | LOWER LIMIT DISPLAY | First display package (left) | arrow up into the package from a leader | p152 |
| 6 | display + leader | UPPER LIMIT DISPLAY | Second display package | arrow up into the package | p152 |
| 7 | display + leader | BASE SETTING DISPLAY | Third display package | arrow up into the package | p152 |
| 8 | thumbwheel + leader | BEX NO. THUMBWHEEL  (TH1) | Sets the BEX number 0-7 (p153) | square with a notched top; arrow up into it | p152; p153 |
| 9 | LED + leader | VITAL ON/OFF INDICATOR | Yellow LED; lit when the VITAL switch is OFF (p153) | small LED symbol with two legs; arrow up | p152; p153 |
| 10 | toggle + leader | VITAL SWITCH | How this BEX reports a power fail in its crate (p153) | toggle switch, lever up to the right; arrow up | p152; p153 |
| 11 | toggle + leader | ALLOW SWITCH | Should always be ON (p153) | toggle switch, lever up to the right; arrow up | p152; p153 |
| 12 | legend | MSS: MOST SIGNIFICANT SWITCH / LSS: LEAST SIGNIFICANT SWITCH | Key to the switch labels | two lines of text | p152 |
| 13 | edge connectors | C  B  A | The three backplane connectors, C at the left, A at the right | three connector shapes on the bottom edge | p152 |

## Drawing (redrawn from the scan)

![Fig. VI.3.2 redrawn](./p152-fig-VI.3.2.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: no steps in time, no branch and no signal timing in this figure.
- Display packages, thumbwheel, LED and toggles are drawn as simple symbols with ND's shapes; pin counts are not copied exactly.

## Open and inferred points

- The third display package is drawn with more pins than the other two; whether this means anything is OPEN (drawn the same here).
- Fig. VI.3.3 (p153, not redrawn here) shows the same switches seen from the top of the module in a different left-to-right order (lower limit, upper limit, base switches, then lower limit, upper limit and base displays).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| board top edge (double line), sides, bottom with C B A connectors | yes | n/a | n/a |
| six MSS/LSS boxes, three braces, Lower Limit / Upper Limit / Base | yes | n/a | n/a |
| three arrows to the labels, cross-line and leader to LOWER/UPPER LIMIT AND BASE ADDRESS SWITCHES | yes | n/a | n/a |
| three displays, thumbwheel, LED, two toggles, seven leaders with arrowheads and labels | yes | n/a | n/a |
| MSS/LSS legend | yes | n/a | n/a |

## Checked

- Checked against PDF page 152 (rendered at 300 dpi, small details at 900 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

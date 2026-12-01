# Figure VI.2.1 - NORD-100 Bus Extender System

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 147.  
Back to the manual: [page 147](../ND-06.016.01_NORD-100_Input_Output_System.md#page-147)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.  
Views made: SVG + element table. A picture of parts and connections: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. VI.2.1](./p147-fig-VI.2.1.scan.png)

## Phases

ND names no phase in this figure.

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | label + arrow | BEX NO. 0 (MASTER BEX) | The master bus extender, in crate A | long vertical arrow from the label down into the last drawn slot of crate A; bold card line in the slot | Fig. VI.2.1 p147 |
| 2 | label + leader | CPU | The CPU card, in the first slot of crate A | leader from the label left, then down; filled arrowhead into slot 1; bold card line | p147 |
| 3 | label + leader | MMS | Memory management card, in the second slot of crate A | leader left, then down; filled arrowhead into slot 2; bold card line | p147 |
| 4 | crate (3-D box) | CRATE A | The card crate that holds the CPU | box with top face and right side face, both drawn white with an outline | p147 |
| 5 | backplane in crate A | - | Slot row: CPU, MMS (bold), three empty slots (hollow), a dotted line for more slots, the BEX slot (hollow with bold card) | long rectangle near the crate bottom; dotted line between the slots | p147 |
| 6 | text + two arrows | PIO, DMA MEMORY | The slots between MMS and the master BEX hold PIO, DMA and memory cards | left arrow points at the MMS card line, right arrow points at the BEX card line | p147 |
| 7 | label + arrow | BEX NO. 1 | Bus extender no. 1, in slot 1 of crate B | vertical arrow into slot 1; bold card line | p147; text p148 NOTE 3 |
| 8 | crate (3-D box) | CRATE B / PIO, DMA MEMORY | Second crate: BEX in slot 1, three empty slots, dotted line, one more slot; PIO, DMA MEMORY between the BEX and the right side | same box shape as crate A; left arrow points at the BEX card, right arrow points toward the crate's right side | p147 |
| 9 | dashed line | - | Crates C to G left out (the chain goes on) | dashed horizontal line between crate B and crate H | p147 |
| 10 | label + arrow | BEX NO. 7 | Bus extender no. 7, in slot 1 of crate H (the last possible crate) | vertical arrow into slot 1; bold card line | p147 |
| 11 | crate (3-D box) | CRATE H / PIO, DMA MEMORY | Last crate: BEX in slot 1, FOUR empty slots (one more than crate B), dotted line, one more slot | same box shape | p147 |
| 12 | cable | - | Cable from crate A to crate B: from A's right-hand arrow, down, right, up into B's left-hand arrow | thick line; filled arrowheads pointing up into both crates | p147 |
| 13 | cable | - | Cable from crate A's left-hand arrow, down, right, up into B's right-hand arrow; the same thick line also runs on to the right, through a dashed break, up into H's right-hand arrow | thick line with a T-joint under crate B; dashed break between B and H | p147 |
| 14 | cable | - | Second line to crate H: starts just right of B's right-hand arrow at the inner (upper) level, runs through a dashed break, up into H's left-hand arrow | thick line; at its left end the scan shows a small gap, no joint, to B's right-hand arrow (OPEN) | p147, 900 dpi crop |
| 15 | label | CRATE INTERCONNECTION CABLES | Names the thick lines | text under the cables | p147 |

## Drawing (redrawn from the scan)

![Fig. VI.2.1 redrawn](./p147-fig-VI.2.1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: no steps in time, no branch and no signal timing in this figure.
- The 3-D slant of the crates is not copied exactly.
- The thick cable lines are drawn at one width; ND's widths vary a little.

## Open and inferred points

- Cable joints under crate B: the outer line from A has a T-joint at B's right-hand arrow and runs on to H; the inner line toward H starts beside B's right-hand arrow with a small gap and no visible joint. Drawn as printed; whether the gap means anything is OPEN.
- Crate H shows four empty slots before the dotted line, crate B three. Drawn as printed; meaning (if any) OPEN.
- The two lines per pair match the text 'two cables' (p147); which line is cable A and which is cable B is not marked (OPEN).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| three crates with top and side face, CRATE A/B/H | yes | n/a | n/a |
| card lines CPU, MMS, BEX NO. 0, BEX NO. 1, BEX NO. 7 with their arrows and leaders | yes | n/a | n/a |
| hollow slots: A 3 + 1, B 3 + 1, H 4 + 1; dotted lines | yes | n/a | n/a |
| PIO, DMA MEMORY with two arrows in each crate | yes | n/a | n/a |
| dashed line between B and H | yes | n/a | n/a |
| two cable lines A-B, two lines B-H with dashed breaks, six arrowheads up, the T-joint and the gap under B | yes | n/a | n/a |
| label CRATE INTERCONNECTION CABLES | yes | n/a | n/a |

## Checked

- Checked against PDF page 147 (rendered at 300 dpi, small details at 900 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

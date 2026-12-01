# How the BD0-23 lines are drawn in ND's timing diagrams

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 220 (printed page F-8), section F.1.  
Back to the manual: [page 220](../ND-06.016.01_NORD-100_Input_Output_System.md#page-220)

No figure number in ND's manual: ND printed this drawing without a number or caption, after "The BD0-23 lines are represented as shown below." The name `p220-fig-u2` is ours.

Views made: SVG redraw, a mark table, WaveDrom. No PlantUML and no phases (none named).

## The original

![Scan of the BD0-23 drawing on p220](./p220-fig-u2.scan.png)

## In words

All 24 data and address lines are drawn as one row, BD 0-23. A single plain middle line means the lines carry NO INFORMATION. A long six-sided box with DATA in it means the "BD - LINES CONTAINS DATA" (ND's words). The slanted ends of the box are where the lines change. After the box the plain line comes back: NO INFORMATION again.

## Mark table

| # | Mark on the scan | ND text (verbatim) |
|---|---|---|
| 🔹1 | Row label | BD 0-23 |
| 🔹2 | Plain middle line, left part | brace: NO INFORMATION |
| 🔹3 | Six-sided box with slanted ends | in the box: DATA; brace: BD - LINES CONTAINS DATA |
| 🔹4 | Plain middle line, right part | brace: NO INFORMATION |

## Drawing (redrawn from the scan)

![Redrawn](./p220-fig-u2.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p220-fig-u2.wavedrom-main.json).

![Timing: main](./p220-fig-u2.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- WaveDrom has no braces; they become a "meaning" row of boxes.

## Open points

- None. "CONTAINS" is ND's grammar, kept verbatim.

## Checked

- Checked against PDF page 220 (400 dpi). Marks ticked: label BD 0-23; left plain line; DATA box with slanted ends; right plain line; three braces with NO INFORMATION / BD - LINES CONTAINS DATA / NO INFORMATION.

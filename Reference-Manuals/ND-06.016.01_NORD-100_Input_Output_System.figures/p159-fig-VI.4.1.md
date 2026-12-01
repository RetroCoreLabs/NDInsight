# Figure VI.4.1 - BEX Configuration Example

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 159.  
Back to the manual: [page 159](../ND-06.016.01_NORD-100_Input_Output_System.md#page-159)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing.  
Views made: SVG + element table. A picture of parts and connections: no steps in time, no branch, no signal timing, so no PlantUML and no WaveDrom. The values are given as a table below as well.

## The original

![Scan of Fig. VI.4.1](./p159-fig-VI.4.1.scan.png)

## Phases

ND names no phase in this figure.

## Element table

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 1 | dashed frame | CRATE A | Crate A; frame open at the left side | dashed lines top, under the name, right side and bottom; left side not drawn | Fig. VI.4.1 p159 |
| 2 | dashed frame | CRATE B | Crate B; frame open at the right side | dashed lines top, under the name, left side and bottom; right side not drawn | p159 |
| 3 | hollow double arrow | BEX NO. 0 / BEX NO. 1 | Which BEX card is shown | hollow double-shaft arrow pointing at the label | p159 |
| 4 | card | - | The BEX card, seen edge-on with its front panel; break mark at the top, small knob at the bottom | long upright bar, wavy line at the top | p159 |
| 5 | display | BASE DISPLAY | A: (0), digits 0 0 0. B: (4), digits drawn 4 0 0 from the top | box with three round digit windows, digits turned a quarter turn | p159 |
| 6 | display | UL DISPLAY | A: (4), digits 4 0 0 from the top. B: (10), digits 0 1 0 | same | p159 |
| 7 | display | LL DISPLAY | A: (0), digits 0 0 0. B: (4), digits 4 0 0 from the top | same | p159 |
| 8 | two rotary switches + brace | BASE | A: (0) (0). B: (4) (0) | black round knob with a white pointer, a small ring beside it; brace joins the pair | p159 |
| 9 | two rotary switches + brace | UL | A: (4) (0). B: (A) (0) | same | p159 |
| 10 | two rotary switches + brace | LL | A: (0) (0). B: (4) (0) | same | p159 |
| 11 | list | MEMORY SETTINGS CRATE A | 00 0-64k, 04 64-128k, 10 128-192k, 14 192-256k | heading, rule, four lines | p159 |
| 12 | list | MEMORY SETTINGS CRATE B | 20 256-320k, 24 320-384k, 30 384-448k, 34 448-512k | heading, rule, four lines | p159 |

## The values, as printed

| Setting | Crate A (BEX NO. 0) | Crate B (BEX NO. 1) |
|---|---|---|
| BASE DISPLAY | (0) | (4) |
| UL DISPLAY | (4) | (10) |
| LL DISPLAY | (0) | (4) |
| BASE switches (top, bottom) | (0), (0) | (4), (0) |
| UL switches (top, bottom) | (4), (0) | (A), (0) |
| LL switches (top, bottom) | (0), (0) | (4), (0) |
| MEMORY SETTINGS | 00 0-64k, 04 64-128k, 10 128-192k, 14 192-256k | 20 256-320k, 24 320-384k, 30 384-448k, 34 448-512k |

The OCR text of this page had crate B's LL switches as (0); the scan shows (4) and (0).

## Drawing (redrawn from the scan)

![Fig. VI.4.1 redrawn](./p159-fig-VI.4.1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: no steps in time, no branch and no signal timing in this figure.
- The knob pointers and the digit windows are drawn as plain symbols; ND's shading is not copied.

## Open and inferred points

- Crate B UL switches are printed (A) and (0), but the UL DISPLAY is (10). In Table VI.3.1 (p155; rows = most significant switch, columns = least significant switch) 010 comes from switches 0 and 8, and A with 0 gives 012 or 240. Drawn as printed; the conflict is OPEN.
- Which of the two switches in a pair is MSS and which is LSS is not marked. BASE and LL of crate B, (4) over (0) giving display 004, fit 'top = LSS' under Table VI.3.1 (INFERRED).
- The pointer directions of the rotary switches: 0 points right, 4 points left, A points down to the right. That does not fit a plain 16-step dial (4 would be a quarter turn). Drawn as printed; OPEN.
- The display digits are turned a quarter turn on the scan; the redraw shows them turned the same way, top to bottom as printed. Read with the card turned, they give 004 and 010, matching the values in brackets (INFERRED).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| two dashed frames, open on the outer side, CRATE A / CRATE B | yes | n/a | n/a |
| hollow double arrows, BEX NO. 0 / BEX NO. 1 | yes | n/a | n/a |
| card bars with break mark and knob | yes | n/a | n/a |
| three displays per card with three digits each and the values in brackets | yes | n/a | n/a |
| six rotary switches per card with values, three braces BASE / UL / LL | yes | n/a | n/a |
| two MEMORY SETTINGS lists with rules | yes | n/a | n/a |

## Checked

- Checked against PDF page 159 (rendered at 300 dpi, small details at 900 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

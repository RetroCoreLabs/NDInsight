# Bus arbiter Example 3: CPU and DMA request at the same time, the previous cycle was refresh

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 94.  
Back to the manual: [page 94](../ND-06.016.01_NORD-100_Input_Output_System.md#page-94)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p94-fig-u2` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + WaveDrom + step table. ND printed signal timing (request lines, boxes, times), so a WaveDrom timing view is made from exactly what is printed. No PlantUML: there are no boxes or decisions, only request lines over time.

## The original

![Scan of the figure on p94](./p94-fig-u2.scan.png)

## Phases

ND gives no phase names in these examples. The step table uses the names of Fig. II.3.1 (p87): 🟪 ALLOCATION for a request that is up and waiting (the hatched part of a box), 🟦 TRANSFER for the part where the bus belongs to that requester (the open part of a box), 🟥 RELEASE where the box ends. ⬜ grey = no request, not an ND name. Boundaries chosen: the hatch edge and the box ends as printed. In the WaveDrom the PHASE row shows which requester holds the bus (TRANSFER, blue); the waits show as hatching in each signal row, as ND drew them.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟦 TRANSFER; 🟥 RELEASE; ⬜ no ND name. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟦 TRANSFER | the only one | refresh | Previous cycle was refresh: box with no left edge at the far left of RFREQ | RFREQ open-left box | p94; text '(RFREQ)' |
| 🔹2 | 🟪 ALLOCATION | the only one | CPU, DMA | BREQ and BUSRQ go up at the same moment (DMA cycle steal) | BREQ and BUSRQ boxes start at the same x | p94 |
| 🔹3 | 🟦 TRANSFER | the only one | CPU | The CPU gets the bus at once (no hatching): toggled priority, the previous cycle was DMA-class | BUSRQ box '200-320 ns' | p94; rule p92 |
| 🔹4 | 🟪 ALLOCATION | the only one | DMA | BREQ waits while the CPU has the bus | BREQ box, hatched part | p94 |
| 🔹5 | 🟦 TRANSFER | the only one | DMA | Then DMA gets the bus | BREQ box '550 ns' | p94 |
| 🔹6 | ⬜ - | - | - | Two small marks just right of the BUSRQ label (one above, one below the line start) | stray marks | p94, 1200 dpi crop |

## Drawing (redrawn from the scan)

![Redrawn](./p94-fig-u2.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p94-fig-u2.wavedrom-main.json).

![Timing: main](./p94-fig-u2.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- WaveDrom columns are not to scale; the SVG keeps the scan's spacing.
- The stray marks of step 6 are not in the WaveDrom.

## Open and inferred points

- OPEN: two small marks right of the BUSRQ label (above and below the start of the line). They may be ink specks or a lost mark; drawn as grey dots in the SVG and not in the WaveDrom.
- INFERRED: the reason in step 3 comes from the p92 priority rules, not from the figure.

## Checked

- Checked against PDF page 94 (400 dpi page, 1200 dpi crops). Marks ticked: labels RFREQ, BREQ, BUSRQ; RFREQ open-left box then line; BREQ hatch + '550 ns'; BUSRQ open box '200-320 ns' starting with BREQ; stray marks at the BUSRQ label.
- Meaning of the signals and rules: chapter text p89-p92; figure pages [Fig. II.4.1](./p92-fig-II.4.1.md), [Fig. II.4.2](./p95-fig-II.4.2.md), [Fig. II.3.1](./p87-fig-II.3.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

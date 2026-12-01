# Bus arbiter Example 1: the CPU requests the bus first, after the previous allocation is released

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 93.  
Back to the manual: [page 93](../ND-06.016.01_NORD-100_Input_Output_System.md#page-93)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p93-fig-u2` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + WaveDrom + step table. ND printed signal timing (request lines, boxes, times), so a WaveDrom timing view is made from exactly what is printed. No PlantUML: there are no boxes or decisions, only request lines over time.

## The original

![Scan of the figure on p93](./p93-fig-u2.scan.png)

## Phases

ND gives no phase names in these examples. The step table uses the names of Fig. II.3.1 (p87): 🟪 ALLOCATION for a request that is up and waiting (the hatched part of a box), 🟦 TRANSFER for the part where the bus belongs to that requester (the open part of a box), 🟥 RELEASE where the box ends. ⬜ grey = no request, not an ND name. Boundaries chosen: the hatch edge and the box ends as printed. In the WaveDrom the PHASE row shows which requester holds the bus (TRANSFER, blue); the waits show as hatching in each signal row, as ND drew them.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟦 TRANSFER; 🟥 RELEASE; ⬜ no ND name. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟥 RELEASE | the only one | BCU | The previous allocation is released. Left of this point all three lines are drawn as dashed boxes: earlier state, not shown | arrow up under BUSRQ: 'previous allocation released'; dashed boxes at the left of RFREQ, BREQ, BUSRQ (RFREQ's has a solid line through it) | p93 |
| 🔹2 | 🟦 TRANSFER | the only one | CPU | CPU asks first and gets the bus at once (no hatching) | BUSRQ box '200 - 320ns' | p93; first come, first served p92 |
| 🔹3 | 🟪 ALLOCATION | the only one | DMA | DMA request comes up while the CPU has the bus and waits (long hatched part) | BREQ box, hatched part | p93 |
| 🔹4 | 🟪 ALLOCATION | the only one | refresh | Refresh request comes up later and also waits (short hatched part) | RFREQ box, hatched part | p93 |
| 🔹5 | 🟦 TRANSFER | the only one | refresh | CPU cycle ends; refresh gets the bus before the waiting DMA request (RFREQ has highest priority of the DMA requests) | RFREQ box '320 ns' | p93; rule p92 |
| 🔹6 | 🟦 TRANSFER | the only one | DMA | Refresh ends; DMA gets the bus | BREQ box '550 ns' | p93 |
| 🔹7 | 🟪 ALLOCATION | the only one | CPU | CPU asks again and waits (hatched). The time from the end of its first box to the end of this wait is marked | dimension between two dashed lines: 'depends on CPU activity' | p93 |
| 🔹8 | 🟦 TRANSFER | the only one | CPU | DMA ends; CPU gets the bus | BUSRQ box '200 -320 ns' | p93 |
| 🔹9 | ⬜ no request | the only one | refresh | Next refresh request comes about 15 us after the end of the last refresh box | dimension from the end of the 320 ns box to the next RFREQ box: '≈ 15 µs'; S break on the line | p93; 'every 15 µs' text p91 |
| 🔹10 | ⬜ no request | the only one | DMA | Next DMA request comes 6 us after the start of the last one, for a 10 MB disk | dimension from the start of the BREQ box to the next BREQ box: '* 6 µs (10mb disk)'; S break on the line | p93 |
| 🔹11 | ⬜ no request | the only one | all | Time is left out (S marks); RFREQ and BREQ start a new box at the right; BUSRQ just ends | S breaks; open boxes at the right of RFREQ and BREQ; BUSRQ ends in one S | p93 |

## Drawing (redrawn from the scan)

![Redrawn](./p93-fig-u2.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p93-fig-u2.wavedrom-main.json).

![Timing: main](./p93-fig-u2.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- WaveDrom columns are not to scale; the SVG keeps the scan's spacing.
- WaveDrom draws the waits as its own grey hatching and the S breaks as its gap mark.
- The dashed earlier-state boxes are WaveDrom boxes labelled 'earlier (dashed in ND)'.

## Open and inferred points

- OPEN: the '*' in front of '6 µs (10mb disk)' points to no footnote on p93 or p94.
- OPEN: whether the printed time (320 ns, 550 ns, 200 - 320 ns) is the whole box or only its open part is not said. It is printed inside the open part.
- OPEN: the RFREQ hatching ends a little before the first BUSRQ box ends on the scan (about 785 against 790 in the crop). The text rules say refresh waits for the CPU cycle to end; drawn as printed.
- The dashed box at the left of RFREQ has a solid line through it; those of BREQ and BUSRQ do not. Drawn as printed; meaning OPEN.
- INFERRED: the order refresh-before-DMA follows the p92 rule 'RFREQ is given highest priority'; the figure itself only shows the order.

## Checked

- Checked against PDF page 93 (400 dpi page, 1200 dpi crops). Marks ticked: labels RFREQ, BREQ, BUSRQ; three dashed boxes at the left, RFREQ's with a line through; RFREQ box: short hatch + '320 ns'; BREQ box: long hatch + '550 ns'; BUSRQ: open box '200 - 320ns', then hatched box '200 -320 ns'; S breaks on RFREQ and BREQ and the end S on BUSRQ; new open-ended boxes at the right of RFREQ and BREQ; dimensions '≈ 15 µs', '* 6 µs (10mb disk)', 'depends on CPU activity' with its two dashed lines; arrow + 'previous allocation released'.
- Meaning of the signals and rules: chapter text p89-p92; figure pages [Fig. II.4.1](./p92-fig-II.4.1.md), [Fig. II.4.2](./p95-fig-II.4.2.md), [Fig. II.3.1](./p87-fig-II.3.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

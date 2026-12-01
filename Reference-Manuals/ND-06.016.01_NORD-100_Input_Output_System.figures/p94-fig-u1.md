# Bus arbiter Example 2: all requests at the same time, the CPU had the previous cycle

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 94.  
Back to the manual: [page 94](../ND-06.016.01_NORD-100_Input_Output_System.md#page-94)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p94-fig-u1` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + WaveDrom + step table. ND printed signal timing (request lines, boxes, times), so a WaveDrom timing view is made from exactly what is printed. No PlantUML: there are no boxes or decisions, only request lines over time.

## The original

![Scan of the figure on p94](./p94-fig-u1.scan.png)

## Phases

ND gives no phase names in these examples. The step table uses the names of Fig. II.3.1 (p87): 🟪 ALLOCATION for a request that is up and waiting (the hatched part of a box), 🟦 TRANSFER for the part where the bus belongs to that requester (the open part of a box), 🟥 RELEASE where the box ends. ⬜ grey = no request, not an ND name. Boundaries chosen: the hatch edge and the box ends as printed. In the WaveDrom the PHASE row shows which requester holds the bus (TRANSFER, blue); the waits show as hatching in each signal row, as ND drew them.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟦 TRANSFER; 🟥 RELEASE; ⬜ no ND name. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟦 TRANSFER | the only one | CPU | CPU's previous cycle ends (box with no left edge at the far left of BUSRQ) | BUSRQ open-left box | p94 |
| 🔹2 | 🟪 ALLOCATION | the only one | all | RFREQ, BREQ and BUSRQ all go up at the same moment | three boxes start at the same x | p94; text 'All requests appear simultaneously' |
| 🔹3 | 🟦 TRANSFER | the only one | refresh | Refresh gets the bus at once (no hatching): the CPU had the last cycle, so a DMA-class request wins, and RFREQ is the highest of those | RFREQ box '320 ns' | p94; rules p92 |
| 🔹4 | 🟪 ALLOCATION | the only one | CPU, DMA | BUSRQ and BREQ wait (hatched) | hatched parts of the BUSRQ and BREQ boxes | p94 |
| 🔹5 | 🟦 TRANSFER | the only one | CPU | After refresh the CPU gets the bus (toggled priority: the previous cycle was DMA-class) | BUSRQ box '200-320ns.' (full stop printed) | p94; rule p92 |
| 🔹6 | 🟦 TRANSFER | the only one | DMA | After the CPU, DMA gets the bus | BREQ box '650 ns' | p94 |
| 🔹7 | ⬜ no request | the only one | DMA | Next DMA request 1.4 us after the start of this one, for a 37.5 - 288 MB disk | dimension from a dashed tick at the BREQ box start to the next BREQ box: '1.4 µs (37.5 - 288 mb disk)' | p94 |
| 🔹8 | ⬜ no request | the only one | all | Time left out; BREQ starts a new box at the right; RFREQ and BUSRQ just end | S break on BREQ, end S on RFREQ and BUSRQ, open-ended BREQ box at the right | p94 |

## Drawing (redrawn from the scan)

![Redrawn](./p94-fig-u1.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p94-fig-u1.wavedrom-main.json).

![Timing: main](./p94-fig-u1.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- WaveDrom columns are not to scale; the SVG keeps the scan's spacing.
- WaveDrom shows waits as its own grey hatching and breaks as its gap mark.

## Open and inferred points

- OPEN: on the scan the BREQ hatching ends a little before the BUSRQ box ends (about 1110 against 1135 in the crop). Drawn as printed.
- OPEN: whether a printed time is the whole box or only its open part is not said.
- INFERRED: the reasons in steps 3 and 5 come from the p92 priority rules, not from the figure.

## Checked

- Checked against PDF page 94 (400 dpi page, 1200 dpi crops). Marks ticked: labels RFREQ, BREQ, BUSRQ; RFREQ open box '320 ns', end S; BREQ long hatch + '650 ns', S break, new open-ended box; BUSRQ open-left box, then hatch + '200-320ns.', end S; dimension '1.4 µs (37.5 - 288 mb disk)' with dashed left tick and solid right tick; a stray dot above the right tick (ignored, ink).
- Meaning of the signals and rules: chapter text p89-p92; figure pages [Fig. II.4.1](./p92-fig-II.4.1.md), [Fig. II.4.2](./p95-fig-II.4.2.md), [Fig. II.3.1](./p87-fig-II.3.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

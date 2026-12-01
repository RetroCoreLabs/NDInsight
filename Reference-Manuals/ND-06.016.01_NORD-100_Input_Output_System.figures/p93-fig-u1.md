# Bus arbiter example: how one CPU bus request is drawn

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 93.  
Back to the manual: [page 93](../ND-06.016.01_NORD-100_Input_Output_System.md#page-93)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p93-fig-u1` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + WaveDrom + step table. ND printed signal timing (request lines, boxes, times), so a WaveDrom timing view is made from exactly what is printed. No PlantUML: there are no boxes or decisions, only request lines over time.

## The original

![Scan of the figure on p93](./p93-fig-u1.scan.png)

## Phases

ND gives no phase names in these examples. The step table uses the names of Fig. II.3.1 (p87): 🟪 ALLOCATION for a request that is up and waiting (the hatched part of a box), 🟦 TRANSFER for the part where the bus belongs to that requester (the open part of a box), 🟥 RELEASE where the box ends. ⬜ grey = no request, not an ND name. Boundaries chosen: the hatch edge and the box ends as printed. In the WaveDrom the PHASE row shows which requester holds the bus (TRANSFER, blue); the waits show as hatching in each signal row, as ND drew them.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟦 TRANSFER; 🟥 RELEASE; ⬜ no ND name. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | ⬜ no request | the only one | CPU | BUSRQ is a plain line: no request | BUSRQ (line), marker 1: '1 CPU does not try to allocate the NORD-100 bus' | p93 |
| 🔹2 | 🟪 ALLOCATION | the only one | CPU, BCU | Request goes up and must wait for another bus activity: hatched part of the box | marker 2: '2 CPU tries to allocate the bus but has to wait for another bus activity' | p93 |
| 🔹3 | 🟦 TRANSFER | the only one | CPU | Open part of the box: the bus belongs to the CPU | marker 3: '3 The bus is allocated to the CPU' | p93 |
| 🔹4 | 🟥 RELEASE | the only one | CPU | Box ends, plain line again: cycle done, bus released | marker 4: '4 CPU has finished its bus cycle and releases the bus.' | p93 |

## Drawing (redrawn from the scan)

![Redrawn](./p93-fig-u1.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p93-fig-u1.wavedrom-main.json).

![Timing: main](./p93-fig-u1.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- WaveDrom draws the waiting part as its grey 'unknown' hatching; ND's hatching is vertical strokes. The meaning (waiting) is in the foot.

## Open and inferred points

- The box has no time printed; the lengths are not to scale.

## Checked

- Checked against PDF page 93 (400 dpi page, 1200 dpi crops). Marks ticked: label BUSRQ; line, box with vertical hatching on its left part and an open right part, line; circled markers 1, 2, 3, 4 under the line; the four numbered lines of text under it (real text, kept in the manual).
- Meaning of the signals and rules: chapter text p89-p92; figure pages [Fig. II.4.1](./p92-fig-II.4.1.md), [Fig. II.4.2](./p95-fig-II.4.2.md), [Fig. II.3.1](./p87-fig-II.3.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

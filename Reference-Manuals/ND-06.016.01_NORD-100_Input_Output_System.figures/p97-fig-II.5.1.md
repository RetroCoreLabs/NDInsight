# Figure II.5.1 - NORD-100 Bus Cycle Illustration

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 97.
Back to the manual: [page 97](../ND-06.016.01_NORD-100_Input_Output_System.md#page-97)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG + WaveDrom + step table. A timing strip with one path: PlantUML does not fit.

## The original

![Scan of Fig. II.5.1](./p97-fig-II.5.1.scan.png)

## Phases

Phases: ALLOCATION / ADDRESS CYCLE / DATA CYCLE / RELEASE. ND marks 'address cycle' from the allocation arrow to the dot on the bus line, and 'data cycle' from that dot to the release arrow. The 'address' box starts a little after allocation and the dot sits in the gap between 'address' and 'data': we keep both gaps as drawn.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE; 🟥 RELEASE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟪 ALLOCATION | the only one | BCU | Bus allocated to the bus user | allocation (thin vertical line with an up arrowhead at the bus line; looks dotted on the scan - OPEN) | Fig. II.5.1 p97 |
| 🔹2 | 🟨 ADDRESS CYCLE | the only one | bus user | Address on the bus lines BD0-23 (strobed by BAPR~, text p98) | address (box with pointed ends on the NORD-100 BUS line) | p97; p98 |
| 🔹3 | 🟨 ADDRESS CYCLE | the only one | - | End of the address cycle = start of the data cycle | junction dot on the bus line with a short vertical line down; arrowheads of 'address cycle' and 'data cycle' meet there | p97 |
| 🔹4 | 🟩 DATA CYCLE | the only one | bus user + device | Data on the same lines, moved by a handshake: 'start of data cycle' from the user, 'transfer completed' (BDRY~) from the device | data (box with pointed ends) | p97; p98 |
| 🔹5 | 🟥 RELEASE | the only one | device | Bus released | release (solid vertical line with an up arrowhead at the bus line) | p97 |
| 🔹6 | - | the only one | - | Dimension arrows | address cycle; data cycle; one bus cycle (arrows with heads at both ends) | p97 |

## Drawing (redrawn from the scan)

![Fig. II.5.1 redrawn](./p97-fig-II.5.1.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p97-fig-II.5.1.wavedrom-main.json).

![Timing: main](./p97-fig-II.5.1.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- The allocation line looks dotted on the scan (OPEN): drawn dotted. ND's lower-case labels are kept lower-case.

## Checked

- Checked against PDF page 97 (rendered at 400 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

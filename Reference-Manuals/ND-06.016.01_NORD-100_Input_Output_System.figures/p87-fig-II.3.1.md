# Figure II.3.1 - A NORD-100 Bus Cycle

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 87.
Back to the manual: [page 87](../ND-06.016.01_NORD-100_Input_Output_System.md#page-87)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG + WaveDrom + step table. A time line with three events and one path: PlantUML does not fit (no boxes, no decisions).

## The original

![Scan of Fig. II.3.1](./p87-fig-II.3.1.scan.png)

## Phases

Phases: ALLOCATION / TRANSFER / RELEASE. ND names the three events in the drawing (ALLOCATION, TRANSFER, RELEASE). ALLOCATION and RELEASE are instants (up arrows); we colour a short span at each one so it shows in the bars.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟦 TRANSFER; 🟥 RELEASE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟪 ALLOCATION | the only one | BCU | The bus is allocated to one requesting user (CPU, DMA or refresh) | ALLOCATION (up arrow onto the TIME line) | Fig. II.3.1 p87; text p87 |
| 🔹2 | 🟦 TRANSFER | the only one | bus user + device | One word is moved (or one refresh done), as a handshake | TRANSFER (arrow with heads at both ends, from ALLOCATION to RELEASE) | p87; text p87 |
| 🔹3 | 🟥 RELEASE | the only one | device / bus user | The bus is released | RELEASE (up arrow onto the TIME line) | p87 |
| 🔹4 | - | the only one | - | The span ALLOCATION..RELEASE is one bus cycle | ONE BUS CYCLE (brace under both) | p87 |
| 🔹5 | - | the only one | - | Time runs to the right | TIME (arrowhead at the right end of the line) | p87 |

## Drawing (redrawn from the scan)

![Fig. II.3.1 redrawn](./p87-fig-II.3.1.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p87-fig-II.3.1.wavedrom-main.json).

![Timing: main](./p87-fig-II.3.1.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- Nothing left out.

## Checked

- Checked against PDF page 87 (rendered at 400 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

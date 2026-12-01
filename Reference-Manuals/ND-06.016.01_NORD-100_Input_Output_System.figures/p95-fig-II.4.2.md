# Figure II.4.2 - NORD-100 Bus Termination Circuitry

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 95.
Back to the manual: [page 95](../ND-06.016.01_NORD-100_Input_Output_System.md#page-95)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG + PlantUML (one per path) + step table. A flowchart with two decisions; NO WaveDrom: ND gives no signal timing for it (see below). Five paths: cycle ends with BDRY, cycle ends with RESET TIMER* (cache/shadow), timeout on memory, timeout on I/O, timeout on neither.

## The original

![Scan of Fig. II.4.2](./p95-fig-II.4.2.scan.png)

## Phases

Phases: ALLOCATION / TRANSFER / HARDWARE DECODED. ND names only HARDWARE DECODED (the brace over ABORT CYCLE and both decisions). ALLOCATION and TRANSFER are the names from Fig. II.3.1; we put the boundary at 'NORD-100 bus allocated START TIMER' (step 4 = last allocation step) and at TIMEOUT (step 7 starts HARDWARE DECODED). That split is ours.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION; 🟦 TRANSFER; ⬛ HARDWARE DECODED. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟪 ALLOCATION | all | CPU (BCU) | Refresh oscillator asks for the bus | REFRESH OSCILLATOR; RFREQ (arrow down into the arbiter) | Fig. II.4.2 p95 |
| 🔹2 | 🟪 ALLOCATION | all | CPU | CPU asks for the bus | CPU BUSRQ (arrow from the left) | p95 |
| 🔹3 | 🟪 ALLOCATION | all | DMA controller (bus) | A DMA controller asks for the bus over the bus line | BREQ - DMA REQUEST (from the SIGNAL IN NORD-100 BUS strip, arrow from the right) | p95 |
| 🔹4 | 🟪 ALLOCATION | all | CPU (BCU) | Arbiter gives the bus to one user and starts the timer | NORD-100 Bus Priority Arbiter; NORD-100 bus allocated START TIMER (arrow down) | p95; p94 |
| 🔹5 | 🟦 TRANSFER | bdry | device (bus) | Device ends the cycle with BDRY: timer reset, no fault | RESET TIMER: BDRY - bus cycle completed from memory or I/O system (arrow from the right) | p95; p94 |
| 🔹6 | 🟦 TRANSFER | reset | CPU | Cycle answered by cache or shadow memory: timer reset. INFERRED meaning (only the footnote is given) | RESET TIMER* ; * Reference to cache or shadow memory (arrow from the left) | p95 |
| 🔹7 | 🟦 TRANSFER | mor/iox/noise | CPU (BCU) | No reset within 8 us: timeout | BUS CYCLE TIMER 8 us; TIMEOUT (arrow down) | p95; p94 |
| 🔹8 | ⬛ HARDWARE DECODED | mor/iox/noise | CPU (BCU) | The cycle is aborted and the bus released | ABORT CYCLE RELEASE BUS | p95 |
| 🔹9 | ⬛ HARDWARE DECODED | mor/iox/noise | CPU | Was it a memory access? | MEMORY ACCESS? (diamond) | p95 |
| 🔹10 | ⬛ HARDWARE DECODED | mor | CPU | YES: set MOR in the level-14 register | YES -> MOR; note 1) MOR - Memory out of range | p95 |
| 🔹11 | ⬛ HARDWARE DECODED | iox/noise | CPU | NO: was it a programmed I/O access? | NO -> PROGR. I/O ACCESS ? (diamond) | p95 |
| 🔹12 | ⬛ HARDWARE DECODED | iox | CPU | YES: set IOX in the level-14 register | YES -> IOX; note 2) IOX - I/O execute error. No response from accessed I/O device controller. | p95 |
| 🔹13 | ⬛ HARDWARE DECODED | noise | CPU | NO: neither memory nor I/O - ND writes only a question; no register bit is drawn | NO -> UNPREDICTABLE NOISE? (box, no exit) | p95 |
| 🔹14 | ⬛ HARDWARE DECODED | mor/iox | CPU | The fault reaches the CPU as an internal interrupt on level 14. Other fields drawn: POW, PTY, an empty field, a break, N/A | INTERNAL INTERRUPT DETECT REGISTER (LEVEL 14): POW MOR PTY IOX [ ] ... N/A | p95; p94 text |

## Drawing (redrawn from the scan)

![Fig. II.4.2 redrawn](./p95-fig-II.4.2.flow.svg)

## Activity diagrams

Source (PlantUML): [bdry](./p95-fig-II.4.2.plantuml-bdry.puml), [iox](./p95-fig-II.4.2.plantuml-iox.puml), [mor](./p95-fig-II.4.2.plantuml-mor.puml), [noise](./p95-fig-II.4.2.plantuml-noise.puml), [reset](./p95-fig-II.4.2.plantuml-reset.puml).

![Activity diagram: bdry](./p95-fig-II.4.2.plantuml-bdry.svg)

![Activity diagram: iox](./p95-fig-II.4.2.plantuml-iox.svg)

![Activity diagram: mor](./p95-fig-II.4.2.plantuml-mor.svg)

![Activity diagram: noise](./p95-fig-II.4.2.plantuml-noise.svg)

![Activity diagram: reset](./p95-fig-II.4.2.plantuml-reset.svg)

## What the drawings cannot show exactly like ND

- No timing view is given: Fig. II.4.2 and its text (p94) name signals (RFREQ, BUSRQ, BREQ, BDRY, TIMEOUT) but draw no waveforms or edge order, so any timing rows would be invented. PlantUML: the HARDWARE DECODED brace is a coloured banner; the register is one box listing its fields. SVG: the two bus-side labels are kept wholly inside the SIGNAL IN NORD-100 BUS strip (on the scan they run across the dashed line).

## Checked

- Checked against PDF page 95 (rendered at 400 dpi).
- Figure pages named on this page: [Fig. II.3.1](./p87-fig-II.3.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

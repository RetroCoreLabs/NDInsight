# Figure V.4.1 - DMA Output (Memory Read) Transfer via the NORD-100 Bus

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 140.
Back to the manual: [page 140](../ND-06.016.01_NORD-100_Input_Output_System.md#page-140)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A timing diagram: SVG + WaveDrom + table. No PlantUML (not a flowchart; the flow is Fig. V.5.1). One waveform: the figure has one path.

## The original

![Scan of Fig. V.4.1](./p140-fig-V.4.1.scan.png)

## Phases

- **ALLOCATION PROCEDURE**: BREQ, BMEM, INGRANT, OUTGRANT (ND bracket on rows BREQ0..OUTGRANT0)
- **ADDRESS CYCLE**: MEM. ADDRESS on BD with BAPR (ND text p141: 'the address cycle')
- **DATA CYCLE**: BDAP, data from memory, BDRY (ND text p141: 'the data cycle in the memory reference')

ND draws two brackets on the right: ALLOCATION PROCEDURE over rows BREQ0..OUTGRANT0 and MEMORY REFERENCE over rows BD 0-23..BDRY0. Those group SIGNALS, not times. For the time phases we use ND's words from the text (p139, p141): allocation, then the memory reference = address cycle + data cycle. Our boundaries: allocation ends at the INGRANT fall ('DMA TRANSFER MAY START'); the address cycle ends where BD is free (BDAP fall); the end of the grant (step 10) happens in time inside the data cycle.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION PROCEDURE; 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟪 ALLOCATION PROCEDURE | read | DMA controller(s) | BREQ0 low: DMA request on the wired-OR line (resistor and arrow out to the left = to the BCU) | BREQ0; WIRED OR | Fig. V.4.1 p140; p140 |
| 🔹2 | 🟪 ALLOCATION PROCEDURE | read | BCU | BMEM0 low (arrowhead at the start = driven from the BCU): enables memory and freezes the DMA request status | BMEM0; DMA REQ. STATUS IS FROZEN | Fig. V.4.1 p140; p140 |
| 🔹3 | 🟪 ALLOCATION PROCEDURE | read | BCU, chain | INGRANT0 low at the granted controller; at the same time BREQ0 rises, and a dashed line stays low (other requests, INFERRED) | INGRANT0; DMA TRANSFER MAY START ON GRANTED CONTROLLER | Fig. V.4.1 p140; ND-100-BUS-CYCLES.md open item 10 |
| 🔹4 | 🟪 ALLOCATION PROCEDURE | read | controller | OUTGRANT0 stays high: the chain stops here | OUTGRANT0 | Fig. V.4.1 p140 |
| 🔹5 | 🟨 ADDRESS CYCLE | read | controller | Memory address onto BD 0-23 | MEM. ADDRESS | Fig. V.4.1 p140; p140 |
| 🔹6 | 🟨 ADDRESS CYCLE | read | controller | BAPR0 low pulse inside the address | BAPR0 | Fig. V.4.1 p140 |
| 🔹7 | 🟨 ADDRESS CYCLE | read | controller | BINPUT0 stays high = read | BINPUT0 | p140 text |
| 🔹8 | 🟩 DATA CYCLE | read | controller | Address removed; BDAP0 low = BD lines free for data from memory | BDAP0; BD-LINES ARE FREE FOR DATA FROM MEMORY | Fig. V.4.1 p140; p140 |
| 🔹9 | 🟩 DATA CYCLE | read | memory | Memory drives DATA FROM MEM. (first part hatched = not yet valid), then BDRY0 low; the controller strobes BD on this edge | DATA FROM MEM.; BDRY0; DATA FROM MEMORY IS VALID ON BD | Fig. V.4.1 p140; p140 |
| 🔹10 | 🟩 DATA CYCLE | read | BCU | Curved arrows from the BDRY0 fall: BMEM0 and INGRANT0 go high (grant ended) | - | Fig. V.4.1 p140; p141 text |
| 🔹11 | 🟩 DATA CYCLE | read | controller | Curved arrow from the BDRY0 fall: BDAP0 goes high | DATA FROM MEMORY IS ACCEPTED | Fig. V.4.1 p140 |
| 🔹12 | 🟩 DATA CYCLE | read | memory | Curved arrow from the BDAP0 rise: BDRY0 high, data off BD; next cycle may start (BDRY trailing edge) | - | Fig. V.4.1 p140; p140 text |

## Drawing (redrawn from the scan)

![Fig. V.4.1 redrawn](./p140-fig-V.4.1.flow.svg)

## Timing

Source (WaveDrom JSON): [read](./p140-fig-V.4.1.wavedrom-read.json).

![Timing: read](./p140-fig-V.4.1.wavedrom-read.svg)

## What the drawings cannot show exactly like ND

- No PlantUML (not a flowchart; the flow is Fig. V.5.1). One waveform: the figure has one path.

## Open and inferred points

- When the granted controller lets go of BREQ is drawn at the INGRANT fall; the text does not say (ND-100-BUS-CYCLES.md open item 10).
- The dashed low BREQ line after the rise: INFERRED other controllers still asking.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| signal names with subscript 0: BREQ, BMEM, INGRANT, OUTGRANT, BD 0-23, BAPR, BINPUT, BDAP, BDRY | yes | n/a | yes |
| BREQ: arrow out to the left, resistor + junction dot, WIRED OR, fall, break, low, rise + dashed low line, two break marks at the right | yes | n/a | yes; dashed part as note |
| BMEM and INGRANT: arrowheads at the start (driven in), fall, rise | yes | n/a | yes |
| OUTGRANT and BINPUT flat; BAPR pulse | yes | n/a | yes |
| BD: MEM. ADDRESS box, DATA FROM MEM. box with hatched start | yes | n/a | yes (hatch as 'x' + label) |
| BDAP fall/rise, BDRY fall/rise | yes | n/a | yes |
| curved arrows: BDRY fall -> BMEM rise, -> INGRANT rise, -> BDAP rise; BDAP rise -> BDRY rise | yes | n/a | yes (edges) |
| dashed marker lines with labels: DMA REQ. STATUS IS FROZEN, DMA TRANSFER MAY START ON GRANTED CONTROLLER, BD-LINES ARE FREE FOR DATA FROM MEMORY, DATA FROM MEMORY IS VALID ON BD, DATA FROM MEMORY IS ACCEPTED | yes | n/a | edge labels |
| break marks at the right end of every line | yes | n/a | n/a |
| brackets ALLOCATION PROCEDURE and MEMORY REFERENCE | yes | n/a | groups + PHASE row |

## Checked

- Checked against PDF page 140 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. V.5.1](./p144-fig-V.5.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

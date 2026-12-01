# Figure V.4.2 - DMA Input (Memory Write) Transfer via the NORD-100 Bus

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 141.
Back to the manual: [page 141](../ND-06.016.01_NORD-100_Input_Output_System.md#page-141)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A timing diagram: SVG + WaveDrom + table. No PlantUML (not a flowchart; the flow is Fig. V.5.1). One waveform: one path.

## The original

![Scan of Fig. V.4.2](./p141-fig-V.4.2.scan.png)

## Phases

- **ALLOCATION PROCEDURE**: BREQ, BMEM, INGRANT, OUTGRANT (not bracketed in this figure)
- **ADDRESS CYCLE**: MEM.ADDRESS on BD with BAPR (text p141)
- **DATA CYCLE**: DATA TO MEMORY, BDAP, BDRY (text p141)

Fig. V.4.2 has no brackets; the phase names are ND's words from the text (p139, p141). Boundaries as in Fig. V.4.1: allocation ends at the INGRANT fall, the data cycle starts when DATA TO MEMORY starts on BD.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟪 ALLOCATION PROCEDURE; 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟪 ALLOCATION PROCEDURE | write | DMA controller(s) | BREQ0 low (no WIRED OR mark in this figure) | BREQ0 | Fig. V.4.2 p141 |
| 🔹2 | 🟪 ALLOCATION PROCEDURE | write | BCU | BMEM0 low | BMEM0 | Fig. V.4.2 p141 |
| 🔹3 | 🟪 ALLOCATION PROCEDURE | write | BCU, chain | INGRANT0 low; BREQ0 rises at the same time with a dashed low line after it | INGRANT0 | Fig. V.4.2 p141 |
| 🔹4 | 🟪 ALLOCATION PROCEDURE | write | controller | OUTGRANT0 stays high | OUTGRANT0 | Fig. V.4.2 p141 |
| 🔹5 | 🟨 ADDRESS CYCLE | write | controller | Memory address onto BD 0-23 | MEM.ADDRESS | Fig. V.4.2 p141 |
| 🔹6 | 🟨 ADDRESS CYCLE | write | controller | BINPUT0 low (just after the address starts) = write | BINPUT0 | Fig. V.4.2 p141; p141 text |
| 🔹7 | 🟨 ADDRESS CYCLE | write | controller | BAPR0 low pulse | BAPR0 | Fig. V.4.2 p141 |
| 🔹8 | 🟩 DATA CYCLE | write | controller | Data to memory onto BD right after the address | DATA TO MEMORY | Fig. V.4.2 p141; p141 |
| 🔹9 | 🟩 DATA CYCLE | write | controller | BDAP0 low = data valid (dashed marker from BD) | BDAP0; BD LINES' CONTAINS VALID DATA TO MEMORY (sic) | Fig. V.4.2 p141; p141 |
| 🔹10 | 🟩 DATA CYCLE | write | memory | Memory strobes the data with BDAP0, then BDRY0 low; dashed arrow from the BDRY fall up into DATA TO MEMORY | BDRY0; DATA ACCEPTED | Fig. V.4.2 p141; p141 |
| 🔹11 | 🟩 DATA CYCLE | write | BCU | Curved arrow from the BDRY0 fall: BMEM0 and INGRANT0 high (leading edge of BDRY ends the grant) | - | Fig. V.4.2 p141; p141 text |
| 🔹12 | 🟩 DATA CYCLE | write | controller | Curved arrow from the BDRY0 fall: BDAP0 high; data leaves BD about then | - | Fig. V.4.2 p141 |
| 🔹13 | 🟩 DATA CYCLE | write | controller | BINPUT0 back high somewhere inside the hatched window (hatching above the low line, ends just after the BDRY fall). INFERRED | - | Fig. V.4.2 p141; ND-100-BUS-CYCLES.md open item 2 |
| 🔹14 | 🟩 DATA CYCLE | write | memory | Curved arrow from the BDAP0 rise: BDRY0 high; the trailing edge ends the bus cycle | - | Fig. V.4.2 p141; p141 text |

## Drawing (redrawn from the scan)

![Fig. V.4.2 redrawn](./p141-fig-V.4.2.flow.svg)

## Timing

Source (WaveDrom JSON): [write](./p141-fig-V.4.2.wavedrom-write.json).

![Timing: write](./p141-fig-V.4.2.wavedrom-write.svg)

## What the drawings cannot show exactly like ND

- No PlantUML (not a flowchart; the flow is Fig. V.5.1). One waveform: one path.

## Open and inferred points

- Hatched BINPUT window: meaning not stated (ND-100-BUS-CYCLES.md open item 2).
- When BREQ is released: drawn at the INGRANT fall; not in the text (ND-100-BUS-CYCLES.md open item 10).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| signal names BREQ0 .. BDRY0 | yes | n/a | yes |
| BREQ fall, break mark, rise + dashed low line, break marks | yes | n/a | yes |
| BMEM, INGRANT fall and rise; OUTGRANT flat (no start arrowheads in this figure) | yes | n/a | yes |
| BD: MEM.ADDRESS, DATA TO MEMORY | yes | n/a | yes |
| BAPR pulse; BINPUT low with hatched window, rise | yes | n/a | yes (hatch as 'x' part) |
| BDAP fall/rise, BDRY fall/rise | yes | n/a | yes |
| dashed marker BD LINES' CONTAINS VALID DATA TO MEMORY (from the BDAP fall); dashed marker with arrowhead up DATA ACCEPTED (from the BDRY fall) | yes | n/a | edge labels |
| curved arrows: BDRY fall -> BMEM rise, INGRANT rise, BDAP rise; BDAP rise -> BDRY rise | yes | n/a | edges |
| break marks at the right | yes | n/a | n/a |

## Checked

- Checked against PDF page 141 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. V.5.1](./p144-fig-V.5.1.md), [Fig. V.4.1](./p140-fig-V.4.1.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

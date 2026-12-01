# Figure III.2.5 - IOX/IOXT Input Operation via the NORD-100 Bus (printed sideways)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 110.
Back to the manual: [page 110](../ND-06.016.01_NORD-100_Input_Output_System.md#page-110)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG (timing + CPU register drawing), WaveDrom (input path), step table. Timing diagram: no PlantUML. Step numbers are the Fig. III.2.7 numbers.

## The original

![Scan of Fig. III.2.5](./p110-fig-III.2.5.scan.png)

## Phases

Phase boundaries as in III.2.4: DATA CYCLE COMPLETED from the BDRY0 fall (our reading).

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE; 🟧 DATA CYCLE COMPLETED. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟨 ADDRESS CYCLE | input | CPU | Device register address on BD 0-23 (arrows on the box point right) | BD 0-23; DEV. REG. ADDR.; DEV. ADDR. -> IDB -> WDA -> BD | Fig. III.2.5 p110 |
| 🔹2 | 🟨 ADDRESS CYCLE | input | CPU | BAPR0 falls; dashed arrow up to the address box | BAPR0; ADDRESS VALID | Fig. III.2.5 p110 |
| 🔹3 | 🟨 ADDRESS CYCLE | input | CPU | BAPR0 rises (address held about 50 ns, as for output) | - | Fig. III.2.5 p110; text p108 |
| 🔹5 | 🟩 DATA CYCLE | input | CPU | A register on BD (arrows point right) | A-reg.; A -> IDB -> WDA -> BD | Fig. III.2.5 p110 |
| 🔹6 | 🟩 DATA CYCLE | input | CPU | IOXE0 falls (the figure names BIOXE0 "IOXE0") | IOXE0 | Fig. III.2.5 p110 |
| 🔹15 | 🟩 DATA CYCLE | input | interface | BINPUT0 falls: accessed register is input | BINPUT0; ACCESSED REGISTER IS INPUT | Fig. III.2.5 p110; text p109 |
| 🔹16 | 🟩 DATA CYCLE | input | CPU | BINACK0 falls: curved arrow from the BINPUT0 fall. A register ends on BD here; dashed arrow up to the end of A-reg. | BINACK0; INPUT DATA MAY BE ACCEPTED; BO-LINES (sic) ARE FREE FOR DATA | Fig. III.2.5 p110; text p109 |
| 🔹17 | 🟩 DATA CYCLE | input | interface | Input data on BD (arrow on the box points LEFT: interface drives) | INPUT DATA | Fig. III.2.5 p110 |
| 🔹18 | 🟩 DATA CYCLE | input | interface | BDRY0 falls; dashed arrow up into the INPUT DATA box | BDRY0; INPUT DATA VALID | Fig. III.2.5 p110 |
| 🔹19 | 🟧 DATA CYCLE COMPLETED | input | CPU | Leading edge of BDRY0 strobes BD into DBR | INPUT DATA -> DBR -> A (caption) | text p110; Fig. III.2.5 p110 |
| 🔹20 | 🟧 DATA CYCLE COMPLETED | input | CPU | IOXE0 rises and BINACK0 rises: two curved arrows from the BDRY0 fall | (curved arrows) | Fig. III.2.5 p110 |
| 🔹21 | 🟧 DATA CYCLE COMPLETED | input | interface | BINPUT0 rises: curved arrow from the IOXE0 rise. Input data off BD | (curved arrow) | Fig. III.2.5 p110 |
| 🔹22 | 🟧 DATA CYCLE COMPLETED | input | interface | BDRY0 rises: curve ends with an arrowhead at the BDRY0 rise, leaving from the BINACK0 rise corner (INFERRED best reading, see bus-cycles doc section 5) | (curved arrow) | Fig. III.2.5 p110 (INFERRED) |
| 🔹23 | 🟧 DATA CYCLE COMPLETED | input | CPU | Microprogram DBR -> A | INPUT DATA -> DBR -> A | Fig. III.2.5 p110 |

- Signal-name arrows: BAPR0, IOXE0 and BINACK0 point into the bus (CPU drives); BINPUT0 and BDRY0 point to the CPU. Right ends carry ND break marks.
- Left half: the same DBR/WDA/IDB drawing as Fig. III.2.4. Dashed frame with underlined headings: ADDRESS CYCLE / DEV. ADDR. -> IDB -> WDA -> BD; DATA CYCLE / A -> IDB -> WDA -> BD / ACCESSED REGISTER IS INPUT / BO-LINES ARE FREE FOR DATA (sic, BD); DATA CYCLE COMPLETED / INPUT DATA -> DBR -> A.
- A dashed vertical line with no label and no arrowhead runs down from the right end of the INPUT DATA box to about the IOXE0 rise.
- The caption is printed "Figure II.2.5" in the scan (misprint for III.2.5). The text calls the line BIOXE; the figure prints IOXE0.

## Drawing (redrawn from the scan)

![Fig. III.2.5 redrawn](./p110-fig-III.2.5.flow.svg)

## Timing

Source (WaveDrom JSON): [input](./p110-fig-III.2.5.wavedrom-input.json).

![Timing: input](./p110-fig-III.2.5.wavedrom-input.svg)

## What the drawings cannot show exactly like ND



## Open and inferred points

- OPEN: the unlabelled dashed line from the end of INPUT DATA (no arrowhead). Best reading: input data leaves BD when IOXE0 rises (with BINPUT0, step 21). Not stated in the text.
- INFERRED (step 22): what ends BDRY0 - see ND-100-BUS-CYCLES.md section 5 (3207 card: either edge; in practice BIOXE high).

## Checked

- Checked against PDF page 110.
- Figure pages named on this page: [Fig. III.2.7](./p113-fig-III.2.7.md), [Fig. III.2.4](./p108-fig-III.2.4.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

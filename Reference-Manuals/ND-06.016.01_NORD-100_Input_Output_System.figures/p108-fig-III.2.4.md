# Figure III.2.4 - IOX/IOXT Output Operation via the NORD-100 Bus

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 108.
Back to the manual: [page 108](../ND-06.016.01_NORD-100_Input_Output_System.md#page-108)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG (timing + CPU register drawing), WaveDrom (output path), step table. Timing diagram: no PlantUML. Step numbers are the Fig. III.2.7 numbers.

## The original

![Scan of Fig. III.2.4](./p108-fig-III.2.4.scan.png)

## Phases

Phase boundaries: ADDRESS CYCLE ends at the BAPR0 rise (text p108). DATA CYCLE COMPLETED starts at the BDRY0 fall (DBR strobe, step 11) - our reading; the figure gives only the path.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟨 ADDRESS CYCLE; 🟩 DATA CYCLE; 🟧 DATA CYCLE COMPLETED. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟨 ADDRESS CYCLE | output | CPU | Device register address on BD 0-23. Two small arrows on the data box point right (CPU drives) | BD 0-23; DEV. REG. ADDR.; DEV. ADDR. -> IDB -> WDA -> BD | Fig. III.2.4 p108 |
| 🔹2 | 🟨 ADDRESS CYCLE | output | CPU | BAPR0 falls; dashed arrow from the fall up to the address box | BAPR0; ADDRESS VALID | Fig. III.2.4 p108; text p108, p114 |
| 🔹3 | 🟨 ADDRESS CYCLE | output | CPU | Address held about 50 ns after the BAPR0 fall, then BAPR0 rises | - (text only: "about 50 ns") | text p108 |
| 🔹5 | 🟩 DATA CYCLE | output | CPU | A register on BD 0-23 (two arrows pointing right) | A- register; A -> IDB -> WDA -> BD | Fig. III.2.4 p108 |
| 🔹6 | 🟩 DATA CYCLE | output | CPU | BIOXE0 falls; dashed arrow up to the A-register box | BIOXE0; OUTPUT DATA VALID | Fig. III.2.4 p108; text p108 |
| 🔹9 | 🟩 DATA CYCLE | output | interface | Addressed interface strobes BD into the output register | - (text only) | text p108 |
| 🔹10 | 🟩 DATA CYCLE | output | interface | BDRY0 falls; dashed arrow up to the A-register box | BDRY0; OUTPUT DATA IS ACCEPTED BY ACCESSED I/O INTERFACE | Fig. III.2.4 p108; text p108 |
| 🔹11 | 🟧 DATA CYCLE COMPLETED | output | CPU | Leading edge of BDRY0 strobes BD (still A) into DBR | WDA -> DBR -> A (caption) | text p109; Fig. III.2.4 p108 |
| 🔹12 | 🟧 DATA CYCLE COMPLETED | output | CPU | BIOXE0 rises: curved arrow from the BDRY0 fall to the BIOXE0 rise. A comes off BD | (curved arrow) | Fig. III.2.4 p108; text p109 |
| 🔹13 | 🟧 DATA CYCLE COMPLETED | output | interface | BDRY0 rises: curved arrow from the BIOXE0 rise to the BDRY0 rise. Bus released | (curved arrow) | Fig. III.2.4 p108; text p109 |
| 🔹14 | 🟧 DATA CYCLE COMPLETED | output | CPU | Microprogram DBR -> A, A unchanged | WDA -> DBR -> A | Fig. III.2.4 p108; text p109 |

- Signal-name arrows: BAPR0 and BIOXE0 have an arrow pointing right (into the bus, CPU drives); BDRY0 has an arrow pointing left (from the bus to the CPU). All right ends carry an ND break mark (two short slanted strokes).
- Left half: DBR above WDA (3-D boxes). IDB is a line with an arrowhead at its left end; IDB goes into WDA (arrow); DBR goes down into IDB (arrow); WDA's output runs right to BD 0-23 with a junction dot, from which a line goes up and back into DBR (arrow).
- Under the register drawing, inside a dashed frame (dashed top and right side), underlined headings: ADDRESS CYCLE / DEV. ADDR. -> IDB -> WDA -> BD; DATA CYCLE / A -> IDB -> WDA -> BD; DATA CYCLE COMPLETED / WDA -> DBR -> A.
- Step 9 (interface strobe) is not drawn in Fig. III.2.4; the text says the interface strobes BD after it finds equal address.
- Steps 4, 7, 8 of Fig. III.2.7 (wait, compare, decode) happen inside the interface and are not drawn here.

## Drawing (redrawn from the scan)

![Fig. III.2.4 redrawn](./p108-fig-III.2.4.flow.svg)

## Timing

Source (WaveDrom JSON): [output](./p108-fig-III.2.4.wavedrom-output.json).

![Timing: output](./p108-fig-III.2.4.wavedrom-output.svg)

## What the drawings cannot show exactly like ND



## Checked

- Checked against PDF page 108.
- Figure pages named on this page: [Fig. III.2.7](./p113-fig-III.2.7.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

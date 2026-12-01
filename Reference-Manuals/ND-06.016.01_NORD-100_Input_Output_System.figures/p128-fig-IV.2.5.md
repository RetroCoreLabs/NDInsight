# Figure IV.2.5 - CPU - Bus Handshake Logic and I/O Interfaces Bus Control Logic

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 128.
Back to the manual: [page 128](../ND-06.016.01_NORD-100_Input_Output_System.md#page-128)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A flowchart with a CPU-interface handshake: SVG, table, PlantUML and WaveDrom. Two paths after the decisions: this interface has the flag (stop search, return ident code) and it has not (connect BINIDENT to BOUTIDENT). One PlantUML diagram and one waveform per path.

## The original

![Scan of Fig. IV.2.5](./p128-fig-IV.2.5.scan.png)

## Phases

- **ADDRESS CYCLE**: PLxx ON BD, BAPR0 (name from Fig. IV.2.3)
- **DATA CYCLE/SEARCH CYCLE**: search, ident code back, BD -> A (name from Fig. IV.2.3)

Fig. IV.2.5 itself names no phase; the names are ND's from Fig. IV.2.3 (same cycle). We put the flag setting (steps 3-8) in the address cycle because the text (p129) says it happens at BAPR0, and the ~100 ns wait (step 9) in the search phase.

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): 🟨 ADDRESS CYCLE; 🟫 DATA CYCLE/SEARCH CYCLE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 🟨 ADDRESS CYCLE | both | CPU | IDENT PL CODE register onto BD (6 lines, circled 6, hollow arrowhead into the latch) | IDENT PL CODE; PLxx ON BD; 6 | Fig. IV.2.5 p128 |
| 🔹2 | 🟨 ADDRESS CYCLE | both | CPU | PLxx valid on BD: BAPR0 to the interfaces (arrowhead at the latch) | PLxx VALID ON BD; BAPR0 | Fig. IV.2.5 p128; p129 |
| 🔹3 | 🟨 ADDRESS CYCLE | both | interface | PLxx latched; the interrupt status lines from the device(s) are latched in the dashed part of the same latch (3 dashed arrows in, 3 dashed arrows out) | PLxx LATCH; INTERRUPT STATUS LINES FROM DEVICE(S) | Fig. IV.2.5 p128; p129 |
| 🔹4 | 🟨 ADDRESS CYCLE | both | interface | Interrupt set on this level? | INTERRUPT SET ON LEVEL | Fig. IV.2.5 p128 |
| 🔹5 | 🟨 ADDRESS CYCLE | pass | interface | NO: connect BINIDENT to BOUTIDENT (the NO line hops over the status line) | NO; CONNECT BINIDENT TO BOUT IDENT | Fig. IV.2.5 p128 |
| 🔹6 | 🟨 ADDRESS CYCLE | found | interface | YES: was the interrupt status set at BAPR0? (status line from the latch, sloped arrow into this diamond) | YES; INTERRUPT STATUS SET AT BAPR0 | Fig. IV.2.5 p128; p129 |
| 🔹7 | 🟨 ADDRESS CYCLE | pass | interface | NO: connect BINIDENT to BOUTIDENT | NO; CONNECT BINIDENT TO BOUT IDENT | Fig. IV.2.5 p128 |
| 🔹8 | 🟨 ADDRESS CYCLE | found | interface | YES (no label drawn): set the flag and wait for BINIDENT (dashed box) | SET "FLAG" AND WAIT FOR BINIDENT | Fig. IV.2.5 p128; p129-130 |
| 🔹9 | 🟫 DATA CYCLE/SEARCH CYCLE | both | CPU | Wait about 100 ns after BAPR0 before starting the search (dashed box, big arrowhead down) | WAIT TO START SEARCH TO ~ 100 ns AFTER BAPR0 | Fig. IV.2.5 p128; p129 |
| 🔹10 | 🟫 DATA CYCLE/SEARCH CYCLE | both | CPU -> chain | CPU sends BOUT IDENT; it passes other modules (dashed box) and arrives as BINIDENT | BOUT IDENT; DELAY IN OTHER MODULES; BINIDENT | Fig. IV.2.5 p128; p126 |
| 🔹11 | 🟫 DATA CYCLE/SEARCH CYCLE | pass | interface | Not flagged: BINIDENT goes straight on to BOUTIDENT (the connection made in step 5/7) | CONNECT BINIDENT TO BOUT IDENT | Fig. IV.2.5 p128; p126 |
| 🔹12 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | Flagged and BINIDENT arrives: stop the search, return the ident code | STOP SEARCH AND RETURN IDENT CODE | Fig. IV.2.5 p128; p130 |
| 🔹13 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | Enable the ident code register onto BD | ENABLE IDENT CODE TO BD; IDENT CODE | Fig. IV.2.5 p128 |
| 🔹14 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface -> CPU | BDRY0 back to the CPU (two arrowheads at the CPU side): ident code valid on BD; cycle completed, bus released | BDRY0; IDENT CODE VALID ON BD; IDENT CYCLE COMPLETED - RELEASE BUS | Fig. IV.2.5 p128 |
| 🔹15 | 🟫 DATA CYCLE/SEARCH CYCLE | found | CPU | ID code on BD (8 lines, circled 8) into the A register (hollow arrowhead) | ID, CODE ON BD; 8; A REGISTER | Fig. IV.2.5 p128; p124 |

## Drawing (redrawn from the scan)

![Fig. IV.2.5 redrawn](./p128-fig-IV.2.5.flow.svg)

## Activity diagrams

Source (PlantUML): [found](./p128-fig-IV.2.5.plantuml-found.puml), [pass](./p128-fig-IV.2.5.plantuml-pass.puml).

![Activity diagram: found](./p128-fig-IV.2.5.plantuml-found.svg)

![Activity diagram: pass](./p128-fig-IV.2.5.plantuml-pass.svg)

## Timing

Source (WaveDrom JSON): [found](./p128-fig-IV.2.5.wavedrom-found.json), [pass](./p128-fig-IV.2.5.wavedrom-pass.json).

![Timing: found](./p128-fig-IV.2.5.wavedrom-found.svg)

![Timing: pass](./p128-fig-IV.2.5.wavedrom-pass.svg)

## What the drawings cannot show exactly like ND



## Open and inferred points

- The second diamond's YES label is not printed; the way down is read as YES.
- Where the NO line of the first diamond hops: it crosses the status line coming down from the latch (read at 300 dpi).

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| frames: CPU (open box), PIO AND DMA INTERFACES (three stacked frames) | yes | lanes | row names |
| dashed CPU bus handshake region around PLxx VALID ON BD / WAIT TO START SEARCH / IDENT CYCLE COMPLETED | yes | as text | n/a |
| 3-D boxes: IDENT PL CODE, PLxx LATCH, CONNECT BINIDENT TO BOUT IDENT, STOP SEARCH AND RETURN IDENT CODE, IDENT CODE, A REGISTER | yes | yes | n/a |
| dashed boxes: WAIT TO START SEARCH..., DELAY IN OTHER MODULES, SET "FLAG" AND WAIT FOR BINIDENT | yes | as text '(dashed)' | n/a |
| two diamonds with YES/NO labels as printed (second YES missing) | yes | yes | n/a |
| PLxx ON BD double line, circled 6, hollow head; ID, CODE ON BD double line, circled 8, hollow head | yes | yes | BD row |
| BAPR0 arrow; BDRY0 arrow with two heads; BOUT IDENT and BINIDENT labels | yes | yes | yes |
| interrupt status: 3 dashed arrows in, dashed latch part, 3 dashed arrows out, brace under the latch | yes | as text | n/a |
| status line from the top down, sloped arrow into the second diamond; NO line hops over it | yes | as text | n/a |
| ENABLE IDENT CODE TO BD line into the IDENT CODE register | yes | yes | n/a |
| labels IDENT CODE VALID ON BD, IDENT CYCLE COMPLETED - RELEASE BUS | yes | yes | yes |
| both paths: flagged, not flagged | yes | one diagram each | one waveform each |

## Checked

- Checked against PDF page 128 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. IV.2.3](./p125-fig-IV.2.3.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# Figure IV.2.3 - IDENT PLxx Interrupt Search via the NORD-100 Bus

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 125.
Back to the manual: [page 125](../ND-06.016.01_NORD-100_Input_Output_System.md#page-125)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: A timing diagram with a small CPU block drawing on its left: SVG + WaveDrom + table. No PlantUML: it is a timing diagram, not a flowchart. One waveform: ND draws only the case where an interface is found.

## The original

![Scan of Fig. IV.2.3](./p125-fig-IV.2.3.scan.png)

## Phases

- **BEFORE THE ADDRESS CYCLE**: BINT XX already low (not an ND phase name)
- **ADDRESS CYCLE**: PLXX -> IDB -> WDA -> BD
- **DATA CYCLE/SEARCH CYCLE**: AT THE RECEPTION OF BDRYo: BD -> DBR -> IDB -> A

ND's captions in the CPU frame: ADDRESS CYCLE / PLXX -> IDB -> WDA -> BD / DATA CYCLE/SEARCH CYCLE / AT THE RECEPTION OF BDRYo / BD -> DBR -> IDB -> A. 'AT THE RECEPTION OF BDRYo' is drawn under DATA CYCLE/SEARCH CYCLE, so we keep it inside that phase (step 10), not as a phase of its own. We end the address cycle at the BAPR rise and start the search with the BINIDENT fall; the ~100 ns between them (p129) is put in the search phase (step 4).

## Step table

Phase colours (GitHub shows no table colours, so a coloured square marks each phase): ⬜ BEFORE THE ADDRESS CYCLE; 🟨 ADDRESS CYCLE; 🟫 DATA CYCLE/SEARCH CYCLE. 🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹0 | ⬜ BEFORE THE ADDRESS CYCLE | found | interfaces | BINT XX is already low: one or more interfaces hold the wired-OR interrupt line (pull-up to Vcc). The BINT lines feed PID bits 0-3 (four dashed arrows) | BINT XX; WIRED OR; Vcc; PID 0..5 | Fig. IV.2.3 p125 |
| 🔹1 | 🟨 ADDRESS CYCLE | found | CPU | PLxx onto BD 0-23 (PLxx -> IDB -> WDA -> BD) | ADDRESS CYCLE; PLXX -> IDB -> WDA -> BD; PLXX; IDB 0-15; WDA; BD 0-23 | Fig. IV.2.3 p125 |
| 🔹2 | 🟨 ADDRESS CYCLE | found | CPU | BAPRo low; dashed arrow up from the BAPR fall to PLXX on BD | BAPRo; PLXX VALID | Fig. IV.2.3 p125; p124, p129 |
| 🔹3 | 🟨 ADDRESS CYCLE | found | CPU | BAPRo high: address cycle over | - | Fig. IV.2.3 p125 |
| 🔹4 | 🟫 DATA CYCLE/SEARCH CYCLE | found | CPU | About 100 ns from the BAPR leading edge for the interfaces to set their flag (not drawn in IV.2.3) | - (not drawn in IV.2.3) | p129 |
| 🔹5 | 🟫 DATA CYCLE/SEARCH CYCLE | found | CPU, chain | BINIDENTo goes low at the interface that has the flag | BINIDENTo; INTERFACE ON SAME LEVEL IS FOUND | Fig. IV.2.3 p125 |
| 🔹6 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | At that point BINT XX is drawn rising (dashed arrow up from the 'found' mark), with a dashed line going on at the low level. INFERRED: this card lets go, others may still hold the line | BINT XX | Fig. IV.2.3 p125; ND-100-BUS-CYCLES.md open item 4 |
| 🔹7 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | BOUTIDENTo does not change: the chain stops here | BOUTIDENTo | Fig. IV.2.3 p125; p130 |
| 🔹8 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | Ident code onto BD 0-23 | IDENT CODE | Fig. IV.2.3 p125; p130 |
| 🔹9 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | BDRYo low; dashed arrow up from the BDRY fall to IDENT CODE on BD | BDRYo; IDENT CODE VALID ON BD | Fig. IV.2.3 p125 |
| 🔹10 | 🟫 DATA CYCLE/SEARCH CYCLE | found | CPU | On BDRY: BD -> DBR -> IDB -> A (DBR fed from BD 0-23, DBR out to IDB 0-15) | AT THE RECEPTION OF BDRYo; BD -> DBR -> IDB -> A; DBR | Fig. IV.2.3 p125 |
| 🔹11 | 🟫 DATA CYCLE/SEARCH CYCLE | found | CPU, chain | BINIDENTo goes high: curved arrow from the BDRY fall | - | Fig. IV.2.3 p125; ND-100-BUS-CYCLES.md open item 3 |
| 🔹12 | 🟫 DATA CYCLE/SEARCH CYCLE | found | interface | BDRYo goes high: curved arrow from the BINIDENT rise; ident code leaves BD | - | Fig. IV.2.3 p125 |

## Drawing (redrawn from the scan)

![Fig. IV.2.3 redrawn](./p125-fig-IV.2.3.flow.svg)

## Timing

Source (WaveDrom JSON): [found](./p125-fig-IV.2.3.wavedrom-found.json).

![Timing: found](./p125-fig-IV.2.3.wavedrom-found.svg)

## What the drawings cannot show exactly like ND

- No PlantUML: it is a timing diagram, not a flowchart. One waveform: ND draws only the case where an interface is found.

## Open and inferred points

- BINT XX rising at 'found' with a dashed low line after it: not explained in the text (ND-100-BUS-CYCLES.md open item 4).
- Who takes BINIDENT high: INFERRED the CPU removes its search signal (ND-100-BUS-CYCLES.md open item 3).
- The ~100 ns (p129) is not drawn in this figure; step 4 is from the text.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| PID register (3-D), bit marks 5 4 3 2 1 0, dashed separators | yes | n/a | n/a |
| four dashed arrows into PID bits 3 2 1 0 from a dashed bundle; solid arrow from the wired-OR line | yes | n/a | as text in head |
| Vcc, resistor, junction dot, WIRED OR symbol (circle with slash) on BINT XX | yes | n/a | row name |
| DBR and WDA (3-D boxes); IDB 0-15 line with arrowheads both ends; DBR -> IDB arrow down; IDB arrow into WDA | yes | n/a | n/a |
| WDA -> BD 0-23 with junction dot, branch up into DBR (arrowhead) | yes | n/a | n/a |
| dashed CPU frame with ADDRESS CYCLE / PLXX -> IDB -> WDA -> BD / DATA CYCLE/SEARCH CYCLE / AT THE RECEPTION OF BDRYo / BD -> DBR -> IDB -> A | yes | n/a | PHASE row + head |
| arrows out of the frame: BAPRo, BINIDENTo; arrow into the frame: BDRYo (dashed stub) | yes | n/a | row names (CPU)/(interface) |
| BINT XX: high, fall, break mark, low, rise at 'found' + dashed low continuation, break mark at end | yes | n/a | yes; dashed part as note |
| BD 0-23: break mark, PLXX box, IDENT CODE box, break mark | yes | n/a | yes |
| BAPRo: arrowhead at start, low pulse, label PLXX VALID, dashed arrow up to PLXX | yes | n/a | yes |
| BINIDENTo: arrowhead at start, fall (dot) at found, rise after BDRY | yes | n/a | yes |
| BOUTIDENTo: flat line, break mark | yes | n/a | yes |
| BDRYo: arrowhead at start pointing LEFT (to CPU), fall (dot), rise | yes | n/a | yes |
| curved arrow BDRY fall -> BINIDENT rise; curved arrow BINIDENT rise -> BDRY rise | yes | n/a | yes (edges) |
| dashed vertical marks with labels INTERFACE ON SAME LEVEL IS FOUND and IDENT CODE VALID ON BD (arrowheads up) | yes | n/a | edge labels |

## Checked

- Checked against PDF page 125 (scan rendered at 300-500 dpi).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

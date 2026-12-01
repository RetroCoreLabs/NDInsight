# Figure III.2.1 - (no title printed - the caption ends at the colon)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 102.
Back to the manual: [page 102](../ND-06.016.01_NORD-100_Input_Output_System.md#page-102)

How to read this page: the scan is the authority. The table says what each step is; the drawings show the same thing.
Views made: SVG, PlantUML (one per path: LEGAL, NOT LEGAL), step table. No WaveDrom: see cannot-show note.

## The original

![Scan of Fig. III.2.1](./p102-fig-III.2.1.scan.png)

## Step table

🔹n = step number, the same number as in the drawings. This figure has no ND phase names.

| # | Phase | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | - | both | MMS | Is the memory management system (MMS) module in the machine? NO goes straight to LEGAL (line joins the right-hand NO line, no arrowhead until the LEGAL box) | IS MMS PRESENT; NO; YES | Fig. III.2.1 p102 |
| 🔹2 | - | both | MMS | Is the MMS switched on? NO joins the same line (junction dot) | IS MMS ON; NO; YES | Fig. III.2.1 p102 |
| 🔹3 | - | both | MMS | Is the ring number of the running program below 2? NO joins the same line (junction dot); YES goes down | RING NO. <2; NO; YES | Fig. III.2.1 p102; text p101 (privileged only with RING >= 2 when MMS is on) |
| 🔹4 | - | legal | MMS | Privileged instruction is legal. Reached by an arrow from the joined NO line (no dot where the arrow leaves the line) | PRIV, INSTR IS LEGAL  (comma as printed) | Fig. III.2.1 p102 |
| 🔹5 | - | legal | MMS -> CPU | B connector line Bc14 carries EPRIV = 1 to the CPU (arrow into the Bc14 box) | Bc14 (bold); EPRIV,= "1" | Fig. III.2.1 p102; legend on p102 |
| 🔹6 | - | not legal | MMS | Privileged instruction is not legal (ring 0 or 1 with MMS on) | PRIV. INSTR NOT LEGAL | Fig. III.2.1 p102 |
| 🔹7 | - | not legal | MMS -> CPU | Bc14 carries EPRIV = 0 to the CPU (plain line, NO arrowhead in ND's drawing) | Bc14 (bold); EPRIV, =  "0" | Fig. III.2.1 p102 |

- Legend under the figure, verbatim: "EPRIV: Enable privileged instruction"; "Bc14: B connector line carrying EPRIV from MMS (Memory Management System) to CPU".
- What the CPU does with EPRIV is Fig. III.2.2 (map address changes, illegal use goes to the ERROR routine), text p101.

## Drawing (redrawn from the scan)

![Fig. III.2.1 redrawn](./p102-fig-III.2.1.flow.svg)

## Activity diagrams

Source (PlantUML): [legal](./p102-fig-III.2.1.plantuml-legal.puml), [notlegal](./p102-fig-III.2.1.plantuml-notlegal.puml).

![Activity diagram: legal](./p102-fig-III.2.1.plantuml-legal.svg)

![Activity diagram: notlegal](./p102-fig-III.2.1.plantuml-notlegal.svg)

## What the drawings cannot show exactly like ND

- No timing view. The figure has no time axis and neither it nor the text gives any signal timing; a waveform would be invented.

## Open and inferred points

- OPEN: "EPRIV," is printed with a comma after EPRIV on both Bc14 labels. It may be a subscript (EPRIV with an index) badly printed; the scan at 400 dpi shows a comma. Whether "1"/"0" is the logic value or the electrical level on the backplane pin is not stated.
- OPEN: the caption "Figure III.2.1:" has no title text in the scan.

## Checked

- Checked against PDF page 102.
- Figure pages named on this page: [Fig. III.2.2](./p103-fig-III.2.2.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# Programmed output to a PIO interface: poll status bit 3, write the data register, start the output

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 56 (ND page I-3-26).
Back to the manual: [page 56](../ND-06.016.01_NORD-100_Input_Output_System.md#page-56)

The flowchart is the "flow chart below" of section I.3.6.3 "Programmed Output to a PIO Interface" on the same page. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG, step table, PlantUML (one diagram: the NO answer only loops back). No WaveDrom: see below.

## The original

![Scan of p56 figure](./p56-fig-u1.scan.png)

## Phases

ND gives no phase names. ND numbers the steps 1, 2, 3 in circles (step 1 is a brace over the status read and the test); that number is the "ND step" column. No colours.

## Step table

🔹n = step number, the same number as in the drawings. This figure has no ND phase names.

| # | ND step | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 1 | both | program (CPU) | Read the output status register into A. | READ OUTPUT CH. STATUS REGISTER / (blank line) / - OSR → A REGISTER | p56 |
| 🔹2 | 1 | both | program (CPU) | Is status bit 3 set (output data register empty and ready)? | IS / OUTPUT DATA / REGISTER READY? / -OSR BIT 3 = "1"  (no "?" after "1", as printed) | p56; text p56 step 1 |
| 🔹3 | 1 | not ready | program (CPU) | NO: the line goes right, up above the first box, left, and down into the top of the first box (arrowhead there). Read the status again. | NO | p56 |
| 🔹4 | 2 | ready | program (CPU) | YES: write A to the output data register. | YES; OUTPUT DATA / (blank line) / - A REGISTER → ODR (text centred in the box) | p56; text p56 step 2 |
| 🔹5 | 3 | ready | program (CPU) | Start the output: set bit 2 in the output control register. | ACTIVATE OUTPUT TRANSFER / (blank line) / - SET BIT 2 IN OCR | p56; text p56 step 3 |

Legend printed in the figure, verbatim:

- OSR: OUTPUT CHANNEL STATUS REGISTER
- ODR: OUTPUT CHANNEL DATA REGISTER
- OCR: OUTPUT CHANNEL CONTROL REGISTER

## Drawing (redrawn from the scan)

![p56 figure redrawn](./p56-fig-u1.flow.svg)

## Activity diagrams

Source (PlantUML): [main](./p56-fig-u1.plantuml-main.puml).

![Activity diagram: main](./p56-fig-u1.plantuml-main.svg)

## What the drawings cannot show exactly like ND

- No timing view. A program flowchart: no signals and no time axis in the figure or text.
- The circled ND step numbers 1-3 are drawn as plain circles; the blue pills are the step table rows.

## Open and inferred points

- INFERRED: "who" = the program in the CPU (same pattern as the input program on p55); the figure itself does not say.

## Checked

- Checked against PDF page 56 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

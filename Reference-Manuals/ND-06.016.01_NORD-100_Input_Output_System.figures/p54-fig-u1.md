# Programmed input from a PIO interface: start the channel, poll status bit 3, read the data register

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 54 (ND page I-3-24).
Back to the manual: [page 54](../ND-06.016.01_NORD-100_Input_Output_System.md#page-54)

The flowchart belongs to section I.3.6.2 "Programmed Input from a PIO Interface" (text on p53, program on p55). No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG, step table, PlantUML (one diagram: the NO answer only loops back). No WaveDrom: see below.

## The original

![Scan of p54 figure](./p54-fig-u1.scan.png)

## Phases

ND gives no phase names. ND numbers the steps 1, 2, 3 in circles (step 2 is a brace over the status read and the test); that number is the "ND step" column. No colours.

## Step table

🔹n = step number, the same number as in the drawings. This figure has no ND phase names.

| # | ND step | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | 1 | both | program (CPU) | Turn the input channel on: write a word with bit 2 set to the input control register. | INITIATE TRANSFER / - SET BIT 2 IN ICR | p54; text p53 step 1; program p55 (SAA 4, IOX ICR) |
| 🔹2 | 2 | both | program (CPU) | Read the input status register into A. | READ INPUT CHANNEL STATUS / REGISTER / - ISR → A REGISTER | p54; p55 (IOX ISR) |
| 🔹3 | 2 | both | program (CPU) | Is status bit 3 (ready for transfer) set? | INPUT DATA / READY / - ISR BIT 3 = "1"? (diamond) | p54; text p53 (RFT = status bit 3); p55 (BSKP ONE 30 DA) |
| 🔹4 | 2 | not ready | program (CPU) | NO: the line goes right, up, and left into the line between box 1 and box 2; the arrowhead is at that joining point. Read the status again. | NO | p54; p55 (JMP LOOP) |
| 🔹5 | 3 | ready | program (CPU) | YES: read the input data register into A. | YES; READ INPUT CHANNEL DATA REG. / (blank line) / - IDR → A REGISTER | p54; p55 (IOX IDR) |

Legend printed in the figure, verbatim:

- ICR: Input channel control register
- ISR: Input channel status register
- IDR: Input channel data register

Text before the figure (p53): "Reading a byte or word from a PIO interface may be divided up into three steps: 1. Enable the input channel ... 2. Check whether the input data register contains valid data ... If YES: 3. Read the input data register."

## Drawing (redrawn from the scan)

![p54 figure redrawn](./p54-fig-u1.flow.svg)

## Activity diagrams

Source (PlantUML): [main](./p54-fig-u1.plantuml-main.puml).

![Activity diagram: main](./p54-fig-u1.plantuml-main.svg)

## What the drawings cannot show exactly like ND

- No timing view. A program flowchart: no signals and no time axis in the figure or text.
- The circled ND step numbers 1-3 are drawn as plain circles; the blue pills are the step table rows.

## Open and inferred points

- INFERRED: "who" = the program in the CPU, from the program on p55; the figure itself does not say.

## Checked

- Checked against PDF page 54 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

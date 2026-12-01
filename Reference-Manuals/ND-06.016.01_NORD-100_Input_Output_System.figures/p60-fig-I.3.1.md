# Figure I.3.1 - DMA Transfer in Three Steps

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 60 (ND page I-3-30).
Back to the manual: [page 60](../ND-06.016.01_NORD-100_Input_Output_System.md#page-60)

ND numbered this figure I.3.1, a number already used for an earlier figure in chapter I.3; the number is kept as printed. The OCR wrote "Figure 1.3.1" (digit one); the scan has the letter I.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG, step table, PlantUML (one diagram: the NO answer only loops back). No WaveDrom: see below.

## The original

![Scan of Fig. I.3.1](./p60-fig-I.3.1.scan.png)

ND's caption: *Figure I.3.1: DMA Transfer in Three Steps*

## Phases

ND marks three stretches with braces: STEP 1, STEP 2, STEP 3. These are ND's own names but not bus phases, so they are a column, not colours.

## Step table

🔹n = step number, the same number as in the drawings. This figure has no ND phase names.

| # | ND step | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | STEP 1 | both | driver program (CPU) | Load the DMA controller's registers from A: memory address, block address on the device, word count, control word. | DMA TRANSFER INITIALIZATION: / A → MAR % Memory Address Register / A → BAR % Block address register / A → WC % Word count register / A → CW % Control word register  (3-D box) | Fig. I.3.1 p60; text p58 (driver writes the registers with IOX; control bit 2 starts the device) |
| 🔹2 | STEP 2 | both | DMA interface | Move one word. A wide hollow 3-D arrow leads from STEP 1 into this box. | DMA TRANSFER / READ DEVICE: / Device data → Interface → Memory / WRITE DEVICE: Memory (MAR) → Interface → Device  (3-D box) | p60; text p59 (data moves at the device's speed, CPU free) |
| 🔹3 | STEP 2 | both | DMA interface | Step the memory address up and the word count down. | MAR + 1 → MAR / WC - 1 → WC  (small specks above "+" and "-" on the scan) | p60 |
| 🔹4 | STEP 2 | both | DMA interface | Is the word count zero? A short 3-D pipe joins the box to the diamond. | WC = 0?  (3-D diamond) | p60; text p59 (done when the word counter is zero) |
| 🔹5 | STEP 2 | not done | DMA interface | NO: a 3-D pipe runs left, up, and back into the top of the DMA TRANSFER box, ending in a hollow 3-D arrowhead beside the arrow from STEP 1. | NO | p60 |
| 🔹6 | STEP 3 | done | driver program (CPU) | YES (3-D pipe down): the transfer is finished; read the status register into A. | YES; DMA TR ANSFER / FINISHED (gap in "TRANSFER" as printed); STATUS REGISTER → A | p60; text p59 (status bit 3 set; interrupt on level 11 if ION and enabled - not drawn) |
| 🔹7 | STEP 3 | done | driver program (CPU) | Read the last memory address into A. | MAR<sub>end</sub> → A | p60 |
| 🔹8 | STEP 3 | done | driver program (CPU) | Quality check: last address minus first address must equal the start word count. | QUALITY CHECK; MAR<sub>end</sub> - MAR<sub>start</sub> = WC<sub>start</sub> | p60 |
| 🔹9 | STEP 3 | done | driver program (CPU) | Two "OK?" marks on the right side of the box: each a short line from a dot on the box side; both join one vertical line. | OK? (twice) | p60 |
| 🔹10 | - | OK | driver program (CPU) | YES: start the next transfer (arrow down, below the caption). | YES; Initiate next transfer | p60 |

## Drawing (redrawn from the scan)

![Fig. I.3.1 redrawn](./p60-fig-I.3.1.flow.svg)

## Activity diagrams

Source (PlantUML): [main](./p60-fig-I.3.1.plantuml-main.puml).

![Activity diagram: main](./p60-fig-I.3.1.plantuml-main.svg)

## What the drawings cannot show exactly like ND

- No timing view. A flowchart of program and controller steps; the figure gives no signal timing.
- PlantUML has no 3-D boxes, pipes or hollow arrows; the SVG draws them, the activity diagram uses plain boxes.
- The two OK? marks are one step (row 9) in the activity diagram.

## Open and inferred points

- OPEN: what happens when an OK? check fails is not drawn; only the YES line exists.
- OPEN: which two checks the two OK? marks belong to. They sit level with "QUALITY CHECK" and with the MAR end - MAR start line; they may mean "status OK?" and "count OK?", but ND does not say.
- OPEN: the left NO pipe has a small kink on the scan, part way up; it looks like a drawing slip, not a symbol.
- INFERRED: "who" for STEP 2 = the DMA interface and for STEPS 1 and 3 = the driver program, from the text on pp. 58-59; the figure does not name them.

## Checked

- Checked against PDF page 60 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

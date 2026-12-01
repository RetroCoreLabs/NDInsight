# Handling an I/O interface interrupt: IDENT, pick the driver, check status, move data

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 80 (ND page I-4-16).
Back to the manual: [page 80](../ND-06.016.01_NORD-100_Input_Output_System.md#page-80)

The flowchart is the "flow chart below" of section I.4.5.5.3 "Handling of I/O Interface Interrupts" on p80. No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG, step table, PlantUML (one per path: status OK, status not OK). No WaveDrom: see below.

## The original

![Scan of p80 figure](./p80-fig-u1.scan.png)

## Phases

ND gives no phase names. The brace "Use IDENT code for separate I/O drivers" covers rows 1-2; it is drawn, not coloured.

## Step table

🔹n = step number, the same number as in the drawings. This figure has no ND phase names.

| # | Path | Who | What happens | ND box / line text (verbatim) | Source |
|---|---|---|---|---|---|
| 🔹1 | both | program on the interrupt level | Run IDENT for the level to find which interface interrupted (3-D box). | Execute IDENT <PL > / to identify the interrupt source | p80; text p74 |
| 🔹2 | both | same | Use the ident code now in A to choose the device driver (3-D box). Brace on the left: "Use IDENT code for separate I/O drivers". | Use IDENT CODE in A register / to separate device drivers | p80; text p74 (ident code table -> device data field -> driver) |
| 🔹3 | other device | same | A line leaves the down line below box 2, goes left, down past I/O DRIVER 1 and right into I/O DRIVER 2 (no junction dot). | - | p80 |
| 🔹4 | this device | I/O DRIVER 1 | Find the reason for the interrupt by reading the status register (big 3-D box "I/O DRIVER 1"). | I/O DRIVER 1; Check INTERRUPT REASON / by reading STATUS-REG. | p80 |
| 🔹5 | both | I/O DRIVER 1 | Is the status OK? | STATUS OK? (diamond) | p80 |
| 🔹6 | error | I/O DRIVER 1 | NO: line right, then down with "NO" on it, arrow to the error routine. | NO; JUMP / ERROR / ROUTIN[E] (the last letter is hidden by the box's right edge) | p80 |
| 🔹7 | OK | I/O DRIVER 1 | YES: read the data (input) or write the data (output). | YES; READ DATA or OUTPUT DATA | p80 |
| 🔹8 | OK | I/O DRIVER 1 | Set the device up for the next transfer. | Enable and Activate device for / next transfer | p80; text p74 (driver resets the interrupt, starts the next exchange, returns) |
| 🔹9 | other device | I/O DRIVER 2 | Arrow into the next driver box; the page ends after its top edge. | I/O DRIVER 2 | p80 |

## Drawing (redrawn from the scan)

![p80 figure redrawn](./p80-fig-u1.flow.svg)

## Activity diagrams

Source (PlantUML): [error](./p80-fig-u1.plantuml-error.puml), [ok](./p80-fig-u1.plantuml-ok.puml).

![Activity diagram: error](./p80-fig-u1.plantuml-error.svg)

![Activity diagram: ok](./p80-fig-u1.plantuml-ok.svg)

## What the drawings cannot show exactly like ND

- No timing view. A program flowchart: no signals and no time axis in the figure or text.
- PlantUML has no 3-D boxes; the driver box is a swimlane "I/O DRIVER 1".
- I/O DRIVER 2 is cut off at the bottom of ND's page; the SVG draws its sides dashed and says so.

## Open and inferred points

- OPEN: no line leaves the I/O DRIVER 1 box after "Enable and Activate device for next transfer". The text on p74 says the driver returns control to the interrupted program; the figure does not draw it.
- OPEN: the last letter of "ROUTIN[E]" is under the box edge on the scan.
- INFERRED: rows 3 and 9 are "another device" because the line goes to I/O DRIVER 2; ND writes no condition on it.

## Checked

- Checked against PDF page 80 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

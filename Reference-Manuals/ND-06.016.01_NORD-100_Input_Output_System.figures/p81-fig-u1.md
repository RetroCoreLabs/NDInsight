# From interrupt to driver program: PID, IDENT code, ident code table, device data field, driver, IOX, interface

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 81 (ND page I-4-17).
Back to the manual: [page 81](../ND-06.016.01_NORD-100_Input_Output_System.md#page-81)

ND printed this page sideways (landscape). The scan and the redraw here are turned 90 degrees so they read left to right; nothing else is changed. It goes with the text on p74 ("The ident code ... is used to via an ident code table, to enter the interrupting device's data field ..."). No figure number in ND's manual: ND printed this drawing without a caption, so it is named by its PDF page.

How to read this page: the scan is the authority. The table says what each step or part is; the drawings show the same thing.
Views made: SVG and element table. A picture of where things are and what points to what; it has no decisions and no timing, so no PlantUML and no WaveDrom.

## The original

![Scan of p81 figure](./p81-fig-u1.scan.png)

## Element table

🔹n = step number, the same number as in the drawings. The numbers mark the parts in the drawing.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | interrupt line | INTERRUPT LEVEL; EXTERNAL TO CPU | From the top of the Hardware I/O Interface up, then left above the PID register, with branches down into bits 13, 12, 11 and 10 | one line; a dot and a filled arrowhead at each of the four bits | p81 |
| 🔹2 | register | PID; 15 14 13 12 11 10 9 8 7 6 5 .......... 0 | PID: bits 15-10 in a solid box, bits 9-0 in a dashed box | solid and dashed outline | p81 |
| 🔹3 | note | Enter level xx | The CPU enters the interrupting level | under the PID | p81 |
| 🔹4 | instruction + arrow | LEVxx,  IDENT PLxx; IDENT CODE (bold) | On level xx the program runs IDENT PLxx; the ident code comes into A | arrow down into the A register | p81; text p74 |
| 🔹5 | register | A register | The A register holding the ident code | long thin box | p81 |
| 🔹6 | table + arrow | Ident code table | The ident code picks a row in the table | curved arrow from the A register's right end; the table box has two lines near its top marking one row | p81; text p74 |
| 🔹7 | data field + arrow | Interrupting devices data field | The table row points to the device's data field | curved arrow from the table's marked row; the field box also has one row marked | p81; text p74 |
| 🔹8 | box + arrow | Driver Program | The data field holds the address of the driver program, which is started | curved arrow from the field's marked row | p81; text p74 |
| 🔹9 | double arrow | IOX | The driver talks to the interface with IOX instructions | arrowheads at both ends; crosses the dashed CPU border | p81; text p74 |
| 🔹10 | box | Hardware I/O Interface | The interface card, outside the CPU | box | p81 |
| 🔹11 | rounded box + double arrow | External Device | The device behind the interface | rounded ends; short double arrow to the interface | p81 |
| - | dashed line | IN CPU / EXTERNAL TO CPU | Border between the CPU side (left) and the outside (right) | long dashed line; it stops below the interrupt line | p81 |

## Drawing (redrawn from the scan)

![p81 figure redrawn](./p81-fig-u1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: the picture shows where things are and what points to what, with no branch and no timing. The order is in the element table (rows 1-11).
- The page is printed sideways; the redraw is turned to read left to right.
- The curved ND arrows are drawn as rounded corners.

## Open and inferred points

- OPEN: which row of each table the arrows use is only marked by two lines; ND does not say what the marked rows hold.

## Checked

- Checked against PDF page 81 (rendered at 400 dpi, details read at higher zoom), box by box and line by line.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

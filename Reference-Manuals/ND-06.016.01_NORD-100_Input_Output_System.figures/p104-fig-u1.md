# IOX and IOXT place the device register address in R1 and enter the common routine IOXXT

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 104.  
Back to the manual: [page 104](../ND-06.016.01_NORD-100_Input_Output_System.md#page-104)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p104-fig-u1` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + PlantUML (one diagram per path) + step table. A flowchart of microprogram steps: no signal timing is printed, so no WaveDrom.

## The original

![Scan of the figure on p104](./p104-fig-u1.scan.png)

## Phases

ND names no phase in this figure.

## Step table

🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | - | IOXT | CPU microprogram | IOXT instruction enters its own routine | IOXT (arrow into the first box) | p104 |
| 🔹2 | - | IOXT | CPU microprogram | The IOXT device register address goes to scratch register R1, from T | PLACE IOXT DEV. REG. ADDR. IN / A CPU SCRATCH REGISTER – / T → R1 | p104 |
| 🔹3 | - | IOX | CPU microprogram | IOX instruction enters its own routine | IOX (arrow into the second box) | p104 |
| 🔹4 | - | IOX | CPU microprogram | The IOX device register address goes to R1, from bits 0-10 of GPR | PLACE IOX DEV. REG. ADDR. IN A / CPU SCRATCH REGISTER / GPR (0-10 ) → R1 | p104 |
| 🔹5 | - | IOXT | CPU microprogram | From the IOXT box a line goes down, right, down past the IOX box and left; its arrowhead meets the line under the IOX box | line with arrowhead pointing left onto the IOX output line | p104 |
| 🔹6 | - | both | CPU microprogram | Both go on in the common routine | IOXXT / – COMMON ROUTINE FOR / EXECUTION OF IOX / IOXT | p104 |

## Drawing (redrawn from the scan)

![Redrawn](./p104-fig-u1.flow.svg)

## Activity diagrams (one per path)

Sources: [ioxt](./p104-fig-u1.plantuml-ioxt.puml), [iox](./p104-fig-u1.plantuml-iox.puml).

![Path ioxt](./p104-fig-u1.plantuml-ioxt.svg)

![Path iox](./p104-fig-u1.plantuml-iox.svg)

## What the drawings cannot show exactly like ND

- PlantUML has no 3-D slab box; its boxes are plain.
- The join of the IOXT line onto the IOX line is a plain merge in PlantUML.

## Open and inferred points

- OPEN: the text does not say what 'GPR' is or why only bits 0-10 are used; the bit field matches the 11-bit device register address of Fig. III.2.8 (p115), INFERRED.
- INFERRED: 'T' is the CPU's T register (the IOXT address source); not said on p104.

## Checked

- Checked against PDF page 104 (400 dpi page, 1200 dpi crops). Marks ticked: labels IOXT and IOX with arrows into the boxes; three slab boxes with their text, the dash after REGISTER, the arrows in 'T → R1' and 'GPR (0-10 ) → R1', the dash before COMMON; the joining line (down, right, down, left) with arrowhead; arrow down into IOXXT.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

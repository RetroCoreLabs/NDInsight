# IOXXT: real-time clock, terminal 1 or a transfer on the NORD-100 bus

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 105.  
Back to the manual: [page 105](../ND-06.016.01_NORD-100_Input_Output_System.md#page-105)

No figure number in ND's manual: ND printed this drawing without a number or caption. The name `p105-fig-u1` is ours.

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.  
Views made: SVG + PlantUML (one diagram per path) + step table. A flowchart of microprogram steps: no signal timing is printed, so no WaveDrom.

## The original

![Scan of the figure on p105](./p105-fig-u1.scan.png)

## Phases

ND names no phase in this figure.

## Step table

🔹n = step number, the same number as in the drawings.

| # | Phase | Path | Who | What happens | ND text (verbatim) | Source |
|---|---|---|---|---|---|---|
| 🔹1 | - | all | CPU microprogram | Start of the common routine | IOXXT | p105 |
| 🔹2 | - | all | CPU microprogram | Is the device number the RTC's, 10 octal? | RTC / DEV. NO: 10₈ (diamond, no question mark) | p105 |
| 🔹3 | - | RTC | CPU microprogram | Yes: handle the clock on the CPU card, no bus cycle | YES → ENTER ROUTINE TO / HANDLE RTC NO. 1 | p105; text p104 |
| 🔹4 | - | term1, bus | CPU microprogram | No: go on | NO | p105 |
| 🔹5 | - | term1, bus | CPU microprogram | Is it terminal 1, device number 300 octal? | IS THIS / ACCESS TO TERM no.1 / DEV.no. 300₈ ? | p105 |
| 🔹6 | - | term1 | CPU microprogram | Yes: handle terminal 1 on the CPU card, no bus cycle | YES → ENTER ROUTINE / TO HANDLE / TERM no. 1 | p105; text p104 |
| 🔹7 | - | bus | CPU microprogram | No: go on | NO | p105 |
| 🔹8 | - | bus | CPU microprogram | Start a transfer to the I/O interface on the NORD-100 bus (continues in Fig. III.2.3) | BUS TRANSFER / –INITIATE TRANSFER TO / I/O INTERFACE VIA / NORD–100 BUS | p105; Fig. III.2.3 p106 |

## Drawing (redrawn from the scan)

![Redrawn](./p105-fig-u1.flow.svg)

## Activity diagrams (one per path)

Sources: [rtc](./p105-fig-u1.plantuml-rtc.puml), [term1](./p105-fig-u1.plantuml-term1.puml), [bus](./p105-fig-u1.plantuml-bus.puml).

![Path rtc](./p105-fig-u1.plantuml-rtc.svg)

![Path term1](./p105-fig-u1.plantuml-term1.svg)

![Path bus](./p105-fig-u1.plantuml-bus.svg)

## What the drawings cannot show exactly like ND

- PlantUML has no 3-D slab box; its boxes are plain.

## Open and inferred points

- The first diamond has no question mark and uses a colon ('DEV. NO: 10₈'); the second ends in '?'. As printed.

## Checked

- Checked against PDF page 105 (400 dpi page, 1200 dpi crops). Marks ticked: IOXXT with arrow down; diamond 1 text, YES arrow right into the RTC slab box, NO arrow down; diamond 2 text, YES arrow right into the TERM slab box, NO arrow down; BUS TRANSFER slab box with its four lines and the dash before INITIATE.
- The bus path goes on in [Fig. III.2.3](./p106-fig-III.2.3.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

# Figure I.3.4 - DMA Transfer Completed (Disk)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 63 (printed I-3-33).
Back to the manual: [page 63](../ND-06.016.01_NORD-100_Input_Output_System.md#page-63)

How to read this page: the scan is the authority. The table says what each part is; the drawing shows the same thing, and every blue number in the drawing is a row of the table.
Views made: SVG + element table. A block picture of the state at the end of a DMA transfer with one AND gate; ND gives no order of steps and no bus timing, so no PlantUML and no WaveDrom.

## The original

![Scan of Fig. I.3.4](./p63-fig-I.3.4.scan.png)

## Element table

🔹n = element number, the same number as the blue pill in the drawing. No phases: ND names none for this figure.

| # | Element | ND text (verbatim) | What it is / connects | Mark on the scan | Source |
|---|---|---|---|---|---|
| 🔹1 | dividers | - | Two dashed vertical lines (controller in between); no column titles on this page | dashed | Fig. I.3.4 p63 |
| 🔹2 | formula | MAR END - MAR START = NO. OF WORDS | The address moved on by exactly the number of words | text with END and START as subscripts | Fig. I.3.4 p63 |
| 🔹3 | register | MEMORY ADDRESS | Memory address register | 3-D bar | Fig. I.3.4 p63 |
| 🔹4 | arrow | - | From MEMORY ADDRESS to the memory area | thin line, filled arrowhead | Fig. I.3.4 p63 |
| 🔹5 | memory | - | Memory column, torn top and bottom | wavy ends | Fig. I.3.4 p63 |
| 🔹6 | memory area | MEMORY AREA THAT HAS BEEN EXCHANGED | The buffer, now done | band in the column | Fig. I.3.4 p63 |
| 🔹7 | register | CONTROL REGISTER | Control register | 3-D bar | Fig. I.3.4 p63 |
| 🔹8 | bit | INT. EN. | Interrupt enable bit in the control register, line down to the AND gate | field set off by a dashed line, filled arrowhead at AND | Fig. I.3.4 p63 |
| 🔹9 | gate | AND | INT. EN. AND RFT | plain box | Fig. I.3.4 p63 |
| 🔹10 | register | STATUS REGISTER | Status register | 3-D bar | Fig. I.3.4 p63 |
| 🔹11 | bit | RFT | Ready for transfer bit; dot on top, line up to the AND gate | field between two dashed lines; a further field follows to its right | Fig. I.3.4 p63 |
| 🔹12 | arrow | INTERRUPT CPU TO LEVEL 11 | AND output interrupts the CPU on level 11 | line across the right divider, filled arrowhead | Fig. I.3.4 p63 |
| 🔹13 | disk | DISK | The disk | cylinder | Fig. I.3.4 p63 |
| 🔹14 | line + arrow | PHYSICAL CONDITIONS | From the disk down and right to a point under RFT | filled arrowhead pointing right | Fig. I.3.4 p63 |
| 🔹15 | register | NO. OF WORDS = ZERO | Word counter has reached zero | 3-D bar | Fig. I.3.4 p63 |
| 🔹16 | line + arrow | WCZ | From the right end of the word counter up and left to the same point | filled arrowhead pointing left | Fig. I.3.4 p63 |
| 🔹17 | legend | WCZ = WORD COUNTER ZERO / RFT = READY FOR TRANSFER | Names | text | Fig. I.3.4 p63 |
| 🔹18 | arrow | - | From the meeting point up into RFT | filled arrowhead | Fig. I.3.4 p63 |

## Drawing (redrawn from the scan)

![Fig. I.3.4 redrawn](./p63-fig-I.3.4.flow.svg)

## What the drawings cannot show exactly like ND

- No activity or timing view. SVG + element table. A block picture of the state at the end of a DMA transfer with one AND gate; ND gives no order of steps and no bus timing, so no PlantUML and no WaveDrom.
- Line thickness, shading and the hand-drawn curves are not the scan's; positions are close, not exact.

## Open and inferred points

- How PHYSICAL CONDITIONS and WCZ combine into RFT (OR, AND, or something else) is not drawn: two arrowheads simply meet. OPEN.
- What the field to the right of RFT in the status register is, is not printed.

## Checked

- Checked against PDF page 63 (rendered at 400 dpi), element by element, 2026-12-01.
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).

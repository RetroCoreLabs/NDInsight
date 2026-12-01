# ND-100 bus signals and bus cycles

What happens on the ND-100 bus (the C connector of every ND-100 card) in each kind of bus cycle:
who drives which line, in what order, and what the receiver does with it.

**Source:** Norsk Data, ND-06.016.01 "NORD-100 Input/Output System" (1980), the copy in this folder
(`ND-100-IO-ND-06.016.01_NORD-100_Input_Output_System_1980.pdf`). Chapters II (the bus), III.2
(IOX/IOXT), IV.2 (IDENT), V (DMA) and Appendix F (pin list). Every figure was read from the scanned
page image, not from the OCR text (`Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.md`),
which is wrong or invented for most figures - see [OCR errors](#ocr-errors-found).

**Page references:** "p. 108 / III-2-8" = PDF page 108, printed page III-2-8. The OCR's `## Page N`
is the PDF page N (checked on pages 87, 108, 140, 214). Printed numbers were read off the scan for
pages 87, 92-95, 108, 110, 125, 140, 141, 144, 214, 215 and 220; the others follow the same
numbering and were not each looked at (INFERRED).

**Marks:** READ = stated in the manual text or drawn in a figure. INFERRED = my own reasoning.

**How to read the diagrams:** every line on the ND-100 bus is active low (App. F, p. 213 / F-1:
logical "1" = 0 to 0.5 V, logical "0" = 2.4 to 5.0 V). In this document a name ending in `~` is the
bus line, the same thing the manual writes with a subscript 0 (BAPR₀ = `BAPR~`). **Low = asserted.
High = not asserted (idle).** The timing diagrams draw the **electrical level**, like the manual's own
figures: a line going down is the signal turning on (its "leading edge"), going up is it turning off
(its "trailing edge") - the manual defines leading/trailing edge this way on p. 220 / F-8.

Every diagram below is also described fully in words, so the text alone answers everything the
figure answers. The SVGs are a second view; the sources (`.json` WaveDrom, `.mmd` Mermaid) are in
[ND-100-BUS-CYCLES/](ND-100-BUS-CYCLES/).

---

## Contents

1. [The parts and the general shape of a bus cycle](#1-the-parts-and-the-general-shape-of-a-bus-cycle)
2. [Bus allocation and priority (BCU)](#2-bus-allocation-and-priority-bcu)
3. [Termination and the 8 us timeout](#3-termination-and-the-8-us-timeout)
4. [IOX/IOXT output cycle](#4-ioxioxt-output-cycle)
5. [IOX/IOXT input cycle](#5-ioxioxt-input-cycle)
6. [How an interface decides it is addressed](#6-how-an-interface-decides-it-is-addressed)
7. [IDENT PLxx cycle](#7-ident-plxx-cycle)
8. [The daisy chains: INIDENT/OUTIDENT and INGRANT/OUTGRANT](#8-the-daisy-chains)
9. [DMA memory read (DMA output)](#9-dma-memory-read-dma-output)
10. [DMA memory write (DMA input)](#10-dma-memory-write-dma-input)
11. [DMA controller, BCU and memory flowchart (Fig. V.5.1)](#11-dma-controller-bcu-and-memory-flowchart)
12. [Refresh and CPU memory cycles](#12-refresh-and-cpu-memory-cycles)
13. [All time values in the chapter](#13-all-time-values-in-the-chapter)
14. [Signal table](#14-signal-table)
15. [What the ND-120 Verilog shows (other source)](#15-what-the-nd-120-verilog-shows-other-source)
16. [Not stated in the manual / open](#16-not-stated-in-the-manual--open)
17. [OCR errors found](#ocr-errors-found)

---

## 1. The parts and the general shape of a bus cycle

READ, p. 85 / II-2-1, p. 87 / II-3-1, p. 97-98 / II-5-1..2:

- Three users share the bus: the **CPU**, **DMA controllers**, and **memory refresh**.
- The **Bus Control Unit (BCU)** sits on the CPU module and decides which user gets the next cycle.
  It is not involved in moving data; it only allocates and watches the time limit.
- One bus cycle moves **one word** (or does one refresh, which has no address and no data).
- Every cycle has three events: **allocation** (BCU picks a user), **transfer** (one word),
  **release** (the bus is free again).
- Because address and data share the lines BD0-23, the transfer is split into an
  **address cycle** (BD0-23 carry an address, strobed by `BAPR~`) and then a **data cycle**
  (a handshake). The address cycle always comes first.
- What the address cycle carries: a physical memory address (memory cycles), a device register
  address (IOX/IOXT), or the interrupt level 10-13 to search (IDENT).
- The data cycle: the bus user sends a "start of data cycle" signal; the accessed device ends the
  cycle with a "transfer completed" signal (`BDRY~`). Depending on direction, these two signals are
  also the **data strobes** (p. 98 / II-5-2).

![General shape of a bus cycle](ND-100-BUS-CYCLES/bus-cycle.svg)

*Figure: the four stages of every bus cycle. Drawn from Fig. II.3.1 (p. 87 / II-3-1) and
Fig. II.5.1 (p. 97 / II-5-1).*

Redrawn, with the scan, a table and the drawings: [Figure II.3.1 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p87-fig-II.3.1.md).

**Fig. II.3.1 in words (p. 87):** a single time axis, arrow to the right labelled TIME. An upward
arrow marked ALLOCATION, later an upward arrow marked RELEASE, a double arrow between them labelled
TRANSFER, and a brace under the whole span labelled ONE BUS CYCLE. No signal names.

Redrawn, with the scan, a table and the drawings: [Figure II.5.1 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p97-fig-II.5.1.md).

**Fig. II.5.1 in words (p. 97):** a strip labelled NORD-100 BUS split into "address" then "data";
under it "address cycle" then "data cycle", the whole span "one bus cycle", starting at
"allocation" and ending at "release". (The OCR turned this into a table; the content is the same.)

**Text form of the general diagram:** step 1 allocation (BCU chooses, starts its timer); step 2
address cycle (BD0-23 = address, `BAPR~` low); step 3 data cycle (handshake); step 4 release
(`BDRY~` low = transfer completed; the bus is free when `BDRY~` goes high again - p. 140 / V-4-2).

---

## 2. Bus allocation and priority (BCU)

### 2.1 The three requests (READ, p. 89-91 / II-4-1..3)

| Request | Line | Who drives it | Where it runs | Notes |
|---|---|---|---|---|
| CPU | BUSRQ | CPU microprogram | inside the CPU module only, not on the bus | Raised for instruction fetch, operand read, indirect address read, operand store (memory), programmed I/O (IOX/IOXT, IDENT), or external control registers such as the ECC register on memory cards. The microprogram also tells the CPU bus handshake logic which kind of cycle to run. |
| DMA | `BREQ~` | any DMA controller | bus line, **wired OR** (pin Cc12) | Several controllers share it. A pull-up resistor on the CPU module holds it high when nobody asks (Fig. II.4.1). |
| Refresh | RFREQ | refresh oscillator on the CPU module | inside the CPU module only | Every 15 us. Allocating the bus for refresh both lines refresh up with other bus activity and blocks memory access while it runs. |

### 2.2 Priority rules (READ, p. 92 / II-4-4)

1. A bus that is already allocated cannot be taken away.
2. A cycle longer than **8 us** is aborted.
3. Idle bus, one request: **first come, first served**.
4. RFREQ and `BREQ~` both count as "DMA requests", and RFREQ wins over `BREQ~`.
5. A DMA-class request (RFREQ or `BREQ~`) and the CPU's BUSRQ at the same time: the one that **did not
   have the previous cycle** wins ("toggled priority").

![BCU arbiter and its inputs](ND-100-BUS-CYCLES/allocation.svg)

*Figure: BCU priority arbiter and its three request inputs, with the rules. From Fig. II.4.1
(p. 92 / II-4-4) and the rule list on the same page.*

Redrawn, with the scan, a table and the drawings: [Figure II.4.1 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p92-fig-II.4.1.md).

**Fig. II.4.1 in words (p. 92):** a dashed box labelled NORD-100 CPU MODULE holds a box "NORD-100
BUS PRIORITY ALLOCATION ARBITER". Into the arbiter go: "CPU BUSRQ" from the left; "RFREQ" from below,
coming from a box "REFRESH OSCILLATOR"; and from the right a line "BREQ - DMA REQUEST" that leaves
the module onto the "NORD-100 BUS" and ends in a small circle marked WIRED OR. On that line, still
inside the CPU module, a "PULL UP RESISTOR" goes to Vcc. Nothing else.

### 2.3 The allocation examples (READ, figures on p. 93-94 / II-4-5..6)

![Allocation examples](ND-100-BUS-CYCLES/allocation-examples.svg)

*Figure: the three examples of Fig. "Example 1/2/3" (p. 93-94 / II-4-5..6, no figure number in the
manual). Not electrical levels - the manual's own simplified drawing. Hatched = waiting, box =
bus allocated to that request.*

**The key the manual gives (p. 93):** a BUSRQ line, flat (1 = "CPU does not try to allocate"),
then a hatched part (2 = "CPU tries to allocate but has to wait for another bus activity"), then an
open box (3 = "the bus is allocated to the CPU"), then flat again (4 = "CPU has finished its bus
cycle and releases the bus").

**Example 1 - "CPU requests the bus first, after previous allocation is released" (p. 93):**
1. At the mark "previous allocation released", BUSRQ starts at once with no hatching: box
   "200 - 320 ns".
2. During that CPU cycle, RFREQ and `BREQ~` both arrive. RFREQ waits only a short hatched part,
   then gets a box "320 ns".
3. `BREQ~` has a long hatched part (it waited through both the CPU and the refresh cycle), then a
   box "550 ns".
4. BUSRQ arrives again (gap marked "depends on CPU activity"), waits a hatched part during the DMA
   cycle, then gets a box "200 - 320 ns".
5. Dimension lines: RFREQ to the next RFREQ "≈ 15 us"; `BREQ~` to the next `BREQ~`
   "* 6 us (10mb disk)".

**Example 2 - "All requests appear simultaneously but CPU had the previous cycle" (p. 94):**
1. RFREQ: box "320 ns" straight away (refresh beats `BREQ~`, and the CPU had the last cycle).
2. BUSRQ: short hatched part during the refresh, then box "200-320ns" (toggled priority: the
   last cycle was DMA-class, so the CPU goes next).
3. `BREQ~`: hatched through both, then box "650 ns".
4. Dimension line: `BREQ~` to the next `BREQ~` "1.4 us (37.5 - 288 mb disk)".

**Example 3 - "CPU bus request and DMA request appear simultaneously (DMA cycle steal) but
previous cycle was for DMA (RFREQ)" (p. 94):**
1. RFREQ: a box ends at the left (the previous cycle was refresh).
2. BUSRQ: box "200-320 ns" with no wait (the CPU did not have the previous cycle).
3. `BREQ~`: hatched while the CPU runs, then box "550 ns".

INFERRED: the boxes are the length of each cycle (CPU 200-320 ns, refresh 320 ns, DMA 550 or 650 ns);
the manual does not say why the DMA box is 550 ns in two examples and 650 ns in one. Listed in
[open](#16-not-stated-in-the-manual--open).

---

## 3. Termination and the 8 us timeout

READ, p. 94 / II-4-6 and Fig. II.4.2 p. 95 / II-4-7:

- The bus is allocated and released **one cycle at a time** (one word, or one refresh).
- At allocation the BCU starts a timer. `BDRY~` ("Bus Data ReadY", transfer completed) resets it.
- A cycle over **8 us** is aborted by the timer, the bus is released, and the fault is reported to
  the CPU as an **internal interrupt on level 14**.
- For DMA, `BDRY~` is what prevents a timeout - a timeout on a DMA cycle is a memory-out-of-range
  (MOR) and shows in the PES (Parity Error Status) register as bit 14 (DMA) set and bit 15 (Fetch)
  not set (p. 143 / V-5-1).

![Bus termination flowchart](ND-100-BUS-CYCLES/termination.svg)

*Figure: NORD-100 bus termination circuitry, from Fig. II.4.2 (p. 95 / II-4-7).*

Redrawn, with the scan, a table and the drawings: [Figure II.4.2 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p95-fig-II.4.2.md).

**Fig. II.4.2 in words (p. 95).** Two sides: left, a dashed area "NORD 100 CPU"; right, a strip
"SIGNAL IN NORD-100 BUS".
- Box "REFRESH OSCILLATOR" sends RFREQ down into box "NORD-100 Bus Priority Arbiter".
- "CPU BUSRQ" enters the arbiter from the left.
- "BREQ - DMA REQUEST" comes from the bus side into the arbiter from the right.
- Arbiter output, labelled "NORD-100 bus allocated, START TIMER", goes down into box
  "BUS CYCLE TIMER 8 us".
- Into the timer from the left: "RESET TIMER*", footnote "* Reference to cache or shadow memory".
- Into the timer from the bus side: "RESET TIMER: BDRY - bus cycle completed from memory or I/O
  system".
- Timer output "TIMEOUT" goes down into box "ABORT CYCLE / RELEASE BUS".
- Then decision "MEMORY ACCESS?": YES goes to the MOR bit of the register below (note 1);
  NO goes to decision "PROGR. I/O ACCESS?": YES goes to the IOX bit (note 2); NO goes to box
  "UNPREDICTABLE NOISE?" (no further exit).
- A brace over the abort box and both decisions is labelled "HARDWARE DECODED".
- The register at the bottom: "INTERNAL INTERRUPT DETECT REGISTER (LEVEL 14)" with fields
  POW, MOR, PTY, IOX, an empty field, a break, N/A.
- Notes: "1) MOR - Memory out of range"; "2) IOX - I/O execute error. No response from accessed I/O
  device controller."

INFERRED: the "Reset timer" from a cache or shadow memory reference means that a CPU memory access
answered on the CPU module (cache hit or shadow memory) ends the timing without a `BDRY~` from the
bus. The manual only gives the footnote text.

---

## 4. IOX/IOXT output cycle

The CPU writes its A register into a device register. READ, p. 107-109 / III-2-7..9,
Fig. III.2.4 p. 108 / III-2-8.

Before the bus cycle (READ, p. 104-107 / III-2-4..7): IOX puts the device register address
(instruction bits 0-10) and IOXT puts the T register into a CPU scratch register; both then run one
common routine. Device numbers 10₈ (real-time clock) and 300₈ (terminal 1) are handled on the CPU
module and never go on the bus. The microprogram does one output and one input step in every case,
so it does not need to know the direction; the direction is settled between the CPU bus handshake
logic and the interface.

### Steps

1. The BCU grants the bus to the CPU (BUSRQ acknowledged).
2. The CPU puts the **device register address** on BD0-23 (path DEV. ADDR. -> IDB -> WDA -> BD).
   Figure label: "ADDRESS VALID".
3. The CPU pulls `BAPR~` low (address strobe). Every module on the bus latches BD0-23 on this
   **leading edge** of `BAPR~` (p. 114 / III-2-14). At this point the interfaces do not yet know if
   the address is for memory or I/O.
4. The CPU holds the address **about 50 ns** after the leading edge of `BAPR~`, then `BAPR~` goes
   high and the address cycle ends.
5. The microprogram moves A -> IDB -> WDA; the CPU drives **A on BD0-23**.
6. With A valid on BD, the CPU pulls `BIOXE~` low. Figure label: "OUTPUT DATA VALID".
   `BIOXE~` leading edge = "start compare" on every interface.
7. Every interface compares the device number part of the latched address with its own. Only the
   one that finds "device equal" acts. It decodes the register number; it is an output register, so
   it **strobes BD0-23 into that register**.
8. The interface pulls `BDRY~` low = "data accepted" (transfer completed). Figure label:
   "OUTPUT DATA IS ACCEPTED BY ACCESSED I/O INTERFACE".
9. The CPU uses the **leading edge of `BDRY~`** to strobe BD (still A) into DBR and restarts the
   microprogram. Caused by step 8 (arrow in the figure).
10. The CPU turns `BIOXE~` off (high). Caused by step 8 (arrow `BDRY~` fall -> `BIOXE~` rise).
    The A register is taken off BD at about the same time (the BD data ends just after `BIOXE~` rises
    in the figure).
11. The interface turns `BDRY~` off (high). Caused by step 10 (arrow `BIOXE~` rise -> `BDRY~` rise).
    The bus is released.
12. The microprogram moves DBR to A, so A is unchanged after an output.

**What is on BD0-23:** device register address (steps 2-4), nothing (short gap), A register
(steps 5-10), nothing after.

**Data strobes:** output data is taken by the interface after `BIOXE~` goes low (step 7); the CPU's
own copy into DBR is taken on the leading edge of `BDRY~`.

| Step | Signal | Driven by | Change | Meaning | Page / figure |
|---|---|---|---|---|---|
| 2 | BD0-23 | CPU | device register address | address valid | p. 108 Fig. III.2.4 |
| 3 | `BAPR~` | CPU | high -> low | address strobe; all modules latch BD | p. 108, p. 114 |
| 4 | `BAPR~` | CPU | low -> high | address cycle over, address held ~50 ns after the fall | p. 108 |
| 5 | BD0-23 | CPU | A register | output data | p. 108 |
| 6 | `BIOXE~` | CPU | high -> low | output data valid, start compare | p. 108, p. 114 |
| 8 | `BDRY~` | addressed interface | high -> low | data accepted | p. 108 |
| 9 | (DBR) | CPU | strobe on `BDRY~` fall | A copied back into DBR | p. 109 |
| 10 | `BIOXE~` | CPU | low -> high | answer to `BDRY~` | p. 109 |
| 11 | `BDRY~` | interface | low -> high | answer to `BIOXE~` off; bus released | p. 109 |

![IOX output timing](ND-100-BUS-CYCLES/iox-output.svg)

*Figure: IOX/IOXT output, from Fig. III.2.4 (p. 108 / III-2-8). Electrical level: high = inactive,
low = asserted. Time not to scale; the manual gives only the ~50 ns address hold.*

![IOX output sequence](ND-100-BUS-CYCLES/iox-output.mmd.svg)

*Figure: the same cycle as a sequence of messages, from Fig. III.2.4 and the text on p. 108-109.*

Redrawn, with the scan, a table and the drawings: [Figure III.2.4 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p108-fig-III.2.4.md).

**Fig. III.2.4 left half in words:** registers DBR and WDA next to the internal CPU bus IDB; WDA
drives BD 0-23, and BD feeds back into DBR. Captions: "ADDRESS CYCLE: DEV. ADDR. -> IDB -> WDA ->
BD"; "DATA CYCLE: A -> IDB -> WDA -> BD"; "DATA CYCLE COMPLETED: WDA -> DBR -> A".

---

## 5. IOX/IOXT input cycle

The CPU reads a device register into A. READ, p. 109 / III-2-9, Fig. III.2.5 p. 110 / III-2-10
(the figure is printed sideways on the page).

The address cycle and the start of the data cycle are exactly as for output, since neither the
microprogram nor the CPU handshake logic knows the direction yet.

### Steps

1. Bus granted to the CPU.
2. CPU drives the device register address on BD0-23 and pulls `BAPR~` low. Label "ADDRESS VALID".
   All interfaces latch the address on the leading edge of `BAPR~`.
3. `BAPR~` goes high (address held ~50 ns after its fall, as for output).
4. CPU drives **A on BD0-23** (the microprogram always does this), label "A-reg.".
5. CPU pulls `BIOXE~` low. (The figure names this line "IOXE₀".)
6. The interface that finds "device equal" sees the register is an **input** register and pulls
   `BINPUT~` low - "I want to drive BD". Caused by step 5.
7. The CPU closes the WDA output (stops driving A) and then pulls `BINACK~` low = "BD lines are free
   for data". Caused by step 6 (arrow `BINPUT~` fall -> `BINACK~` fall). Figure label:
   "INPUT DATA MAY BE ACCEPTED" (at the end of A on BD, where `BINACK~` falls).
8. On `BINACK~` low, the interface enables the input register onto BD0-23. Caused by step 7.
9. When the data is valid the interface pulls `BDRY~` low. Figure label "INPUT DATA VALID".
10. The CPU strobes BD into DBR on the **leading edge of `BDRY~`** and restarts the microprogram.
11. The CPU raises `BIOXE~` (caused by step 9, arrow `BDRY~` fall -> `BIOXE~` rise) and raises
    `BINACK~` (caused by step 9, arrow `BDRY~` fall -> `BINACK~` rise).
12. The interface raises `BINPUT~` (caused by `BIOXE~` rising in step 11, arrow in the figure) and
    removes the input data from BD (data ends at the same point).
13. The interface raises `BDRY~`. Bus released. For what causes it, see "What ends `BDRY~` on IOX
    input" below. Read at 900 dpi: the curve that ends with an
    arrowhead on the `BDRY~` rise leaves from the corner where `BINACK~` rises. A second, plain curve
    (no arrowhead) runs from the `BIOXE~` rise down to that same `BINACK~` corner. So the drawing
    reads "`BIOXE~` rise -> `BINACK~` rise -> `BDRY~` rise" or "`BINACK~` rise -> `BDRY~` rise",
    and in both readings the line that reaches `BDRY~` starts at the `BINACK~` rise. INFERRED best
    reading: the interface drops `BDRY~` when `BINACK~` goes high.
14. Microprogram: DBR -> A.

**What ends `BDRY~` on IOX input - evidence from a real card (other source).** Fig. III.2.5 joins
both CPU edges (`BIOXE~` rise and `BINACK~` rise) to the `BDRY~` rise, and the hardware fits that.

- **ND 3207 card, SCSI side (READ).** From ND-Schematics `src/docs/3207-readings/p22.txt`, checked on
  drawing `3207-p-22.png`:
  - `BDRY~` = 7438 1B.8 = NAND(1B.9 SPIODRY, 1B.10).
  - 1B.10 = 74LS32 1A.6 = OR(SRIOXE, SLIDENT). SRIOXE is `BIOXE~` inverted by the 74LS240 at 3B
    (3B.17 -> 3B.3), with no delay.
  - SPIODRY = 74LS14 8C.8, after an RC delay (R60 220 ohm, C3 560 pF, about 120 ns). The RC is fed
    from 74LS10 28D.12 = NAND(SLIDENT~, NAND(LADR0, SEQUAL, SRIOXE), 74LS00 26C.3).
  - 26C.3 = NAND(SINACK, SINPUT). SINACK is `BINACK~` inverted (3B.6 -> 3B.14).
  - There is no flip-flop in this path.
- **So on the 3207 both edges end it (INFERRED from the gates).** `BIOXE~` going high releases
  `BDRY~` fast, after about 3 gate delays, and also removes SINPUT. `BINACK~` going high releases it
  only after the ~120 ns RC delay. Whichever comes first wins. On IOX output only `BIOXE~` matters.
- **ND-120 CPU timing (other source, simulation; see section 15).** `BIOXE~` goes high 2 ticks
  (~51 ns) after `BDRY~` falls. `BINACK~` follows the CPU's delayed copy of `BINPUT~`, and the card
  only drops `BINPUT~` after `BIOXE~` rises. So with an ND-120 CPU, `BIOXE~` rises first and is what
  ends `BDRY~` (INFERRED).
- **Conclusion:** the figure's join of both edges matches the hardware. The card is built to release
  `BDRY~` on either edge; in practice `BIOXE~` going high ends it. The 3207 floppy side (sheet 8)
  has the same structure, but I did not check it on its drawing image.

**What is on BD0-23:** device register address (CPU), gap, A register (CPU), gap, input data
(interface), nothing.

**Data strobes:** input data is taken by the CPU on the leading edge of `BDRY~`.

| Step | Signal | Driven by | Change | Meaning | Page / figure |
|---|---|---|---|---|---|
| 2 | BD0-23, `BAPR~` | CPU | address, `BAPR~` low | address valid | p. 110 Fig. III.2.5 |
| 4 | BD0-23 | CPU | A register | (not used by the interface) | p. 110 |
| 5 | `BIOXE~` | CPU | high -> low | start compare | p. 110 |
| 6 | `BINPUT~` | addressed interface | high -> low | register is input, I will drive BD | p. 109 |
| 7 | `BINACK~` | CPU | high -> low | BD free, you may drive it | p. 109 |
| 8 | BD0-23 | interface | input data | | p. 109 |
| 9 | `BDRY~` | interface | high -> low | input data valid; CPU strobe | p. 109 |
| 11 | `BIOXE~`, `BINACK~` | CPU | low -> high | answers to `BDRY~` | p. 110 figure arrows |
| 12 | `BINPUT~`, BD | interface | high, data off | answer to `BIOXE~` off | p. 110 figure arrow |
| 13 | `BDRY~` | interface | low -> high | answer to `BINACK~` off; bus released | p. 110 figure arrow |

![IOX input timing](ND-100-BUS-CYCLES/iox-input.svg)

*Figure: IOX/IOXT input, from Fig. III.2.5 (p. 110 / III-2-10; the caption in the scan says
"Figure II.2.5", a misprint). Electrical level: high = inactive, low = asserted. Time not to scale.*

![IOX input sequence](ND-100-BUS-CYCLES/iox-input.mmd.svg)

*Figure: the same cycle as messages, from Fig. III.2.5 and p. 109.*

Redrawn, with the scan, a table and the drawings: [Figure III.2.5 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p110-fig-III.2.5.md).

**Fig. III.2.5 left half in words:** same DBR/WDA/IDB drawing as Fig. III.2.4. Captions:
"ADDRESS CYCLE: DEV. ADDR. -> IDB -> WDA -> BD"; "DATA CYCLE: A -> IDB -> WDA -> BD; ACCESSED
REGISTER IS INPUT; BD-LINES ARE FREE FOR DATA"; "DATA CYCLE COMPLETED: INPUT DATA -> DBR -> A".

---

## 6. How an interface decides it is addressed

READ, p. 111-118 / III-2-11..18.

- Every interface (PIO and DMA) has a bus control logic for IOX/IOXT that does not depend on the
  device behind it. A PIO module's logic handles up to four devices (Fig. III.2.6, p. 111).
- Address format as the hardware sees it (Fig. III.2.8, p. 115): bits 15-11 = extended device
  address (IOXT only, must be all zero for existing devices); bit 10 = "C, should be zero";
  then the device number, used to find "device equal"; the low bits = register number inside the
  device, not used for the compare. For a two-channel interface the register number is 3 bits.
- Bits 11-15 go through an "all zero" test (READ, p. 116). If OK **and** `BIOXE~` is active, the
  device number is compared with the interface's own number.
- The interface's device number comes from a **device number PROM**, addressed by a
  **thumbwheel** (READ, p. 115). Multi-device modules have one PROM, thumbwheel and comparator per
  device.
- "Device equal" enables a **3-to-8 decoder** on the register number. Its output clocks BD into an
  output register, or (together with `BINACK~` true) enables an input register onto BD (p. 116).

Redrawn, with a 23-step table, phases, activity diagrams and timing: [Figure III.2.7 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p113-fig-III.2.7.md).

**Fig. III.2.7 in words (p. 113 / III-2-13, read at 400 dpi).** Two sides. Left: a column "CPU"
with a dashed box "CPU - BUS HANDSHAKE LOGIC". Right: stacked boxes "PIO AND DMA INTERFACES", the
front one holding "IOX CONTROL LOGIC". Signal lines between the sides, top to bottom:

- A wide bus arrow marked "16" (16 lines) labelled "DEV. ADDR. ON BD" runs from CPU box
  "IOX/IOX DEVICE REGISTER ADDRESS" to interface box "DEV. REG. ADDR. BUFFER".
- "BAPR": from CPU box "ADDRESS VALID ON BD" to the "DEV. REG. ADDR. BUFFER" (the latch strobe).
- CPU box "ADDRESS VALID ON BD" leads down to CPU box "- DATA VALID ON BD / - START COMPARE".
- "BIOXE": from that CPU box to the interface decision "DEVICE EQUAL?".
- Interface flow: the buffer leads (dashed arrow) to dashed box "WAIT FOR BIOXE", then to decision
  "DEVICE EQUAL?". NO -> box "DO NOTHING". "YES - START IOX CYCLE" -> box "DECODE/SELECT DEVICE
  REGISTER" -> decision "INPUT REGISTER ?".
- "INPUT REGISTER ?" YES: line "BINPUT" back to the CPU box "BINPUT ACKNOW-LEDGE", and also down to
  dashed box "WAIT FOR BINACK".
- "BINACK": from CPU box "BINPUT ACKNOWLEDGE" to interface box "INPUT REG. TO BD" (below "WAIT FOR
  BINACK"). Under it "DATA VALID", which joins the "BDRY." line.
- "INPUT REGISTER ?" NO -> box "BD TO OUTPUT REG." -> "DATA ACCEPTED", which joins the same
  "BDRY." line.
- "BDRY.": from the interface back to CPU box "TRANSFER COMPLETED - RELEASE BUS".
- Dashed lines from "INPUT REG. TO BD" to box "SELECTED INPUT REG." and from "BD TO OUTPUT REG." to
  box "SELECTED OUTPUT REG" (the select/clock signals).
- Bottom: a wide bus marked "16" labelled "DATA ON BD" joins the CPU's "A - REGISTER" with "SELECTED
  INPUT REG." (arrow onto the bus) and "SELECTED OUTPUT REG" (arrow from the bus).

Redrawn, with the scan, a table and the drawings: [Figure III.2.9 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p117-fig-III.2.9.md).

**Fig. III.2.9 in words (p. 117 / III-2-17, single-device interface, DMA controllers; 400 dpi).**
- Top: the hatched "NORD-100 BUS" carrying "DEV. REG. ADDR.", with taps to interfaces "#1", "#2",
  "#3". Everything below is "IN INTERFACE #1".
- "ADDRESS / DATA TRANCEIVER" (sic) connects the bus to the "INTERNAL DEVICE ADDRESS/DATA BUS".
- Bits "11-15" branch off to box "ALL ZERO DETECT", whose output feeds the "OK" field.
- Bits "10 ... 0" go into a register "DEVICE REG. ADDRESS" with fields "OK", "DEVICE NUMBER",
  "REG. NO.". "BAPR." clocks it from the right. An "OK" output leaves downward.
- "REG. NO." -> box "REGISTER NUMBER DECODER", with several outputs "CLOCK/ENABLE SIGNAL TO SELECTED
  REGISTER".
- "DEVICE NUMBER" -> labelled "IOX DEV. NO." -> box "COMPARE FOR EQUAL DEVICE NUMBER".
- Box "THUMBWH. FOR DEV. NO. SELECTION" -> "PROM ADDR." -> box "DEVICE NUMBER PROM" ->
  "INTERF. DEV.NO." -> the compare box.
- An AND gate takes "OK" and "BIOXE" and gives "ENABLE COMPARE" into the compare box.
- The compare output "DEVICE EQUAL - ENABLE DECODING OF REG. NO." goes out to the right and back up
  into the register number decoder.

Redrawn, with the scan, a table and the drawings: [Figure III.2.10 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p118-fig-III.2.10.md).

**Fig. III.2.10 in words (p. 118 / III-2-18, multi-device interface, PIO; printed sideways; 400 dpi).**
The same parts as Fig. III.2.9, inside a dashed area, with these differences:
- the bus is drawn as "NORD-100 BUS BD0-23";
- the transceiver has "ENABLE IN" and "ENABLE OUT" controls, and "DATA TO/FROM DEVICE REGISTERS" on
  an "INTERNAL DEVICE BUS";
- the latch is drawn "OK | DEV. NO. | REG. NO.", bits 10..0, clocked by "BAPR" at pin circle "Ca.20";
- the AND gate's inputs are "OK" and "BIOXE" at pin circle "Cc19";
- the compare output is "DEVICE EQUAL - START I/O CYCLE ON EQUAL DEVICE";
- a dashed box marks "DEVICE INDEPENDENT PART", and a dashed box "DEVICE IDEPENDENT (sic) PART A, B,
  C or D" holds the "REGISTER NO. DECODER" with "CLOCK/ENABLE SIGNALS TO SELECTED REGISTER".

The pin circles agree with the App. F table: `BAPR~` = a20, `BIOXE~` = c19.

---

## 7. IDENT PLxx cycle

The CPU asks "which interface is interrupting on level 10, 11, 12 or 13?" and gets that interface's
ident code into A. READ, p. 119-130 / IV-1-1..IV-2-10, Fig. IV.2.3 p. 125 / IV-2-5.

Before the bus cycle: IDENT is privileged like IOX. Terminal 1 (device 300₈, levels 10/12) and the
real-time clock (level 13) are on the CPU module, so the microprogram first checks for those
(Fig. IV.2.1, p. 122). Otherwise it raises BUSRQ, tells the handshake logic "IDENT cycle", and puts
PLxx on IDB (p. 124 / IV-2-4).

Redrawn, with the scan, a table and the drawings: [Figure IV.2.1 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p122-fig-IV.2.1.md).

**Fig. IV.2.1 in words (p. 122 / IV-2-2, 400 dpi).**
1. Entry "IDENT PLXX" -> box "PLACE PLXX OF IDENT IN A CPU SCHRATCH (sic) REGISTER".
2. Decision "PL 13 ?". YES -> decision "CPU RTC ?": YES -> box "HANDLE CPU RTC"; NO -> right-hand
   return line.
3. "PL 13 ?" NO -> decision "PL 12 ?". YES -> decision "TERM NO. 1. ?": YES -> box "HANDLE TERM NO 1";
   NO -> right-hand line.
4. "PL 12 ?" NO -> decision "PL 10 ?". YES -> decision "TERM NO. 1": YES -> box "HANDLE TERM NO. 1";
   NO -> right-hand line.
5. "PL 10 ?" NO and the right-hand line join, then go to box "IDX - INITIATE SEARCH FOR INTERRUPT IN
   NORD-100 BUS".

So level 11 always goes to the bus. "IDX" is the name of the bus-search micro routine (it is also the
entry label of Fig. IV.2.2).

Redrawn, with the scan, a table and the drawings: [Figure IV.2.2 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p123-fig-IV.2.2.md).

**Fig. IV.2.2 in words (p. 123 / IV-2-3, 400 dpi).** Left: the microprogram. Right: box "BUS
CONTROL UNIT - BCU" and a tall box for the CPU bus handshake logic. Right edge: the bus signals.
1. Entry "IDX" -> box "REQUEST ALLOCATION OF NORD-100 BUS", with line "BUSRQ" to the BCU box. The BCU
   box leads down to "START CYCLE" in the handshake box.
2. -> box "- INFORM CPU BUS CONTROL LOGIC - PASS PLXX INFORM. TO IDB". Four arrows labelled "IDENT
   PLXX CYCLE IN PROGRESS" go to the handshake box.
3. Handshake box, first part "ADDRESS CYCLE": output "BAPR." to the bus. Next part "- ADDRESS CYCLE
   COMPLETED" sends "RELEASE WAIT" back to the microprogram.
4. Microprogram decision "IS ADDRESS CYCLE FINISHED": NO -> box "WAIT"; yes (down) -> box
   "A - REGISTER TO IDB".
5. Handshake box part "DATA CYCLE": output "BOUTIDENT" to the bus. It then shows "- WAIT FOR BDRV."
   (sic, BDRY in the original), then "- BDRY. RECEIVED i.e. IDENT CODE FROM INTERRUPTING DEVICE IS
   VALID ON BD", then "- BD -> DBR". Input "BDRY" comes from the bus. "RELEASE WAIT" goes back to the
   microprogram.
6. Microprogram decision "DATA CYCLE COMPLETED": NO -> box "WAIT"; YES -> box "CONTENT OF DBR TO
   A-REG." -> next instruction.
7. Below the flowchart: "ADDR. CYCLE: PLXX ->" and "DATA CYCLE: IDENTCODE <-" on "IDB 0-15", through
   WDA to "BD 0-23", with BD feeding DBR and DBR back to IDB.

READ from Fig. IV.2.2: the CPU sends **BOUTIDENT** as its data-cycle signal. It does not use
`BIOXE~`.

### Steps (Fig. IV.2.3)

0. Before the cycle: one or more interfaces hold their interrupt line `BINTxx~` low (wired OR).
1. Bus granted to the CPU.
2. CPU puts **PLxx** (the level; App. F says address bits 0-5 give the BINT number, p. 217) on
   BD0-23 (PLxx -> IDB -> WDA -> BD). Figure label "PLXX VALID".
3. CPU pulls `BAPR~` low. Every I/O module latches BD (PLxx) on this leading edge **and freezes its
   interrupt status**. A module with an interrupt on that level, set at `BAPR~` time, sets its
   "flag" (STOPIDENT). Only interrupts present before the last leading edge of `BAPR~` count
   (p. 129, p. 217).
4. `BAPR~` goes high.
5. From the leading edge of `BAPR~`, the CPU gives the interfaces **about 100 ns** to settle
   (p. 129 / IV-2-9).
6. The CPU starts the search: its OUTIDENT drives the first slot's `INIDENT~` low. Each module
   without the flag passes it on to `OUTIDENT~` "with the smallest possible delay".
7. The search signal reaches a module with the flag set: its `BINIDENT~` goes low. Figure label
   "INTERFACE ON SAME LEVEL IS FOUND". Its `BOUTIDENT~` stays high (STOPIDENT holds it high), so the
   chain stops there. READ at 900 dpi: a dashed arrow comes up from the mark "INTERFACE ON SAME LEVEL
   IS FOUND" (the `BINIDENT~` fall) to `BINTxx~`. At that point `BINTxx~` is drawn rising to high as
   a solid line, while a dashed line carries on at the low level. INFERRED: this card lets go of its
   interrupt line when it is found, and the dashed line stands for other cards that may still hold
   the wired-OR line low. The text on p. 124-130 does not say this in words.
8. That module puts its **IDENT CODE** on BD0-23. The code comes from its device number PROM, with
   the internal IDENT signal used as the lowest PROM address bit (p. 130 / IV-2-10).
9. After a set-up time the module pulls `BDRY~` low. Figure label "IDENT CODE VALID ON BD".
10. The CPU strobes BD into DBR on the leading edge of `BDRY~` (BD -> DBR -> IDB -> A).
11. `BINIDENT~` goes high (caused by step 9, arrow `BDRY~` fall -> `BINIDENT~` rise).
12. `BDRY~` goes high (caused by step 11, arrow `BINIDENT~` rise -> `BDRY~` rise). The ident code
    ends on BD at the same time. Bus released.

**What is on BD0-23:** PLxx (CPU), gap, ident code (interrupting interface), nothing.

**Data strobe:** the ident code is taken on the leading edge of `BDRY~`.

| Step | Signal | Driven by | Change | Meaning | Page / figure |
|---|---|---|---|---|---|
| 0 | `BINTxx~` | interfaces (wired OR) | low | interrupt waiting on that level | p. 125 Fig. IV.2.3 |
| 2-3 | BD0-23, `BAPR~` | CPU | PLxx, `BAPR~` low | level to search; modules latch and freeze status | p. 124, p. 129 |
| 5 | - | - | ~100 ns | settle time before the search | p. 129 |
| 6-7 | `INIDENT~` / `OUTIDENT~` | CPU, then each module in turn | low passes down the chain | search | p. 126 |
| 7 | `BOUTIDENT~` | flagged module | stays high | chain stopped | p. 125, p. 130 |
| 8 | BD0-23 | flagged module | ident code | | p. 130 |
| 9 | `BDRY~` | flagged module | high -> low | ident code valid | p. 125 |
| 11 | `BINIDENT~` | CPU (chain) | low -> high | answer to `BDRY~` | p. 125 figure arrow |
| 12 | `BDRY~` | module | low -> high | bus released | p. 125 figure arrow |

![IDENT timing](ND-100-BUS-CYCLES/ident.svg)

*Figure: IDENT PLxx interrupt search, from Fig. IV.2.3 (p. 125 / IV-2-5, printed sideways). Seen
from the module that stops the search. Electrical level: high = inactive, low = asserted. Time not
to scale.*

![IDENT sequence](ND-100-BUS-CYCLES/ident.mmd.svg)

*Figure: the same cycle as messages with one passing and one stopping module, from Fig. IV.2.3,
Fig. IV.2.4 and p. 126-130.*

Redrawn, with the scan, a table and the drawings: [Figure IV.2.3 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p125-fig-IV.2.3.md).

**Fig. IV.2.3 left half in words:** a PID register (bits 0-5 shown) with bits 0-3 fed by wired-OR
lines with a pull-up to Vcc (the BINT lines); DBR and WDA on IDB 0-15 and BD 0-23. Captions:
"ADDRESS CYCLE: PLXX -> IDB -> WDA -> BD"; "DATA CYCLE/SEARCH CYCLE"; "AT THE RECEPTION OF
BDRY₀: BD -> DBR -> IDB -> A".

**How the module logic works (READ, p. 129-130, Fig. IV.2.6 p. 131 and IV.2.7 p. 132):**
STOPIDENT = "interrupt on the specified level" AND "interrupt status latched at `BAPR~`". STOPIDENT
holds `BOUTIDENT~` high. `BINIDENT~` AND STOPIDENT = internal IDENT. IDENT selects the ident-code
location of the PROM and puts it on BD, followed by `BDRY~`. On a multi-device PIO module a priority
circuit picks one of up to four devices with an interrupt on that level.

Redrawn, with the scan, a table and the drawings: [Figure IV.2.6 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p131-fig-IV.2.6.md).

**Fig. IV.2.6 in words (p. 131 / IV-2-11, single-device controller (DMA), 400 dpi).**
- Top: the hatched "NORD-100 BUS" carrying "PLXX", with taps to "IN INTERFACE #1", "#2", "#N".
- "ADDRESS/DATA TRANCEIVER" (sic) connects to the "INTERNAL DEVICE ADDRESS/DATA BUS".
- Bits "11-15" -> box "ALL ZERO" -> the "OK" field.
- Register "DEVICE ADDRESS | BUFFER" (bits 10..5..0); its lower part, bits 0-5, is "PLXX". "BAPR."
  clocks it. "DEVICE INTERRUPT STATUS" also enters this register, so it is latched by the same
  `BAPR~`.
- The latched interrupt status and "INTERRUPT ON LEVEL" (from box "INTERRUPT ON LEVEL CHECK") go into
  an AND gate, whose output is "STOP IDENT".
- "0-5 (PLXX)" -> box "INTERRUPT ON LEVEL CHECK".
- The address buffer also goes "TO IOX DEVICE IDENTIFICATION LOGIC" (the same latch serves IOX).
- "THUMB-WHEEL ADDR." and "IDENT" are the address inputs of box "DEVICE NUMBER PROM". Its output goes
  to the IOX compare and to a "BUFFER" enabled by IDENT. Note: "IDENT CODE OUTPUT FROM DEV. NO. PROM;
  PROM ADDR. = TH. WHEEL + IDENT". The buffer output goes back onto the internal bus to BD.
- Pin circle "Ca.22" "BINIDENT" -> an "INVERT" gate -> "BINIDENT" (active-high copy) -> AND with
  "STOPIDENT" -> "IDENT".
- Pin "Ca.22" (not inverted) and "STOPIDENT" -> OR gate -> pin circle "Cc22" "BOUTIDENT".
  INFERRED from the gates: with STOPIDENT high, `BOUTIDENT~` is forced high and the chain stops;
  with STOPIDENT low, the pin level of `BINIDENT~` passes straight through to `BOUTIDENT~`.

Redrawn, with the scan, a table and the drawings: [Figure IV.2.7 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p132-fig-IV.2.7.md).

**Fig. IV.2.7 in words (p. 132 / IV-2-12, multi-device controller (PIO), printed sideways, 400 dpi).**
- Columns for "DEVICE A", "DEVICE B", "DEVICE C, D", each with its own "INTERRUPT ON LEVEL CHECK" box
  fed from the PLxx bits. These give "A INT ON LEVEL" and "B INT. ON LEVEL" (C and D are dashed).
- "INTERRUPT STATUS ON DEVICE A" (and B, C, D, dashed) is latched with "BAPR" into fields "INT A",
  "INT B", "INT C", "INT D". These sit next to "PLXX" (bits 0-5) and "OK" (bit 10 side) in the
  address register, which connects "TO/FROM NORD-100 BUS".
- Each "INT x" AND "x INT ON LEVEL" (AND gates for A, B; dashed for C, D) -> inputs A, B, C, D of box
  "DEVICE INTERRUPT PRIORITY ENCODER". Its outputs are "LINE SPES. DEVICE TO ANSWER" and "STOPIDENT
  IF ANY INPUT IS ACTIVE".
- Box "INT. ON LEVEL ?" takes "STOPIDENT" and pin circle "Ca.22" "BINIDENT". It gives "IDENT" and
  drives pin circle "Cc22" "BOUTIDENT".
- Boxes "DEV. NO. PROM A" and "DEV. NO. PROM B", each with a "BUFF" onto the bus. The dashed line
  continues for C and D.

---

## 8. The daisy chains

READ, p. 126-127 (Fig. IV.2.4) and p. 137 (Fig. V.3.1), App. F p. 216-217.

![Daisy chain](ND-100-BUS-CYCLES/grant-chain.svg)

*Figure: how INIDENT/OUTIDENT and INGRANT/OUTGRANT pass from slot to slot. From Fig. IV.2.4
(p. 127 / IV-2-7) and Fig. V.3.1 (p. 137 / V-3-1).*

- A chain signal is **not** a shared bus line. It goes from slot n to slot n+1 through the card in
  slot n: it enters as IN... (pin Ca22 INIDENT, Ca23 INGRANT) and leaves as OUT... (pin Cc22
  OUTIDENT, Cc23 OUTGRANT), which is wired to IN... of the next slot.
- The chain starts at the CPU (the "controlling unit") as its OUTIDENT / OUTGRANT.
- Each card either **passes** the signal on (no request / no flag) or **stops** it and takes the
  cycle.
- The manual's three notes (both figures): (1) **empty slots break the chain**; (2) the card **nearest
  the CPU has highest priority**; (3) a card that does not use the chain must **strap IN to OUT**.
- INIDENT/OUTIDENT: used by IDENT (section 7). The test condition is frozen on the leading edge of
  `BAPR~`.
- INGRANT/OUTGRANT: used by DMA (sections 9-10). The test condition (the DMA request) is frozen on
  the leading edge of `BMEM~`: a controller that had `BREQ~` set before the last leading edge of
  `BMEM~` may take the cycle; otherwise it passes INGRANT on (p. 140, p. 217).
- INCONTR/OUTCONTR (with BCRQ) is a third chain for "future extensions" (p. 215-217), not used in
  any cycle in this manual.

Redrawn, with the scan, a table and the drawings: [Figure IV.2.4 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p127-fig-IV.2.4.md).

**Fig. IV.2.4 in words (p. 127 / IV-2-7, printed sideways, 400 dpi).** A dashed bus line
"NORD-100 BUS" with cards along it, in slot order from the CPU:
1. "CPU": pin circle "Ca 22" labelled "BOUT IDENT". An arrow goes out onto the bus line.
2. "MMS & CACHE": "Ca 22" "BINIDENT" -> arrow straight to "Cc 22" "BOUTIDENT" (strapped through).
3. "I/O INTERFACE": "Ca 22" -> box "INT. ON LEVEL". NO -> "Cc 22" (passed on). YES -> box "RETURN ID
   CODE".
4. A dashed loop on the bus line (an empty slot position), then a dashed line across.
5. "MEMORY MODULE(S)" (stacked): "Ca 22" "BINIDENT" -> "Cc 22" "BOUTIDENT" (strapped through).

Each card's Cc22 goes back onto the bus line, which carries it to the next card's Ca22. Notes 1-3 as
listed above.

Redrawn, with the scan, a table and the drawings: [Figure V.3.1 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p137-fig-V.3.1.md).

**Fig. V.3.1 in words (p. 137 / V-3-1, 400 dpi).** The same layout on pin row 23:
1. "CPU": pin circle "Cc23" "OUTGRANT" up onto the "NORD-100 BUS" line.
2. "MMS & CACHE": "Ca23" "INGRANT" -> arrow to "Cc23" "OUTGRANT" (strapped through).
3. "DMA INTERFACE": "Ca23" -> box "DMA REQUEST". "NO" -> "Cc23" (passed on). "YES" -> box "START DMA
   TRANS.".
4. A dashed loop on the bus (an empty slot), then a dashed line across.
5. "MEMORY MODULES" (stacked): "Ca23" "INGRANT" -> "Cc23" "OUTGRANT".

Notes 1-3 as above.

READ: Fig. IV.2.4 labels the CPU's output "Ca 22" (checked at 900 dpi), while Fig. V.3.1 puts the
CPU's output on Cc23. Every other card, the App. F table, the ND-120 Verilog and the ND-Schematics
bus list all put OUT on row c, so the CPU's OUTIDENT is on c22. The "Ca 22" is most likely a
drawing error - see item 11 of [the open list](#16-not-stated-in-the-manual--open).

---

## 9. DMA memory read (DMA output)

The DMA controller reads one word from memory (to send to its device). READ, p. 139-140 /
V-4-1..2, Fig. V.4.1 p. 140 / V-4-2.

Two parts: allocation (handshake with the BCU) and an ordinary memory reference (handshake with
memory; the BCU only watches the time limit).

### Steps

1. A controller that needs data pulls `BREQ~` low (wired OR; label "WIRED OR").
2. When the request is granted, the BCU pulls `BMEM~` low. This enables memory and **freezes the DMA
   request status** in all controllers. Figure label "DMA REQ. STATUS IS FROZEN". The leading edge
   of `BMEM~` is the last chance for a request to join this search.
3. About 100 ns after allocation (Fig. V.5.1, p. 144) the BCU starts the search: `INGRANT~` goes
   low at the first slot and passes down. Figure label "DMA TRANSFER MAY START ON GRANTED
   CONTROLLER" at the `INGRANT~` fall. The granted controller's `OUTGRANT~` stays high.
4. The granted controller lets go of `BREQ~` (it goes high in the figure; a dashed line stays low
   for other controllers that still ask).
5. It drives the **memory address** on BD0-23, then pulls `BAPR~` low, then raises it.
   `BINPUT~` stays **high** = read.
6. It removes the address ("without feedback from memory") and pulls `BDAP~` low = "BD lines are
   free for data from memory" (figure label).
7. Memory drives the data on BD0-23 (the start of the data field is hatched = not yet valid) and
   pulls `BDRY~` low. Figure label "DATA FROM MEMORY IS VALID ON BD".
8. The controller strobes BD into its data buffer on the leading edge of `BDRY~`.
9. Caused by step 7 (arrows from the `BDRY~` fall): `BMEM~` goes high, `INGRANT~` goes high, and the
   controller raises `BDAP~`. Figure label at the `BDAP~` rise: "DATA FROM MEMORY IS ACCEPTED".
10. Memory raises `BDRY~` (caused by step 9, arrow `BDAP~` rise -> `BDRY~` rise) and removes the data.
11. In the BCU, `BDRY~` means transfer completed; the next cycle may start on the **trailing edge
    of `BDRY~`** (p. 140).

**What is on BD0-23:** memory address (controller), gap, data from memory (memory; first part
hatched = not yet valid), nothing.

**Data strobes:** `BDAP~` low lets memory drive BD; the controller takes the data on the leading edge
of `BDRY~`.

| Step | Signal | Driven by | Change | Meaning | Page / figure |
|---|---|---|---|---|---|
| 1 | `BREQ~` | DMA controller(s), wired OR | high -> low | DMA request | p. 140 Fig. V.4.1 |
| 2 | `BMEM~` | BCU | high -> low | memory cycle; request status frozen | p. 140 |
| 3 | `INGRANT~` | BCU via chain | high -> low | grant search | p. 140, p. 144 |
| 3 | `OUTGRANT~` | granted controller | stays high | chain stopped | p. 140 |
| 5 | BD0-23, `BAPR~` | controller | address, `BAPR~` pulse | address cycle | p. 140 |
| 5 | `BINPUT~` | controller | stays high | read | p. 140 |
| 6 | `BDAP~` | controller | high -> low | BD free for memory data | p. 140 |
| 7 | `BDRY~` | memory | high -> low | data valid; controller strobe | p. 140 |
| 9 | `BMEM~`, `INGRANT~` | BCU | low -> high | grant ends (caused by `BDRY~`) | p. 140 figure arrows, p. 141 |
| 9 | `BDAP~` | controller | low -> high | data accepted | p. 140 |
| 10 | `BDRY~` | memory | low -> high | bus cycle ends | p. 140 |

![DMA read timing](ND-100-BUS-CYCLES/dma-memory-read.svg)

*Figure: DMA output (memory read), from Fig. V.4.1 (p. 140 / V-4-2). The manual brackets
`BREQ~`..`OUTGRANT~` as "ALLOCATION PROCEDURE" and BD..`BDRY~` as "MEMORY REFERENCE". Electrical
level: high = inactive, low = asserted. Time not to scale.*

![DMA sequence](ND-100-BUS-CYCLES/dma.svg)

*Figure: DMA read and write as messages, from Fig. V.4.1, V.4.2 and V.5.1 (p. 140, 141, 144).*

---

## 10. DMA memory write (DMA input)

The controller writes one word into memory. READ, p. 141 / V-4-3, Fig. V.4.2.

Allocation and address cycle are as in section 9 (steps 1-5). Differences:

1. `BINPUT~` goes **low** at about the start of the address = write. (The manual: "BINPUT true
   informs the memory system that the started memory cycle is a write operation.")
2. After the address cycle the controller drives the **data** on BD0-23 and pulls `BDAP~` low.
   Figure label "BD LINES CONTAINS VALID DATA TO MEMORY".
3. Memory strobes the data into its data buffer using `BDAP~`, then pulls `BDRY~` low. Figure label
   "DATA ACCEPTED".
4. Caused by step 3 (arrows from the `BDRY~` fall): `BMEM~` and `INGRANT~` go high, and the
   controller raises `BDAP~`. "The leading edge of BDRY₀ terminates the grant mechanism."
5. `BINPUT~`, READ at 900 dpi. The low line has hatching drawn **above** it. The hatching starts
   about where the address ends and DATA TO MEMORY begins on BD, before `BDAP~` falls. It ends where
   `BINPUT~` rises, a short way after the `BDRY~` fall ("DATA ACCEPTED" mark). No arrow points to
   the `BINPUT~` rise. INFERRED: the hatching means the line may already be back high anywhere in
   that span, and it is high at the latest just after `BDRY~` falls. The manual's text (p. 141) and
   App. F (F-2, F-8) say nothing about hatching on a control line. F-8 defines only the hatched
   "no information" parts of BD.
6. Memory raises `BDRY~` (caused by step 4, arrow `BDAP~` rise -> `BDRY~` rise). "The trailing edge
   of BDRY₀ terminates the bus cycle." The data ends on BD about when `BDAP~` rises.

**What is on BD0-23:** memory address (controller), then data to memory (controller), nothing.

**Data strobes:** memory takes the data with `BDAP~`; `BDRY~` low = accepted.

| Step | Signal | Driven by | Change | Meaning | Page / figure |
|---|---|---|---|---|---|
| 1 | `BINPUT~` | controller | high -> low | write | p. 141 Fig. V.4.2 |
| 2 | BD0-23 | controller | data | data to memory | p. 141 |
| 2 | `BDAP~` | controller | high -> low | data valid (strobe for memory) | p. 141 |
| 3 | `BDRY~` | memory | high -> low | data accepted | p. 141 |
| 4 | `BMEM~`, `INGRANT~` | BCU | low -> high | grant ends | p. 141 |
| 4 | `BDAP~` | controller | low -> high | answer to `BDRY~` | p. 141 figure arrow |
| 5 | `BINPUT~` | controller | -> high, inside hatched window | direction released | p. 141 figure |
| 6 | `BDRY~` | memory | low -> high | bus cycle ends | p. 141 |

![DMA write timing](ND-100-BUS-CYCLES/dma-memory-write.svg)

*Figure: DMA input (memory write), from Fig. V.4.2 (p. 141 / V-4-3). Electrical level: high =
inactive, low = asserted. The grey `BINPUT~` part stands for the manual's hatched window. Time not
to scale.*

---

## 11. DMA controller, BCU and memory flowchart

Redrawn, with the scan, a table and the drawings: [Figure V.5.1 page](../../../Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.figures/p144-fig-V.5.1.md).

**Fig. V.5.1 in words (p. 144 / V-5-2, printed sideways).** Three areas: "DMA CONTROLLERS" (top),
"IN CPU MODULE" (bottom left), "IN MEMORY MODULE" (bottom right). Bus lines run between them:
BREQ, BMEM, INGRANT/OUTGRANT, BINPUT, BAPR, BDAP, BDRY and BD 0-23.

DMA controller side:
- Inputs "SELECT READ/WRITE", "DATA NEEDED FROM MEMORY", "DATA AVAILABLE TO MEMORY" go into a
  selector whose output drives **BREQ** to the CPU module and sets box "DMA REQUEST STATUS".
- **BMEM** from the CPU module clocks "DMA REQUEST STATUS" (the freeze).
- Dashed box "WAIT FOR INGRANT", then decision "DMA REQ. AT BMEM?" (fed by **INGRANT**):
  NO -> box "CONNECT INGRANT TO OUTGRANT"; YES - START DMA TRANSFER -> box "MEMORY ADDR. TO BD"
  (with "TRANSF. DIRECTION" = **BINPUT** to memory) -> box "ADDRESS VALID" (**BAPR** to memory) ->
  decision "BINPUT?": YES -> box "DATA TO BD" -> "DATA VALID ON BD" (**BDAP** to memory) -> box
  "REMOVE DATA FROM BD", triggered by **BDRY**; NO -> "BD FREE FOR DATA" (**BDAP** to memory) ->
  box "STROBE DATA TO INTERF.", triggered by **BDRY**.
- Registers on BD: "DATA OUT", "DATA IN", "MEM. ADDRESS".

CPU module side:
- **BREQ** enters box "PRIORITY ARBITER" -> "DMA ALLOCATED" -> box "START CYCLE TIMER" (reset by
  "BDRY RESET TIMER") and **BMEM** out; and -> "DELAY ≈ 100 ns" -> box "START SEARCH" ->
  INGRANT/OUTGRANT into the chain.
- **BDRY** also goes "TO CPU - TRANSFER COMPLETED".

Memory module side:
- **BMEM**, **BINPUT**, **BAPR** enter box "START MEMORY CYCLE" -> decision "BINPUT?":
  NO (read) -> dashed "WAIT BDAP" -> box "ENABLE DATA TO BD" -> "DATA VALID" (**BDRY** out);
  YES (write) -> dashed "WAIT BDAP" -> box "STROBE DATA TO MEM" (clocked by **BDAP**) ->
  "DATA ACCEPTED" (**BDRY** out).
- Boxes "ADDRESS LOGIC" and "DATA ARRAY" on BD 0-23.

READ (p. 143 / V-5-1): the BCU is not involved in the memory reference; the only answer from memory
is `BDRY~`.

The Mermaid view of this flow is the DMA sequence diagram in section 9.

---

## 12. Refresh and CPU memory cycles

- **Refresh** (READ, p. 87, 91, 92): requested every 15 us by RFREQ inside the CPU module; one bus
  cycle "without address and data"; highest priority among requests; 320 ns long in the examples
  on p. 93-94. The manual does **not** say which bus lines move during a refresh cycle (see open
  list).
- **CPU memory cycles** (READ, p. 90): instruction fetch, operand read/store, indirect address read
  all use BUSRQ and the bus. 200-320 ns long in the examples. The manual does **not** draw a timing
  diagram for a CPU memory cycle; INFERRED from p. 139 ("an ordinary memory reference cycle") that
  the memory side is the same as in sections 9-10, but the CPU-side signals (who drives `BMEM~`,
  `BDAP~`) are not stated (open list).

---

## 13. All time values in the chapter

| Value | What it measures | Page / figure | Mark |
|---|---|---|---|
| about 50 ns | CPU holds the IOX address on BD after the leading edge of `BAPR~` | p. 108 / III-2-8 | READ |
| about 100 ns | from the leading edge of `BAPR~`, time the interfaces get to freeze status and set the IDENT flag before the search | p. 129 / IV-2-9 | READ |
| ≈ 100 ns | BCU delay from "DMA allocated" to "start search" (INGRANT) | Fig. V.5.1 p. 144 / V-5-2 | READ |
| 8 us | longest allowed bus cycle; BCU timer aborts, level 14 interrupt | p. 92 / II-4-4, p. 94 / II-4-6, Fig. II.4.2 p. 95 | READ |
| 15 us (≈ 15 us) | refresh request period | p. 91 / II-4-3, Fig. Example 1 p. 93 | READ |
| 200-320 ns | CPU bus cycle length in the examples | p. 93-94 | READ |
| 320 ns | refresh cycle length in the examples | p. 93-94 | READ |
| 550 ns | DMA cycle length (examples 1 and 3) | p. 93-94 | READ |
| 650 ns | DMA cycle length (example 2) | p. 94 | READ |
| * 6 us (10mb disk) | time between DMA requests from a 10 Mbyte disk | p. 93 | READ (the "*" has no footnote on the page) |
| 1.4 us (37.5 - 288 mb disk) | time between DMA requests from 37.5-288 Mbyte disks | p. 94 | READ |
| 0.8 mA | maximum load per slot | p. 213 / F-1 | READ |

---

## 14. Signal table

Pins and source/used codes from the NORD-100 Backplane Table, Fig. on p. 214 / F-2 (read from the
scan). Codes: C = CPU or bus receiver, M = memory, I = I/O interface, P = power, E = future
extensions only, X = bus expander. Meanings from App. F p. 215-218 and the chapters above. All logic
lines active low (p. 213, p. 214). "Wired OR" is as the manual says in App. F.

| Name | Pin | Source | Used | Driven by (chapters) | Meaning |
|---|---|---|---|---|---|
| BD0-BD23 | a3-a10, b3-b10, c3-c10 (BD0 c3, BD1 a3, BD16 b3 ...) | CMI | CMI | bus user (address), sender (data) | multiplexed address/data; bit 0 least significant |
| `BAPR~` | a20 | CI | MI | CPU or granted DMA controller | Bus Address PResent: address strobe. Wired OR |
| `BIOXE~` | c19 | C | I | CPU | I/O enable: start of IOX data cycle, start compare. "Generated by controlling unit" |
| `BINPUT~` | a18 | CI | CM | IOX: addressed interface. DMA: granted controller | unit that will send data / write direction. Interfaces must wait for `BINACK~`. Wired OR |
| `BINACK~` | b19 | C | I | CPU | Bus INput ACKnowledge: BD free, interface may enable data |
| `BDRY~` | a19 | MI | CI | answering device (memory or interface) | Bus Data ReadY: data ready or accepted; ends the cycle; resets the BCU timer. Wired OR |
| `BDAP~` | c18 | CI | MI | granted DMA controller | Bus DAta Present: DMA/memory data phase (read: BD free; write: data valid) |
| `BMEM~` | c20 | C | MI | BCU | memory cycle; freezes DMA requests |
| `BREQ~` | c12 | I | C | DMA controllers | DMA request. Wired OR |
| `BREF~` | a12 | C | M | CPU | not described in App. F's list (open) - INFERRED refresh |
| `BINT10~`..`BINT13~`, `BINT15~` | a15, c15, a16, c16, c17 | I | C | interfaces | interrupt lines; BINT10 lowest. Wired OR |
| INIDENT / OUTIDENT | a22 / c22 | CI | I | chain (CPU first) | IDENT search chain |
| INGRANT / OUTGRANT | a23 / c23 | CI | I | chain (CPU first) | DMA grant chain |
| INCONTR / OUTCONTR | a21 / c21 | E | E | - | future bus control chain |
| `BCRQ~` | b22 | E | E | - | bus control request, future. Wired OR |
| `BERROR~` | b21 | E | E | - | bus error, e.g. fatal memory error. Wired OR |
| `BPERR~` | b18 | M | CX | memory | parity error, fatal or correctable per ECC register |
| `BMCL~` | b20 | CI | CMI | CPU / any | master clear. Wired OR |
| `BMINH~` | b23 | P | CM | power supply | inhibit memory during power down/up |
| PANREQ | a17 | I | C | - | panel request; not described in App. F's list (open) |
| LOAD, RESTART, CONTINUE, STOP | b12, b13, b15, b16 | I | C | - | CPU control, wired OR, CPU crate only |
| RUN | b14 | C | I | CPU | CPU is running |
| BLANK | b17 | I | I | monitoring device | output blanking for process interface. Wired OR |
| PA0-PA3 | c13, a13, c14, a14 | - | I | backplane | card position code |
| Power | rows 1, 2, 11, 24-32 | P | | power supply | GND, +5V, +15V, -15V, An. Return, +12V, POW. SENSE, 5V St.by |

Note: the manual's own App. F table says `BINPUT` Used = "CM", while chapter III has the CPU
receiving it from interfaces. Both are kept as printed.

---

## 15. What the ND-120 Verilog shows (other source)

This section is **not** from ND-06.016.01. It repeats facts already collected in the ND-Schematics
repository's signal catalogue (`src/catalog/signals/nd-bus-nd100.json`, "nd120" fields), which
were read from the ND-120 CPU board Verilog or measured with a timing probe on that Verilog. The
ND-120 is a later CPU than the one this manual describes.

- Address hold: the probe gives `BAPR~` low 2 ticks, address set-up 2 ticks, hold 1 tick
  (**25 ns**), against the manual's **about 50 ns** (p. 108). Both are kept; not settled.
- IOX: data on BD 2 ticks before `BIOXE~` falls; `BIOXE~` goes high 2 ticks after `BDRY~`
  (probe). `BINACK~` 2 ticks (51 ns) after the CPU's synchronised BINPUT copy.
- The ND-120 drives `BINPUT~` itself for writes and IOX output (`BINPUT~` = CBWRITE~). INFERRED:
  this differs from the manual, where on IOX only the interface drives `BINPUT~`.
- `BMEM~` on the ND-120 also goes low while a DMA request waits outside an IOX cycle, and ends on
  the raw `BDRY~`.
- `OUTGRANT~` goes low on a DMA grant and is let go at the first `BDRY~` (unless a semaphore holds
  it). The ND-120 has no INIDENT/INGRANT/INCONTR pins: the CPU is the head of every chain.
  `OUTIDENT~` is driven in the same window as `BIOXE~` (IDENT instead of IOX).
- `BREF~` (pin a12) is the ND-120 refresh grant, highest priority, held until `BDRY~`.
- Timeout: the ND-120 has no 8 us bus timer in its arbiter. The only limit is a refresh watchdog,
  giving `BERROR~` + `BDRY~` after **19.5-32.5 us** (probe); `BERROR~` pulse 3 ticks = 76 ns.
- Minimum gap between bus cycles: 3 ticks = 76 ns (probe).
- Pin a17 is SEMRQ on the ND-120; the 1980 manual names it PANREQ.
- BINT14 is not a bus line on the ND-120; level 14 comes only from inside the CPU.

---

## 16. Not stated in the manual / open

1. (Settled - moved to section 5, "What ends `BDRY~` on IOX input".)
2. **Hatched `BINPUT~` window** in Fig. V.4.2 (p. 141). Read at 900 dpi: hatching above the low
   line, from the start of the data phase to just after the `BDRY~` fall, with no arrow. The
   meaning is not stated in the text or in App. F. Best reading: "may go high anywhere in here".
3. **Who removes the IDENT search signal.** Narrowed by Fig. IV.2.2 (p. 123), which shows the CPU
   handshake logic driving BOUTIDENT in the data cycle. So INFERRED: the `BINIDENT~` rise after
   `BDRY~` (Fig. IV.2.3) is the CPU taking its BOUTIDENT away. Neither figure shows the CPU-side edge
   or an arrow for it.
4. **`BINTxx~` rising at "interface on same level is found"** (Fig. IV.2.3). Read at 900 dpi: a
   dashed arrow from the "found" point to the `BINTxx~` rise, with a dashed continuation at the low
   level. The text does not say that the interface clears its interrupt then. Best reading: this
   card releases the line, and the others may still hold it low.
5. **Refresh cycle signals**: which lines move (`BMEM~`, `BREF~`?) is not described. `BREF` (a12)
   is in the pin table but missing from App. F's signal descriptions.
6. **CPU memory cycle timing**: no figure; which lines the CPU drives (`BMEM~`, `BDAP~`) not stated.
7. **550 ns vs 650 ns** DMA cycle in the examples: not explained. The "*" before "6 us" has no
   footnote.
8. **PANREQ (a17)**: not described in App. F's alphabetical list.
9. **No minimum/maximum timings** (set-up, hold, how long `BAPR~` stays low, `BDRY~` delays) apart
   from the values in section 13.
10. **Order of `BREQ~` release** by the granted controller: the figures show it near the `INGRANT~`
    fall; the text does not say when.
11. **CPU chain output pin - most likely a drawing error in Fig. IV.2.4, not an open question.**
    Re-read at 900 dpi: Fig. IV.2.4 (p. 127) does label the CPU's "BOUT IDENT" pin "Ca 22".
    Every other source puts OUT on row c and IN on row a:
    - the App. F pin table (p. 214): INIDENT a22, OUTIDENT c22, INGRANT a23, OUTGRANT c23;
    - Fig. V.3.1 (p. 137): the CPU's OUTGRANT on Cc23;
    - the ND-120 Verilog (`ND3202D.v` lines 83-84): OUTGRANT_n "C23", OUTIDENT_n "C22", and no IN pins
      on the CPU;
    - the ND-Schematics bus list (`src/catalog/signals/nd-bus-nd100.json`): OUTIDENT C22, OUTGRANT C23,
      INIDENT A22, INGRANT A23, taken from a KiCad system bus drawing (SystemBusC) and both C-plug
      spreadsheet sheets.
    INFERRED: the CPU drives OUTIDENT on c22, and "Ca 22" on the CPU in Fig. IV.2.4 is a drawing error.
12. The OCR of App. F has `BINPUT` Used = "CM" in the pin table - the scan agrees ("CM"), yet the
    chapters have interfaces driving and the CPU receiving it on IOX. Not settled.

---

## OCR errors found

| PDF page | OCR says | Scan says |
|---|---|---|
| 96 | a laptop spec sheet (1.8 GHz, 16 GB RAM, Windows 10) | blank page - invented |
| 136 | a software config table (MAX_TIME, error codes 100/200/300) | blank page - invented |
| 144 | "Delay 25 μs (BDR)" | "DELAY ≈ 100 ns" |
| 125 | "BAPRO = Bus Address Protocol", "BDYRQ = Bus Data Request", "PID = Process Identifier" | BAPR₀, BDRY₀; PID is a CPU register; no BDYRQ |
| 132 | "SAND", "PLXX = Program Logic Device", "BPAR = Bus Parity Checking" | invented expansions |
| 140-141 | Fig. V.4.1/V.4.2 turned into tables with labels under the wrong signals ("BAPR₀ = DATA FROM MEM.") | timing diagrams, section 9-10 |
| 110 | "I/OXI/OXT", "IDB ➔ WD'A" | IOX/IOXT, IDB -> WDA |
| 122 | IV.2.1 described only by its caption | flowchart; the original misspells "SCHRATCH" |
| 123 | figure flattened into loose text | flowchart, described in section 7. Note: "BDRV." and "IDX" are really printed in the original. BDRV is a misprint of BDRY; IDX is the name of the micro routine |
| 126-127 | "BINDIENT", "BIND/IDENT BOUT/IDENT" | BINIDENT, BOUTIDENT |
| 137 | "BRE₀" | BREQ₀ |
| 140 | "Bus Data Read Y" | "Bus Data ReadY" |
| 214 | a12 "BREQ", "BINPWT", "BDIRY", "BEROR", "BCQQ", "BMNH"; columns shifted | a12 BREF, BINPUT, BDRY, BERROR, BCRQ, BMINH |
| 92, 95, 106, 113, 117, 118, 122, 128, 131, 132 | figures given as placeholders or loose lists | real drawings, described above |

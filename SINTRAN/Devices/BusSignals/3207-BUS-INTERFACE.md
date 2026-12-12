# How the ND-100 SCSI/floppy card 3207 talks to the ND-100 bus

Purpose: a real ND card, read gate by gate, to hold an FPGA bus interface (LOKI) against. This
covers the **SCSI side** of the card (block `S_ND_INT`, drawing sheets 20-24). The floppy side
(block `F_ND_INT`, sheets 6-9) is built the same way with other chip positions; it is not
walked through here.

Every statement carries one mark:

- **READ** - seen on the drawing (chip position and pin given), or on a datasheet.
- **INFERRED** - worked out from the gates; the reason is given.
- **OPEN** - not known.

Sources:

- ND-Schematics repository: the sheet file `src/sheets/nd-100/3207-scsi-floppy.rsc`, the page
  images in `src/sheets/nd-100/3207-scsi-floppy-files/sources/` (`3207-p-20.png` ...
  `3207-p-24.png`), the per-sheet readings `src/docs/3207-readings/p20.txt` ... `p24.txt` and
  `p19.txt`, the notes `src/docs/3207-reading.md`, and the chip files in `src/catalog/chips/`
  (74LS461, 74LS273, 74LS373, 74F112, 25LS2521, 74LS138).
- The bus protocol from the manual: [ND-100-BUS-CYCLES.md](ND-100-BUS-CYCLES.md) in this folder
  (sections 4, 5, 6, 8, 9, 10). Step numbers there are used below as "manual step n".

Timing words: "a gate delay" is a few ns. No gate delay on this card has been measured. Where a
time in ns is given it comes from a printed part value (delay line taps, R and C) and is marked.

---

## 0. The pieces and their names

**Bus buffers (sheet 20 and 22).**

| What | Chip | Pins | Enable | Mark |
|---|---|---|---|---|
| BD~00-07 out | 74S240 5A (inverting, 3-state) | SDOUT00-07 -> BD~00-07 | `STRANS~` (5A.1, 5A.19) | READ |
| BD~08-15 out | 74S240 6A | SDOUT08-15 -> BD~08-15 | `UTRANS~` (6A.1, 6A.19) | READ |
| BD~16-23 out | 74S240 7A | SDOUT16-23 -> BD~16-23 | `STRANS~` (7A.1, 7A.19) | READ |
| BD~00-15 in | 74S240 8A, 9A | BD~ -> SDIN00-15 | both enables to ground: **always on** | READ |
| BD~16-23 in | none | - | BD16-23 are driven but never received | READ (p20 note) |
| SDOUT pull | RN4-RN6 3.3 k to +5 V, RN7-RN9 4.7 k to GND | every SDOUT line | - | READ |
| control lines in | 74LS240 3B, both enables to GND | `BAPR~` 3B.2->3B.18, `BDRY~` 3B.4->3B.16 (SDRY), `BINACK~` 3B.6->3B.14 (SINACK), `BMEM~` 3B.8->3B.12 (SMEM), `BIOXE~` 3B.17->3B.3 (SRIOXE), `BMCL~`, `BERROR~` | always on | READ |
| control lines out | 7438 open collector: 1B, 9C | `BAPR~` 1B.3, `BDRY~` 1B.8, `BINPUT~` 9C.8, `BREQ~` 9C.3, `BDAP~` 9C.11, `BINT11~` 9C.6 | - | READ |

So inside the card every bus signal has an active-high copy: SRIOXE = BIOXE~ is low, SINACK =
BINACK~ is low, SDRY = BDRY~ is low, SMEM = BMEM~ is low (READ: 74LS240 inverts). Data is
inverted twice: the bus carries BD~ (active low), the card's SDIN/SDOUT are active high (READ).

**`BMEM~` is only received, never driven by this card** (READ: the only pin on net `BMEM~` on
sheet 22 is 3B.8, an input).

---

## 1. IOX WRITE (CPU -> card)

### 1a. The address cycle: where the register address is latched

| # | Signal | Who | Chip / pin | What and why | Mark |
|---|---|---|---|---|---|
| 1 | BD0-23 = device register address | CPU | in through 8A/9A -> SDIN00-15 | receivers always on, so SDIN follows BD all the time | READ |
| 2 | device compare | card | 25LS2521 10C and 10E, cascaded 10C.19 -> 10E.1 | compares SDIN06-15 with SDEV06-15 from the device-number PROMs 11F/10F (addressed by thumbwheel TH1). 10C bits 0-3, 5 and 6 are tied to GND on both sides; only bit pairs SDEV06/SDIN06 (10C.11/12) and SDEV07/SDIN07 (10C.17/18), and 8-15 on 10E, are compared. Output 10E.19 = EQ~ (low = equal). The compare runs **all the time** (it is combinational) | READ |
| 3 | compare blocked on memory cycles | card | 10C.1 (enable in, active low) = SMEM | when `BMEM~` is low (a memory cycle) SMEM is high and the comparator says "not equal" (25LS2521 formula: EOUT~ needs EIN~ low) | READ |
| 4 | `BAPR~` falls | CPU | 3B.2 -> 3B.18 -> 74LS14 8C.1->8C.2 -> 8C.3->8C.4 = `SDLDAPR` | `SDLDAPR` = BAPR~ inverted three times = high while BAPR~ is low | READ (wiring); INFERRED (sense, by counting inversions) |
| 5 | address latched | card | 74LS273 13A, CLK = 13A.11 `SDLDAPR` | **rising edge of SDLDAPR = the leading (falling) edge of `BAPR~`** (74LS273 clocks on rising CLK, datasheet). Latches SDIN00-05 as `LADR0-5` (register number), EQ~ (13A.17 -> 13A.16) and SDIN03 AND SINT11 (10A -> 13A.18, for IDENT). 13A clear = H6 (pull-up, never cleared) | READ |
| 6 | "device equal" | card | 13A.16 -> C2 220 pF -> 74LS14 8C.11 -> 8C.10 = `SEQUAL` | latched EQ~ inverted: SEQUAL high = this card is addressed. C2 slows the edge (a filter); its purpose is not printed | READ (wiring); INFERRED (C2's purpose) |

So the card decodes address bits 6-15 (READ) and uses bits 0-5 as the register number, giving
64 register addresses per card (INFERRED from the bits). Bits 11-15 are compared against PROM
bits 11-15, so the "all zero" test of the manual (section 6) is done by the PROM contents, not by
a separate gate (INFERRED; the PROM contents are not read - OPEN). Bits 16-23 are not received at
all (READ).

### 1b. The data cycle: which register, and where the data is latched

Register select (READ, sheet 22):

- 74LS138 14A: G1 (14A.6) = SRIOXE, G2A~ (14A.4) = LADR3, G2B~ (14A.5) = `SIOEQ~`, select
  A,B,C = LADR0,1,2. Outputs: Y0 `RMARL~` (offset 0), Y1 `LMARL~` (1), Y2 `SRDAT~` (2),
  Y3 `LDAT~` (3), Y4 `SRSTAT~` (4), Y5 `SLOCW~` (5), Y6 `RMARU~` (6), Y7 `LMARU~` (7).
  LADR0 = 1 (odd offset) is a write register, 0 is a read register.
- `SIOEQ~` = 74LS13 26D.6 = NAND(26C_6, NOT LADR5 (24D.8), SEQUAL, SEQUAL).
- 26C_6 = 74LS00 26C.6 = NAND(LADR0, SDRY).
- `NCR~` = 26D.8 = NAND(SRIOXE, LADR5, SEQUAL, 26C_6): LADR5 = 1 selects the NCR 5386 SCSI chip
  (offsets 40-77).

**Important (INFERRED from 26C_6):** for a WRITE register (LADR0 = 1), 26C_6 goes low as soon as
SDRY goes high, which is when `BDRY~` on the bus goes low - and on an IOX that is the card's own
`BDRY~`. So every write strobe out of 14A is a **pulse that starts at BIOXE~ falling (after the
compare) and ends when the card itself pulls `BDRY~` low.** For a read register (LADR0 = 0),
26C_6 stays high and the strobe lasts until `BIOXE~` goes high.

Steps:

| # | Signal | Who | Chip / pin | What and why | Mark |
|---|---|---|---|---|---|
| 1 | BD0-23 = A register | CPU | in through 8A/9A -> SDIN00-15 | manual step 5 | READ (manual) |
| 2 | `BIOXE~` falls | CPU | 3B.17 -> 3B.3 = SRIOXE | no latch, no delay: SRIOXE follows the pin | READ |
| 3 | write strobe goes low | card | 14A (see above) | SRIOXE high, SIOEQ~ low (SEQUAL, LADR5 = 0, SDRY still low), LADR3 = 0 | READ (gates) |
| 4 | `BDRY~` timer starts | card | 74LS10 28D.6 = NAND(LADR0, SEQUAL, SRIOXE) goes low -> 28D.12 = NAND(SLIDENT~, 28D_6, 26C_3) goes high -> 8C.5->8C.6 -> R60 220 ohm -> C3 560 pF -> 8C.9->8C.8 = `SPIODRY` | `SPIODRY` follows 28D.12 after the RC delay. R x C = 123 ns (from the printed values); the real delay depends on the 74LS14 threshold - about 120 ns | READ (wiring, part values); INFERRED (delay) |
| 5 | `BDRY~` falls | card | 7438 1B.8 = NAND(1B.9 `SPIODRY`, 1B.10 = 74LS32 1A.6 = OR(SRIOXE, SLIDENT)) | open collector, pulls the bus low | READ |
| 6 | write strobe ends | card | 26C_6 goes low (SDRY high) -> SIOEQ~ high -> 14A outputs all high | the strobe ends a few gate delays after the card's own `BDRY~` falls | INFERRED (gates) |
| 7 | `BIOXE~` rises | CPU | manual step 10 | answer to `BDRY~` | READ (manual) |
| 8 | `BDRY~` released | card | SRIOXE low -> 1A.6 low -> 1B.8 off (if SLIDENT low) | fast: 3B, 1A, 1B, three gate delays. Also 28D.6 goes high and SPIODRY falls ~120 ns later, which keeps 1B.8 off | READ (gates); INFERRED (order) |

**Where and on which edge each write register takes BD** (this is the question that matters for
LOKI):

| Offset | Register | Latch chip | Edge | Mark |
|---|---|---|---|---|
| 1 `LMARL~` | memory address bits 0-15 | 74LS461 8B, 9B (counters, data in = SDIN00-15) | `SADCK` rising. SADCK = 74F04 28C.8 = NOT 74F10 28B.8 = AND(29B_3, LMARL~, LMARU~); when idle 29B_3 is high, so **SADCK rises when the LMARL~ strobe ends = a few gate delays after the card's own `BDRY~` falls.** The 74LS461 instruction pins I1/I0 = DLMARU~/DLMARL~, which are LMARU~/LMARL~ delayed through two 74LS04 inverters each (16B.13->12->11->10; 14D.1->2->5->6), so "load" is still on the pins when the clock edge arrives | READ (wiring, 74LS461 clocks on rising CK); INFERRED (the two inverters are there to hold "load" past the edge) |
| 7 `LMARU~` | memory address bits 16-23 | 74LS461 11A (data in = SDIN00-07) | same as above | READ / INFERRED as above |
| 5 `SLOCW~` | control register (TEST, SNDMAEN, TOMEM, FDIFF, FSING, TRST from SDIN03, 05, 06, 08, 09, 10) | 74LS273 15A, CLK = 15A.11 `SLOCW` = 16B.8 = NOT SLOCW~ | **rising SLOCW = the START of the strobe**, a few gate delays after `BIOXE~` falls | READ |
| 5 `SLOCW~` | SENI (SDIN00), SRFT (SDIN02) | 74LS74 14C, CLK pins 3 and 11 = SLOCW | same edge, start of strobe | READ |
| 5 `SLOCW~` | STRERR cleared | 74LS74 2B, CLR (2B.1) = 74F08 11C.3 = AND(SMC~, SLOCW~) | cleared while the strobe is low | READ |
| 3 `LDAT~` | data word to SCSI | 74LS373 15B (low byte), 13E (high byte), latch enable = 74F04 16G2.2 = NOT `ENILA1~` | transparent while ENILA1~ is low, holds when ENILA1~ goes high. ENILA1~ comes from PAL 15F (pin 18); LDAT~ enters PALs 14B pin 4 and 15F pin 10. **Which edge: OPEN** - the PAL contents are not read | READ (373 wiring); OPEN (timing) |
| 41-77 odd | NCR 5386 registers | NCR 23C via 74LS244 12A: SDIN00-07 -> SMBD00-07, enabled by 74LS32 1A.11 = OR(LADR0~, NCR~) (low on an NCR write) | the NCR's write strobe `SWR~` comes from PAL 14B (pin 18). **OPEN** | READ (path); OPEN (strobe) |
| word count | 74LS469 12F, 14F, 12E | load `LDWC~` and clocks `CKWL/M/H` come from PAL 13C (inputs SRIOXE, SIOEQ~, LADR1-4, NCR~, SWR~ ...) | **OPEN** (PAL contents) | READ (wiring); OPEN |

So the 3207 uses **two different moments** to take write data: the control register on the
**start** of the strobe (BIOXE~ falling + compare + decode), the address counters on the **end**
of the strobe (= the card's own `BDRY~` falling). Both are inside the window where the CPU holds
A on BD (manual: from before BIOXE~ falls until just after BIOXE~ rises). READ (edges) /
INFERRED (that this is safe).

---

## 2. IOX READ (card -> CPU)

Address cycle and compare exactly as 1a. Then:

| # | Signal | Who | Chip / pin | What and why | Mark |
|---|---|---|---|---|---|
| 1 | `BIOXE~` falls | CPU | 3B.3 SRIOXE | | READ |
| 2 | read strobe low | card | 14A Y0/Y2/Y4/Y6 (LADR0 = 0), or `NCR~` for LADR5 = 1 | lasts until `BIOXE~` rises (26C_6 stays high when LADR0 = 0) | READ (gates) |
| 3 | source on the internal SDOUT bus | card | offset 0: 74LS461 8B/9B outputs via `SADEN~` (28B.12, low when RMARL is active and SADDRESS is high); offset 2: 74LS373 13F/17E via `SDOEN~` = 74F08 29B.6 = AND(SRDAT~, 28B_6); offset 4: 74LS244 12B/13B via `SRSTAT~`; offset 6: 74LS244 11B via `RMARU~` (bits 16-23 onto SDOUT00-07); NCR: 74LS244 12C (SMBD -> SDOUT00-07) via `NCR~`; IDENT: PROM 11F/10F via 74LS244 11E/10B on `SLIDENT~` | this happens from step 2 on; the internal bus is not on BD yet | READ |
| 4 | `BINPUT~` falls | card | 7438 9C.8 = NAND(SINPUT, SINPUT). SINPUT = 74LS00 26C.11 = NAND(28D_8, SDMAINP~). 28D_8 = 74LS10 28D.8 = NAND(SRIOXE, SEQUAL, LADR0~ (24D.6)) | BINPUT~ goes low a few gate delays after BIOXE~ falls, for any even (read) offset of this card | READ (gates; 28D.8 -> 26C.13 checked at high zoom 2026-11-30) |
| 5 | wait for `BINACK~` | card | 3B.6 -> 3B.14 = SINACK | nothing is put on BD and BDRY~ is not started until SINACK | READ |
| 6 | `BINACK~` falls | CPU | manual step 7 | the CPU has stopped driving A | READ (manual) |
| 7 | BD drivers on | card | `STRANS~` = 74S64 27C.8 = NOT(SRIOXE.SINACK.SINPUT + SLIDENT + SLGRANT.TOMEM~.SDOEN~ + TOMEM.SLGRANT). First term true -> 5A, 7A on. `UTRANS~` = 74LS32 25B.11 = OR(26A_3, STRANS~); 26A_3 = NAND(NCR~, RMARU~), so 6A (bits 8-15) is **not** turned on for NCR reads and for offset 6 (8-bit sources) | READ (wiring); the AND groups of 27C follow the 74S64 datasheet, not the drawing's grouping (see readings note) |
| 8 | `BDRY~` timer starts | card | 74LS00 26C.3 = NAND(SINACK, SINPUT) goes low -> 28D.12 high -> RC (R60/C3) -> SPIODRY | about 120 ns after BINACK~ falls | READ (wiring); INFERRED (delay) |
| 9 | `BDRY~` falls | card | 1B.8 (SPIODRY and SRIOXE) | the data has been on BD for about the RC delay; the CPU strobes BD on this edge | READ / INFERRED (the RC is the data set-up time) |
| 10 | `BIOXE~` and `BINACK~` rise | CPU | manual step 11 | | READ (manual) |
| 11 | everything off | card | SRIOXE low -> 1A.6 low -> `BDRY~` released (1B.8); 28D_8 high -> SINPUT low -> `BINPUT~` released (9C.8); first STRANS~ term false -> BD drivers off; 14A disabled -> read strobe ends | all a few gate delays after BIOXE~ rises. BINACK~ rising alone also turns the drivers off (SINACK in the first term) and starts the RC fall | READ (gates); INFERRED (order) |

**There is no flip-flop anywhere in the IOX data cycle** (READ: every path from BIOXE~/BINACK~ to
BDRY~/BINPUT~/STRANS~ is gates plus the one RC). The card answers every offset whose LADR0 says
read, including offsets with no register behind them (INFERRED: SINPUT and the BDRY~ path do not
look at LADR3 or LADR1-2), and the same for writes (28D.6 does not look at LADR3 or LADR5).

**BD16-23 on an IOX read:** 7A is enabled by STRANS~ like 5A, and its source 74LS461 11A has its
output enable (11A.13) tied to GND, so **the card drives BD16-23 with the high memory-address
counter on every IOX read** (READ: wiring; INFERRED: effect). The CPU only uses BD0-15 for A.

---

## 3. DMA (card is bus master)

Bus signals in the manual's order (sections 9 and 10 of ND-100-BUS-CYCLES.md): `BREQ~` -> BCU
pulls `BMEM~` low -> about 100 ns later `INGRANT~` comes down the chain -> controller takes it,
drives the address and `BAPR~`, then `BDAP~` -> memory answers with `BDRY~`.

### 3a. Pieces of the DMA logic (sheet 23)

| Name | Made by | Meaning | Mark |
|---|---|---|---|
| `SNREQ` | 74F74 30B flip-flop 1: D = WCZ (15H.12, NOT WCZ~), CLK = `SDMAST~` from PAL 15F pin 19, PR~ = 74F02 31B.4 = NOR(SDMARES, SMC), CLR~ = H6. SNREQ = Q~ (30B.6) | "I want a memory cycle". Set by a rising SDMAST~ while the word count is not zero; **cleared (Q preset) by SDMARES at the end of every DMA word and by master clear** | READ (wiring); INFERRED (meaning); OPEN (what makes SDMAST~: PAL) |
| `SADDRESS` | 74F74 30B flip-flop 2: D = SLGRANT, CLK = `SDLDAPR`, CLR~ = SLGRANT (30B.13), PR~ = H6. SADDRESS = Q~ (30B.8) | high = "address not sent yet in this grant". Held high while no grant; goes low on the card's own BAPR~ leading edge | READ (30B.13 to SLGRANT checked at 600 dpi) |
| frozen request | 74F74 27A: D = SNREQ, CLK = SMEM | samples the request on the leading edge of `BMEM~` - the "freeze" of the manual | READ (wiring); matches manual section 8 |
| `SLGRANT` | 74F112 5B: CLK~ = `INGRANT~` (falling edge), J = GND, K = 27A Q, PR~ = 74F08 11C.8 = AND(SMEM, SDRY~), CLR~ = +5 V. SLGRANT = Q~ (5B.6) | the card owns the bus. Taken on the falling edge of INGRANT~ only if the request was frozen in 27A; **dropped (Q preset) as soon as `BDRY~` goes low or `BMEM~` goes high** | READ (wiring); 74F112 clocks on the falling edge (datasheet) |
| `SOTGRANT~` | 74F32 4A.3 = OR(27B_6, INGRANT~); 27B_6 = 74F00 27B.6 = NAND(SMEM, 27A Q~) | grant passed on (to the floppy side, which then makes `OUTGRANT~`) only when INGRANT~ is low, `BMEM~` is low and this side did not freeze a request | READ |
| delay line | HY5010-100 30C (fitted: VALOR DL2182), input 30C.1 = 74F08 29B.11 = AND(`ADDRESS`, SLGRANT). Taps: 30 ns pin 12 -> 29B.8 = `SAPR`; 40 ns pin 4 -> 28C.1->2 = `SAPR~`; 70 ns pin 10 = `SEDAP~`; 100 ns pin 8 = `DDAP` | the address-and-data timing chain | READ (tap pin -> ns numbering read on the floppy copy 8H, sheet 9); OPEN: input signal is printed `ADDRESS`, see below |

**`ADDRESS` at 29B.12 (OPEN).** It is printed `ADDRESS`, not `SADDRESS`. The floppy copy of this
circuit uses `ADDRESS` = 9D pin 8, the same flip-flop output as 30B pin 8 here. Everything below
assumes **ADDRESS = SADDRESS** (INFERRED). With that, the chain is self-timed and makes sense;
with any other signal it does not (see 3d).

### 3b. DMA memory WRITE (SCSI data -> memory, `TOMEM` = 1)

| # | Signal | Who | Chip / pin | What and why | Mark |
|---|---|---|---|---|---|
| 0 | `TOMEM` = 1, `SNDMAEN` = 1 | driver (IOX write offset 5) | 15A Q outputs | direction and DMA enable | READ |
| 1 | `SNREQ` high | card | 30B (SDMAST~ from PAL 15F) | word ready | READ / OPEN (PAL) |
| 2 | `BREQ~` falls | card | 7438 9C.3 = NAND(SNREQ, SADDRESS) | wired OR on the bus | READ |
| 3 | `BMEM~` falls | BCU | 3B.8 -> SMEM; 27A clocks: request frozen | | READ |
| 4 | `INGRANT~` falls | chain | 5B CLK~: SLGRANT goes high (K = 1, preset off since SMEM = 1 and SDRY~ = 1). SOTGRANT~ stays high (27B_6 high because 27A Q~ = 0) | the card stops the chain | READ (wiring); INFERRED (sequence) |
| 5 | `BINPUT~` falls = write | card | SDMAINP~ = 74F00 27B.11 = NAND(SLGRANT, TOMEM) -> SINPUT (26C.11) -> 9C.8 | low for the whole grant | READ |
| 6 | address on BD | card | SDOUT00-15 from 74LS461 8B/9B, enabled by `SADEN~` = 74F10 28B.12 = NAND(27B_3, 4A_6, SADDRESS); 27B_3 = NAND(SNREQ~, RMARL~), 4A_6 = OR(RMARL, SMEM): all true (SNREQ, SMEM, SADDRESS high). SDOUT16-23 from 11A (always enabled). Onto BD through 5A/6A/7A: `STRANS~` term TOMEM.SLGRANT, UTRANS~ follows STRANS~ (26A_3 low: NCR~ and RMARU~ high) | from grant, a few gate delays after INGRANT~ falls | READ (gates) |
| 7 | `BAPR~` falls | card | 7438 1B.3 = NAND(SAPR, SADDRESS); SAPR = 30 ns tap | **30 ns after the grant** (delay line) + gates | READ (wiring, tap); INFERRED (time) |
| 8 | `BAPR~` ends, address off | card | the card's own BAPR~ comes back in through 3B.2 -> 8C -> 8C -> `SDLDAPR` and clocks 30B flip-flop 2 (D = SLGRANT = 1): **SADDRESS goes low**. That releases `BAPR~` (1B.3), turns `SADEN~` high (counters off BD), releases `BREQ~` (9C.3), and drops the delay line input | BAPR~ is held low for the loop time 3B + 2 x 74LS14 + 74F74 (not measured; INFERRED tens of ns, which fits the ~50 ns the manual gives for the CPU) | READ (wiring); INFERRED (time) |
| 9 | address counter steps | card | SADCK = AND(29B_3, LMARL~, LMARU~), 29B_3 = AND(SAPR~, 4A_11); SAPR~ = inverted 40 ns tap. When the pulse leaves the 40 ns tap SAPR~ rises -> SADCK rises -> 8B/9B/11A count (I1 = I0 = 1; carry in 8B.23 = SACARY~ = 31B.10 = NOR(SNREQ, TEST), low while SNREQ is high) | the address counts up **after** it has been put on the bus, ready for the next word | READ (wiring); INFERRED (timing) |
| 10 | data on BD | card | `SDOEN~` = AND(SRDAT~, 28B_6), 28B_6 = 74F10 28B.6 = NAND(SLGRANT, SADEN~, SAPR~): low once SADEN~ is high (address off) and SAPR~ is high (40 ns tap passed). SDOEN~ low enables 74LS373 13F/17E onto SDOUT00-15; STRANS~ (TOMEM.SLGRANT) still on | the 16-bit word built from two SCSI bytes (15E/16E -> 13F/17E, strobes SLODLO~/SLODHI~/ENOLA~ from PALs 14B/15F) | READ (gates); OPEN (the PAL strobes) |
| 11 | `BDAP~` falls | card | 7438 9C.11 = NAND(SDAP, SDMARES~); SDAP = 74F02 31B.1 = NOR(SADDRESS, SEDAP~) | true once SADDRESS is low and the delayed pulse has left the 70 ns tap | READ (wiring); INFERRED (timing, see 3d) |
| 12 | memory takes data, `BDRY~` falls | memory | 3B.4 -> SDRY | | READ (manual) |
| 13 | grant ends | card | SDRY~ low -> 11C.8 low -> 5B preset -> **SLGRANT low** | at the `BDRY~` leading edge (manual: "the leading edge of BDRY terminates the grant") | READ |
| 14 | `BDAP~` released | card | SDMARES~ = 74F00 27B.8 = NAND(SLGRANT, SDRY) pulses low -> 9C.11 off; then SLGRANT low clears 30B flip-flop 2 -> SADDRESS high -> SDAP low -> stays off | | READ (gates); INFERRED (order) |
| 15 | `BINPUT~` released, data off BD | card | SLGRANT low -> SDMAINP~ high -> SINPUT low -> 9C.8 off; STRANS~ term off -> 5A/6A/7A off | both at the BDRY~ leading edge + gates; the manual's hatched window for BINPUT~ allows this | READ (gates) |
| 16 | `SNREQ` cleared | card | SDMARES (28C.4 = NOT SDMARES~) -> 31B.4 -> 30B PR~ | the next word needs a new SDMAST~ from the PAL | READ (wiring); INFERRED (meaning) |
| 17 | `BMEM~`, `INGRANT~` rise; `BDRY~` rises | BCU / memory | | cycle over | READ (manual) |

### 3c. DMA memory READ (memory -> SCSI, `TOMEM` = 0)

Steps 0-4 as above. Differences:

| # | Signal | Who | Chip / pin | What and why | Mark |
|---|---|---|---|---|---|
| 5 | `BINPUT~` stays high = read | card | SDMAINP~ high (TOMEM = 0) | | READ |
| 6 | address on BD | card | as 3b step 6, but through the STRANS~ term SLGRANT.TOMEM~.SDOEN~ (TOMEM~ = 74F04 28C.6, checked at high zoom 2026-11-30): on while the net SDOEN~ is high | | READ |
| 7-9 | `BAPR~`, address off, counter steps | card | as 3b | | READ / INFERRED |
| 10 | **BD drivers off** | card | SDOEN~ goes low (same condition as 3b step 10) -> third STRANS~ term false -> 5A/6A/7A off | the bus is freed before BDAP~ | READ (gates); INFERRED (order) |
| 11 | `BDAP~` falls = "BD free for memory data" | card | 9C.11 as 3b | | READ |
| 12 | memory drives BD, `BDRY~` falls | memory | 8A/9A -> SDIN00-15 (always on) | | READ |
| 13 | data latched | card | 74LS373 15B/13E (latch enable from `ENILA1~`, PAL 15F pin 18), then 14E/11D (`ENILA2~`, PAL 15F pin 17) to the SCSI byte bus. The PALs see SDRY (14B pin 6), DEL50 (the 50 ns tap of delay line 17F, started by SDRY~) and SDMARES (15F pin 7) | **which strobe and which edge: OPEN** (PAL contents not read). INFERRED: 17F exists to time the latch after BDRY~ falls | READ (wiring); OPEN (edge) |
| 14-17 | grant ends, BDAP~ off, SNREQ cleared | card | as 3b steps 13, 14, 16 | | READ / INFERRED |

### 3d. The self-timed address chain (INFERRED, assumes ADDRESS = SADDRESS)

From the grant, with the delay-line taps (READ) and gate delays (not measured):

1. t = 0: SLGRANT high; SADDRESS is already high -> 29B.11 high, pulse enters 30C.
2. ~30 ns: SAPR -> `BAPR~` low. Address has been on BD since ~0.
3. BAPR~ comes back through 3B and two 74LS14 gates to clock 30B -> SADDRESS low (call it t_A,
   tens of ns later). BAPR~ ends, the address leaves BD, the delay-line input ends. So the pulse in
   the delay line is about t_A long.
4. 40 ns tap high from 40 to 40 + t_A: SAPR~ low; when it ends, SAPR~ high -> data driven (write)
   or bus freed (read), and the counter steps.
5. 70 ns tap high from 70 to 70 + t_A: `SEDAP~` high blocks BDAP~. When the pulse has passed it,
   `BDAP~` falls.

If t_A is longer than 70 ns minus the BAPR~ delay, step 5 gives one clean BDAP~ edge. If the
loop were faster than that, BDAP~ could fall briefly before the pulse reaches the 70 ns tap and
then rise again. Whether t_A is long enough is **OPEN** (needs a measurement or the gate delays
added up properly). If `ADDRESS` were any signal that stays high for the whole grant, SEDAP~ would
stay high and BDAP~ would never come - so ADDRESS = SADDRESS is the only reading found that works.

---

## What a bus interface must do, learned from the 3207

Each item: what the 3207 does, and the reference.

- [ ] **Receive BD all the time; drive it only when told.** Receivers 8A/9A have no enable;
  drivers 5A/6A/7A are 3-state and enabled by one equation (`STRANS~`) that lists every case:
  IOX read after BINACK~, IDENT, DMA address/data phases.
- [ ] **Latch the address on the leading (falling) edge of `BAPR~`**, register number and the
  "device equal" result together (13A). Do the compare combinationally before that edge.
- [ ] **Ignore `BAPR~` when `BMEM~` is low** (compare enable 10C.1 = SMEM), or a memory address
  that happens to match the device number selects the card.
- [ ] **Do nothing on a data cycle until `BIOXE~` is low** (14A G1, 28D, 1A all gated by SRIOXE),
  and act on the `BIOXE~` level, not a stored copy: no flip-flop in the IOX path.
- [ ] **IOX write: take BD while BIOXE~ is low.** The 3207 takes the control register at the
  start of the strobe and the address counters at the moment it raises its own `BDRY~` (strobe ends
  on SDRY). Both are before BIOXE~ rises, when the CPU still holds A.
- [ ] **IOX write: assert `BDRY~` only after the data has been taken**, and make sure the
  register strobe cannot run again while BDRY~ is low (26C_6 kills SIOEQ~ when SDRY is high).
- [ ] **IOX read: assert `BINPUT~` from BIOXE~ + device equal + read register, then wait for
  `BINACK~` before driving BD.** Never drive BD before BINACK~: the CPU is still driving A.
- [ ] **IOX read: give the data a set-up time before `BDRY~`** (RC ~120 ns after BINACK~ on
  the 3207). The CPU strobes BD on the BDRY~ leading edge.
- [ ] **Release on `BIOXE~` rising**: BDRY~, BINPUT~ and the BD drivers all drop within a few
  gate delays of BIOXE~ going high (and also on BINACK~ going high).
- [ ] **Answer with `BDRY~` only for your own device**, and know which unused offsets you answer:
  the 3207 answers every offset in its 64 (no LADR3 check in the BDRY~ path).
- [ ] **Control lines are open collector** (7438): BDRY~, BINPUT~, BREQ~, BAPR~, BDAP~, BINT~.
  Never drive them high. An FPGA must drive low or let go (3-state), never push 1.
- [ ] **DMA request: `BREQ~` is wired OR**, held from "word ready" until your own address strobe
  (9C.3 = SNREQ AND SADDRESS), not until the end of the cycle.
- [ ] **Freeze the request on the leading edge of `BMEM~`** (27A) and take the grant on the
  falling edge of `INGRANT~` only if the frozen request says so (5B). Otherwise pass
  INGRANT~ -> OUTGRANT~ - but only while BMEM~ is low (27B_6), and with gates, no clock.
- [ ] **Hold `OUTGRANT~` high while you own the cycle**; a card that is not in the chain must
  strap IN to OUT (manual note 3).
- [ ] **DMA write: `BINPUT~` low for the whole grant** (27B.11 = SLGRANT AND TOMEM). DMA read:
  keep it high.
- [ ] **Address phase: drive the address, then `BAPR~`, hold both a short time, then release.**
  The 3207 puts the address on BD at grant, BAPR~ ~30 ns later, and ends both when its own BAPR~
  edge has been seen back through the input buffer (30B).
- [ ] **Data phase: write - drive data, then `BDAP~`. Read - let go of BD, then `BDAP~`.**
  The 3207 switches the internal source at the 40 ns tap and BDAP~ at the 70 ns tap, so the bus
  is free (read) or the data is set up (write) before BDAP~.
- [ ] **On `BDRY~` leading edge: drop the grant, `BDAP~`, `BINPUT~` and the BD drivers** (5B
  preset from SDRY~, SDMARES~ pulse). For a read, latch the data on or just after that edge.
- [ ] **Count the memory address after it has left the bus**, not before (SADCK on SAPR~
  rising).
- [ ] **One word per request.** SNREQ is cleared at the end of every DMA word (SDMARES -> 30B
  preset); a new request is raised for the next word.
- [ ] **Master clear (`BMCL~`) clears the request and the control register.** On the 3207,
  SMCL (from BMCL~) or a control-register write with SDIN04 set (11C.6) fires the one-shot 28A
  (74LS123, R9 10 k, C6 220 pF); its pulse SMC presets 30B (no request) and SMC~ clears 15A.
- [ ] **BD16-23**: the 3207 drives them on every IOX read (7A enabled by STRANS~) and never reads
  them. A bus interface that only needs 16 bits must still not leave garbage that a 24-bit master
  would take as address - it is harmless on an IOX read, but on DMA they are the address high bits.

---

## Open points

1. **The four PALs** (14B "78100", 15F "78400", 13C "78300", and on the SCSI side 24B/21A) are not
   read. They decide: which edge latches the IOX data word (`LDAT~` -> `ENILA1~`), the NCR write
   strobe (`SWR~`), the word-count load and clocks, what raises `SDMAST~` (the DMA request start),
   and which strobe latches DMA read data from BD (`ENILA1~`, with SDRY / DEL50 / SDMARES as inputs).
2. **`ADDRESS` at 29B pin 12** is printed without the S. Taken as SADDRESS (30B pin 8) everywhere
   in section 3; not settled on the drawing.
3. **The BAPR~ loop time** (3B + two 74LS14 + 74F74) against the 70 ns tap: decides whether
   BDAP~ has one clean falling edge (3d). Needs gate delays added from datasheets or a measurement.
4. **Gate delays and real times** on this card are not measured. Every ns figure here is a delay
   line tap or R x C from printed part values.
5. **The PROM contents** (11F/10F): the device number for each thumbwheel setting, and whether
   bits 11-15 of the PROM output are zero (the "all zero" test). Not read.
6. **The purpose of C2** (220 pF on the latched EQ~ line, 13A.16) and C27 (100 pF on INIDENT~):
   filters are the obvious reading; not proved.
7. **The floppy side** (`F_ND_INT`, sheets 6-9) has the same structure (its readings show the
   same 74S64 equation, a 74F112 grant flip-flop 5B shared with the SCSI side, and its own
   delay line 8H) but was not walked through here.
8. **The 74S64 at 27C**: the drawing draws its AND groups in a way the chip is not built; the
   equation above uses the datasheet grouping (readings note). The printed groups are not the
   truth on this point; not checked on a real board.
9. **Unused offsets** answer with BDRY~ (inferred from the gates). The RetroCore emulator's note
   says an unused IOX gives "connect error and undefined data"; no ND document seen says so.
10. **74F112 5B is shared** (READ): the SCSI grant flip-flop uses 5B pins 1-6, the floppy side's
    LGRANT is 5B pin 7 (sheet 9), the second flip-flop of the same chip. How the two sides' grant
    flip-flops interact through SOTGRANT~ -> floppy side -> OUTGRANT~ was not walked through.

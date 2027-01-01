# Ethernet II: interrupt and timer behaviour an emulator must have

**What the interrupt and timer wiring of the ND Ethernet II card (324534 print G) means for a program
that imitates the card.** Each row is a statement about the hardware, with its evidence in the print-G
schematics (`../EthIIImages/`, netlist in
[EthII-interrupt-clock-netlist.md](EthII-interrupt-clock-netlist.md)) and the technical manual
ND-12.055.1 EN (original PDF).

Vectors, device addresses and idents with a small 8 (₈) are octal. Nothing here was measured on a real
card. PAL equations are not known (no dumps exist); what depends on them is marked.

---

## A. Interrupts and registers

| # | What the card does | Evidence |
|---|---|---|
| A1 | 68k interrupt levels: 2=LANCE, 3=MFP vectored, 4=console, 5=MERR (memory error), 6=OPCOM, 7=power NMI | LS148@19F wiring = manual p.12 |
| A2 | The MFP sits on level 3 and supplies its own vector; spurious interrupt when none is pending | IAK901 from PAL 453-00; MK68901 protocol |
| A3 | MFP vectors 117/116/114/113/112/111/107/105₈ with VR base 0x40; 107=GPIP5 LANERROR, 116=GPIP6 NCINT, 117=GPIP7 WRIV | GPIP wiring S3 = manual p.27-28, standard 68901 channel map |
| A4 | A level-6 IACK clears the OPCOM interrupt | hardware `CLROPCOM0` from PAL 453-00 |
| A5 | A level-5 IACK clears the memory-error interrupt | hardware `CLRMERR0` |
| A6 | MFP INTR is a level (asserted and released) on level 3 | 901INTR is a level |
| A7 | ND-100 status word: bank<<8, bit5 halt, bit4 reset, bit2 = asserted INT12, bit0 = enable. **Bit 2 is RFT·RIE, so a doorbell that is pending while the enable is off does not show in bit 2** | manual p.30; schematic |
| A8 | A SCIP doorbell rung while the enable is off stays pending and asserts INT12 when the enable is set | RFT FF clocks regardless of RIE; BINT12 = RFT·RIE |
| A9 | **IDENT clears BOTH the INT12 latch and the interrupt enable.** After IDENT, status bit 0 reads 0 until the next control write | RFT and RIE flip-flops both have R̄ = CLINT0 = (DCL OR PIDENT) |
| A10 | The enable, halt, reset and power-low bits are captured again on every control write (not edge-detected) | RIE FF + LS175@86 are re-clocked on every OCW |
| A11 | Reset clears the card state including a pending SCIP; the 68000 fetches its vectors when reset is released | manual p.18/29 (Master Clear sets RESET+HALT; restart fetches SSP/PC from DRAM[0..7]) |
| A12 | The ND-interrupt (control bit 2) goes to MFP GPIP I6 through the MFP's AER/IER edge logic; it is not a forced level 3 | NCINT0 → I6; vector 116₈ |
| A13 | MFP timer clock 3.125 MHz | 3CLK = 12.5/4, sheet-1 note |
| A14 | Timer C = RTC → MFP level 3, vector 105₈. It does not ring SCIP | Timer C has no external pin; RTC ≈ 128.07 Hz |
| A15 | ETHSTAT (EF00B8-BF): bit0 = live LANCE INTR state, bit2 = transceiver power, active-low | S244@9E sheet 5; manual p.22 |
| A16 | LANRESET (EF00B0-B7) resets the LANCE | LS139@5D Y2, OR-ed with system reset |
| A17 | Power-low NMI is level 7; see B4 for when it fires | LS148 in7 |
| A18 | ND-100 side: 4 thumbwheel positions → 140360/64/70/74₈, ident 2240-2243₈, level 12 | IDENT PROMs 089-00/01 + comparators |
| A19 | The 68000 vectors are fetched from the start of DRAM (no EPROM) | manual p.20: EPROM sockets empty; p.18: SSP/PC from first 8 bytes of DRAM |

## B. Points that are easy to get wrong

### B1. There is no timer controller at EF01xx

The F138@106 has **two enables (IOSPACEL/IOSPACEH), so EF01xx is a pure mirror of EF00xx**:
EF0140=MERRSTAT, EF0160=EAREN, EF0120=EPROMMODE, EF01A0=LANCE RDP. A level-5 ISR that reads
EF0140/EF0160 is the **memory-parity-error handler** reading error status and captured error address.
Level 5 is MERR only, and there is no timer chip (no AM9519).

A 68k write to EF0100-011F lands in "not used"/PROFF and does **not** ring SCIP; only
EF0080-9F / EF0180-9F accesses clock the RFT FF.

Test 12 of the ND diagnostic TPE ETHERNET-TWO has been read as needing a timer there. From the
schematic such a timer cannot exist; the test has not been tried on a real card.

### B2. NCINT (control bit 2) is a pulse, not a stored level

`NCINT0 = NAND(BND02, OCW-strobe)`: I6 pulses low **for every control write with bit 2 = 1**, then
returns high. Each such write is a fresh falling edge to the MFP. If the bit is held as a level between
writes instead, two doorbells in a row become one, and firmware that polls GPDR between them reads a
pin that is stuck active.

### B3. OPCOM triggers again on repeated writes

The OPCOM FF is **clocked by every control write with bit3=1**. After a level-6 IACK has cleared it
(CLROPCOM), the next write with bit3=1 sets it again, even though the bit never went to 0 in between.

### B4. Control bit 6 is a power-low ENABLE, not a trigger

Bit 6 sets `PLOWE` (a level in the LS175); the NMI fires on **`PLOWE AND Master-Clear`** (gate 5F → PAL
455-02). The power-fail sequence (manual p.18): the ND-100 detects power fail → asserts MCL → the card
(with PLOWE set) takes the NMI, saves registers, halts itself; SCIP/RFT+RIE are cleared 200 µs later by
Delayed Clear. Whether SINTRAN or TPE ever set bit 6 outside a power fail is not known.

### B5. Level 7 is released again

LEV7INT is a registered PAL output that follows its terms: it is released when PLOW drops.

### B6. LANCE INTR is a level that IACK does not clear

LANINTR stays asserted while any unmasked CSR0 cause is set. Only a firmware CSR0 write (clearing the
cause or INEA) or LANRESET releases it. So if a second LANCE event is pending at IACK time, the 68000
is interrupted again at once, and ETHSTAT bit 0 always agrees with the interrupt line.

### B7. A pending SCIP survives a control write with enable=0

RFT is cleared **only** by the IDENT answer or Delayed Clear. Writing the control word, with any value
of bit 0, does not touch it. A disable-then-enable sequence therefore asserts INT12 again from the
RFT that is still latched.

## C. Error and reset paths

| # | What the card does | Evidence |
|---|---|---|
| C1 | LANERROR (MFP I5, vector 107₈): a LANCE memory cycle stopped by a protect violation, bus error, or address out of range pulls `LANERROR0` → MFP I5 | manual p.27 |
| C2 | WRIV (MFP I7, vector 117₈): a 68000 user-mode write into a protected 512-byte segment gives a bus error and `WRIV0` → MFP I7 | manual p.19 |
| C3 | Console interrupt (level 4): RREDY/TREDY (USART ready pins) → level 4 autovector when the CONSPRES strap is fitted. It is for the PCT service console only | schematic S3 |
| C4 | The MFP is reset in hardware by `PMCL0`, which is asserted by power-on MCL **and** by control-word bit 4 (PRES chain). An ND-100-commanded reset therefore also resets the MFP and pulses the LANCE reset | MK68901 RESET pin |
| C5 | The 68000 `RESET` instruction must NOT reset the peripherals: the RESET output pin of the 68000 is not wired to the MFP, only PMCL is | schematic |

## D. Not settled, and notes

- The exact equations of PAL 453-00 `CLRREDY/PRI/IAKE` and PAL 455-02 are inferred (no dumps).
- A hung 68000 bus cycle gets a bus error after about 1.3 µs (BERR shift register).
- 68000 clock: the print-G schematic runs the MC68HC000-12 at **12.5 MHz**. Manual p.11 says 10 MHz,
  from an earlier print.
- The manual contradicts itself: p.27 "PCT interrupts on level 5 via the MFP" is wrong
  (p.12 table + LS148: console = level 4 direct; MERR = level 5).
- The OCR'd manual `Reference-Manuals/Devices/ND-12.055.1 EN Ethernet II Controller.md`
  contains at least one section that is not in the manual (an "optical properties of materials"
  block around lines 85-118). Use the original PDF.

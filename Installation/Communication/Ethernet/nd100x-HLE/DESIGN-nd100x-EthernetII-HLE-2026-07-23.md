# The ND-100 and the Ethernet II card: what an emulator without the 68000 must do

This page lists everything the ND-100 can see of the Ethernet II card: two registers, a doorbell on
level 12 and a mailbox in the card's memory. An emulator that keeps to this list can replace the 68000,
the MC68901 MFP and the Am7990 LANCE on the card with ordinary code.

Convention:
- `[V]` = VERIFIED (decoded bytes / read from source / official manual).
- `[I]` = INFERRED (strongly supported, not fully traced).
- Addresses are hex unless suffixed `B` (octal, ND convention). ND-100 memory is 16-bit word-addressed.
- SCIP is the card's doorbell to the ND-100. RFT is its latch, RIE its enable bit.

Sources:
- [EthII-interrupt-clock-netlist.md](../Schema/Analysis/EthII-interrupt-clock-netlist.md) (gate-level SCIP/INT12)
- `SINTRAN/XMSG/DOC/COSMOS-RE/ENNS0-Startup-RE-2026-07-23/` (the ENNS0 server, the PISTA driver and the superkick)
- `SINTRAN/NPL-SOURCE/NPL/RP-P2-PIOC.NPL` (kernel PIOCM / PISTA driver, the ND-100 side that does the IOX)
- [ENNS0-PRKEY-FIRMWARE-FIXPOINT-2026-07-23.md](../x/stripped/docs/ENNS0-PRKEY-FIRMWARE-FIXPOINT-2026-07-23.md) (how the firmware answers a start)
- The RetroCore emulator, `NDBusEthernetII.cs`, which runs the real 68000 firmware

---

## 1. Why the 68000 side is invisible to SINTRAN

- **[V]** SINTRAN and the network server ENNS0 never touch the LANCE, MFP, or 68K. ENNS0 has ZERO
  IOX/IOXT (`ANNOTATED-ENNS0-DISASSEMBLY-2026-07-23.md`: only two MON 200B). All card access is
  SINTRAN monitor calls; the only code that does the IOX to the card is the kernel PIOCM (MON 255B)
  driver PISTA in `RP-P2-PIOC.NPL`. The kernel touches the card through exactly TWO surfaces:
  (1) the STATUS/PWCR I/O registers on device `HDEV=177775B`, and (2) the PIOC-memory bank window
  (mailbox words). It never reads a LANCE CSR or a DMA ring.
- **[V]** The card's "server is alive / data arrived" signal is SCIP -> INT12 (level 12) plus the
  mailbox fields; the ND-100 driver polls the PRKEY cell and the mailbox, not the LANCE.
- On the wire side the LANCE only moves frames in and out of DRAM rings. Code that owns the mailbox can
  send and accept raw frames directly and leave the rings out.

What is card-internal and never seen by the ND-100: the 68000, the MFP (its only roles seen from the
ND-100 are the GPIP-I6 doorbell and its RTC timer, which does not matter to the ND-100), the LANCE init
block, rings, descriptors, DMA, CSRs and byte swap, the protection table, MERRSTAT/EAREN, parity,
EPROM, and the RAM sizing by bus error.

---

## 2. What the ND-100 sees

### 2.1 I/O registers (device `HDEV = 177775B`)

**[V]** (`RP-P2-PIOC.NPL`; the card answers on device base `HDEV`, control at `HDEV+3 = PWCR`). Access
is IOXT with the register offset in T.

STATUS register (read, base+0 / base+2):

| Bit(s) | Name | Meaning |
|--------|------|---------|
| 15:8 | Bank number | which physical bank the PIOC DRAM window appears at (the RetroCore emulator uses 0x10 = bank 16). The kernel reads STATUS only to extract this. |
| 6 | Memory is 512KB | 0 = memory is 512 KB |
| 5 | Halt | processor halted |
| 4 | Reset Active | processor in reset |
| 2 | INT12 set for ND-100 | `= RFT AND RIE` (NOT raw RFT). The "ready/doorbell" edge. |
| 0 | Interrupt Enabled onto bus (RIE) | echoes CONTROL bit 0 |

CONTROL word (write, base+1 / base+3 = PWCR):

| Bit(s) | Name | Effect |
|--------|------|--------|
| 0 | Enable SCIP interrupt (RIE) | gates delivery of a pending SCIP -> INT12 |
| 2 | ND Interrupt | host->card command doorbell (on the card: MFP GPIP I6) = "process the request block now" |
| 3 | Start OPCOM | second host->card kick (on the card: 68K level 6) = the same "process request" trigger |
| 4 | Reset | processor reset; the falling edge (out of reset) is the firmware (re)start |
| 5 | Halt | run/halt |
| 6 | Power low (PLOWE) | power-low ENABLE, not a trigger |

PISTA uses only three CONTROL values [V] (`RP-P2-PIOC.NPL`, `ENNS0-PIOCM-START-FINDINGS-2026-07-23.md`):
`PWCR = 60B` = Halt+Reset; `PWCR = 0` = INITIATE (the one doorbell that starts the card);
`PWCR = 11B` = start command (= enable SCIP interrupt + start OPCOM).

### 2.2 The SCIP doorbell -> INT12 (level 12) mechanism

**[V]** ([netlist](../Schema/Analysis/EthII-interrupt-clock-netlist.md) section 4.4/4.5):
- The card raises INT12 by "writing SCIP" (the 68K writes 0xEF0080/0xEF0180), which sets `RFT`.
- `RFT` is a latched flip-flop set by the SCIP event regardless of RIE. It survives
  CONTROL-word writes. `BINT12 = RFT AND RIE`; STATUS bit 2 = RFT AND RIE.
- A doorbell fired while RIE=0 stays PENDING and asserts INT12 the moment the driver sets
  RIE (CONTROL bit 0).
- **IDENT answer clears BOTH RFT and RIE** (they share `CLINT0`); after IDENT the
  enable bit reads back 0 until the driver rewrites CONTROL. Master Clear / delayed
  power-low clear also clears them.
- IDENT code: the card answers level-12 IDENT with a code from PROM, chosen by the thumbwheel: device
  addresses 140360/140364/140370/140374 octal, idents 2240-2243 octal (netlist section 4.2). The ENNS0
  device LU is `2240B` (`ROOT-CAUSE-ENNS0-HANGS-INPUT-WAIT-LU2240B-2026-07-23.md`).

### 2.3 The DRAM mailbox field map (PIOC bank window)

The mailbox is a set of words in the card DRAM, seen by the ND-100 through the PIOC bank
window. Addresses below are 68K byte offsets; the ND-100 sees the same cells as WORDS in the PIOC bank
(section 2.5).

| 68K byte off | Field | Direction | Meaning |
|--------------|-------|-----------|---------|
| 0x0404 | PRKEY cell (= PIOC word 1002B) | card -> host | firmware writes `PRKEY = 052163B (0x5473)` when ready. **[V]** exact: one instr `0x1CF4 move.w #$5473,($404).L` |
| (word 1001B) | PIOC datafield pointer (MASTA) | card -> host | published so the kernel can find the request block. The exact cell is [I] (section 4) |
| 0x406 | REQUEST | host -> card | nonzero = valid; kernel writes `MPIOC = 5` here (MASTA+NPFUN, NPFUN=1). Zero -> firmware D0 = -5 |
| 0x408 | SUBFUNCTION | host -> card | 0 = start-network-server; 5 = the ENNS0 status exchange (normal ACK) |
| 0x40A | MON_COUNTER | card -> host | bumped each post |
| 0x40C | MON_CODE | card -> host | 2 = sync/wait, 3 = ready, 4 = warm-boot (signed: +1 ACK, -2/-4/-5 err) |
| 0x40E | MON_PARAM | card -> host | (SUBFN5 replies PARAM = 0x1E = OPCOM vector#, a constant) |
| 0x410 | MON_COUNTER2 | card -> host | second counter, bumped each post |
| 0x412 | MON_REQFLAG | card -> host | set 1 by firmware on each post |
| 0x4C0 | STARTED_FLAG | card -> host | firmware sets 1 when server up |
| 0x454 | REGDUMP_FRAME | card -> host | 68K reg frame on trap |
| 0x4BA | WARMBOOT_MAGIC | card -> host | 0x55555555 |
| 0x0B56 | ND channel flags (8 words) | host -> card | per-channel doorbell the 68K scans to know which channel the host kicked |
| 0x1885E | MAC address (6 bytes) | host -> card | host writes card MAC at bring-up (source MAC for TX) |

**[V] Caution:** the TPE/diagnostic firmware uses a DIFFERENT map at the
SAME cells (0x406 = "CMD_TEST_NUM" in diagnostic vs REQUEST in production). The table above is the
production firmware. The LANCE ring headers are at 0x18000.. and 0x18408..; the ND-100 does not use them.

### 2.4 The startup handshake

**[V]** from PISTA (`RP-P2-PIOC.NPL`, `ENNS0-PIOCM-START-FINDINGS-2026-07-23.md`) and the firmware
([PRKEY page](../x/stripped/docs/ENNS0-PRKEY-FIRMWARE-FIXPOINT-2026-07-23.md)). PISTA (kernel, T=6)
drives this:

```
Kernel PISTA                                 The card
------------                                 --------
read STATUS (extract bank)
PWRIT word 1002B := 0  (zero PRKEY)
IOXT PWCR := 60B  (Halt+Reset) ------------> enter RESET state
IOXT PWCR := 0    (INITIATE)   ------------> RESET released:
                                               publish datafield ptr @ word 1001B
                                               write PRKEY 052163B @ word 1002B (0x0404)
                                               post MON_CODE = 3 (READY), set STARTED path
busy-poll word 1002B for PRKEY  <----------- (PRKEY now present)
  (3-second timeout: -3 =: TMR)
[PRKEY seen] read datafield ptr -> MASTA
write REQUEST = MPIOC(5) @ MASTA+NPFUN
write TRIG = 1 @ MASTA+NPTIG
IOXT PWCR := 11B (start command) ----------> process request block: read REQUEST/SUBFUNCTION,
                                               set STARTED_FLAG = 1, ACK via MON_CODE,
                                               SCIP -> INT12
mark ENNS0 STARTED
```

PISTA polls memory for PRKEY at this point; it does not wait for INT12. PRKEY must be written again on
**every** RESET + INITIATE. The firmware writes it only from its reset vector, so an emulator that runs
the firmware must really restart the 68000 there.

As a state machine:

```
RESET        --(PWCR=0 INITIATE)-->  READY_POSTED
  on entry: datafield ptr @ word 1001B, PRKEY 052163B @ word 1002B,
            MON_CODE := 3 (READY), MON_REQFLAG := 1, bump counters, no SCIP
READY_POSTED --(PWCR=11B start, REQUEST=5 present)--> RUNNING
  on transition: read REQUEST/SUBFUNCTION; STARTED_FLAG := 1; MON_CODE := +1 (ACK);
            SCIP (RFT); if RIE -> INT12
RUNNING:
  CONTROL bit 2 or OPCOM with an outbound request in the postbox: send the frame
  frame from the network: MAC filter; place it in the RX mailbox/postbox;
            SCIP (RFT); if RIE -> INT12   (wakes the ENNS0 read on LU 2240B)
any state --(PWCR=60B Halt+Reset)--> RESET
```

### 2.5 ND-100 word address of the mailbox (the PIOC bank relation)

**[V]** constants (symbol tables K03/L07/M06 identical):
`PIOC memory is mapped at bank offset (word + 2000B)`; `HDEV = 177775B`. So PIOC logical
word 1002B is at ND-100 physical `bank*0x10000 + (1002B + 2000B)` where `bank` = STATUS
bits 15:8. The 68K byte offset 0x404 (= word 0x202 = 1002B) is the SAME cell viewed as
bytes. The `+2000B` relation is checked for PRKEY; for the other mailbox cells it is assumed.

The bank window is the CARD's DRAM, not ND-100 main memory. An emulator must make these words readable
and writable from both sides.

### 2.6 Send and receive

- **ND-100 -> card, transmit:** ENNS0/COSMOS puts an outbound message into the mailbox/postbox and
  rings CONTROL bit 2 (or OPCOM). The firmware routine XMTRINGAPP builds an Ethernet header
  (source MAC from 0x1885E, pad to 60 bytes) and sends it. **[V]** seen on the wire with the RetroCore
  emulator: DST MAC low 2 bytes carry the little-endian ND sysid (sysid 17848 = 0x45B8 ->
  `08:00:26:b8:45:00`); SRC = card MAC `08:00:26:64:00:00`. The exact
  postbox-ring layout that carries the payload is `[I]`.
- **Card -> ND-100, receive:** the firmware routine RCVCOMPLETE checks the MAC again against 0x1885E,
  and ONLY a valid inbound COSMOS/XMSG frame drives make-runnable (0x259A) -> postbox producer (0xEAA6)
  -> SCIP (0xEF0180) -> INT12 -> SINTRAN PDRIV -> XRTEN, waking ENNS0's LU-2240B input read (the
  "superkick"). A frame with an EtherType where the 802.3 length should be is thrown away and does not
  wake ENNS0. **[V]**
  (`FIRMWARE-SUPERKICK-TRIGGER-WHY-NO-INT12-2026-07-23.md`, `MAKE-RUNNABLE-TRIGGER-AND-FIX-2026-07-23.md`,
  `ROOT-CAUSE-ENNS0-HANGS-INPUT-WAIT-LU2240B-2026-07-23.md`).

---

## 3. What is not needed

An emulator of this kind needs no 68000 core, no MFP, and no LANCE registers or rings:
only STATUS/CONTROL, RFT/RIE with INT12 and IDENT, the mailbox words, the handshake of section 2.4, and a
way to send and receive raw Ethernet frames.

---

## 4. What is not known from this page alone

- **The COSMOS/XMSG frame on Ethernet.** Known `[V]`: SRC = card MAC 08:00:26:64:00:00; DST low 2 bytes
  = LE sysid; frames are real 802.3; the acceptance path is RCVCOMPLETE(0x5C42) -> XMRECEIVER(0xBED8) ->
  XMSG layer. Bytes 12-13 hold the 802.3 length and the payload starts with `a8 a8 03 0b 02` (LLC), see
  `SINTRAN/XMSG/DOC/COSMOS-RE/ETHERNET-II-FEASIBILITY-AND-MODE-WORD-RE-2026-07-25.md`. Not given here:
  the XMSG sub-header, and how the frame maps to the mailbox/postbox. See also
  `SINTRAN/XMSG/DOC/COSMOS-RE/ETHII-HOST-PROTOCOL-SPEC-2026-07-25.md`.
- **The mailbox cells.** `[V]` for PRKEY/REQUEST/SUBFUNCTION/MON_*/STARTED_FLAG; `[I]` for the datafield
  pointer cell (word 1001B <-> MASTA) and for the XMSG postbox ring base and layout that carry the
  payload. The firmware's postbox producer is at 0xEACC, make-runnable at 0x259A/0xEAA6.

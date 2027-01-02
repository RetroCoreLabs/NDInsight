# Octobus devices: stations, controllers, frames, and how the CPUs talk to them

All types of device on the Octobus, the station numbers, the frames and messages, and how the ND-100, the ND-500 and the ND-5000 CPUs work with each of them. At the end: what
SINTRAN's own driver for DOMINO disks sends, what a model of the octobus and its stations must do, and what is not known.

Evidence marking (same as in the rest of this folder):
[V] = verified in bytes, in a run or in a manual, [NPL-V] = verified in NPL source,
[MC-V] = verified in ND-5800 microcode, [I] = inference,
[UNCERTAIN]/[OPEN] = not known. Runs were on the RetroCore emulator.

Sources:
- Manuals: [ND-05.020.01 ND-5000 Hardware Description](../../Reference-Manuals/500/ND-05.020.01%20EN%20ND-5000%20Hardware%20Description.md)
  (Appendix 2 = Octobus Protocol v5, chapter 5 = Access Module),
  [ND-05.017.01 ND-5000 Hardware Maintenance](../../Reference-Manuals/500/ND-05.017.01%20EN%20ND-5000%20HARDWARE%20MAINTENANCE.md)
  (chapter 3 octobus, Appendix A ACCP command tables),
  [ND-14001-1 DOMINO Standard Hardware Description](../../Reference-Manuals/500/ND-14001-1-EN%20DOMINO%20Standard%20Hardware%20Description.md)
  (chapter 4 = OBCON / OCTObus Adapter, chapter 3 = MFbus Adapter),
  [ND-820026-1c DOMINO and NUCLEUS Software Guide](../../Reference-Manuals/500/ND-820026-1c-EN%20DOMINO%20and%20NUCLEUS%20Software%20Guide.md)
  (DOMINOS, NUCLEUS, PROMAN boot, module table),
  [ND-820026.1 DOMINO and NUCLEUS Software Guide](../../Reference-Manuals/500/ND-820026.1%20EN%20DOMINO%20and%20NUCLEUS%20Software%20Guide.md)
  (larger edition: ERS event catalogs, selftest Appendix B, OPCOM LED
  patterns, DOMINO Monitor),
  [ND-814009 DOMINO SCSI Operator Guide](../../Reference-Manuals/500/ND-814009-1-EN%20DOMINO%20SCSI%20Operator%20Guide.md),
  [NEC-01 ND-500 course](../../Reference-Manuals/500/NEC-01%20-%20ND-500%20course.md)
  (3022/5015 classic interface - NOT octobus).
- This folder: [OCTOBUS-ND100-ND5000-REFERENCE.md](OCTOBUS-ND100-ND5000-REFERENCE.md),
  [SINTRAN-OCTOBUS-MESSAGE-CATALOG.md](SINTRAN-OCTOBUS-MESSAGE-CATALOG.md),
  [OCTOBUS-TEST-PROTOCOL-RE.md](OCTOBUS-TEST-PROTOCOL-RE.md),
  [ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md](ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md),
  and the CARVE-ANSWER-* files.

---

## 1. The two-bus model: Octobus signals, MFbus/MPM carries data

This holds for every type of controller:

- The OCTOBUS is a serial SIGNALLING bus (short messages: idents, kicks,
  emergencies, small multibyte command messages). "The octobus is normally
  not used to transport data." [V] (ND-05.020.01 ch 5;
  also ND-05.017.01 Appendix A.4 "Octobus and memory are used for
  communication and synchronization".)
- Bulk DATA moves over shared memory: the MFbus (an MPM-5-class multiport
  memory bus "with additional features for supporting the Octobus" [V],
  ND-05.020.01 introduction). Controllers are MFbus DMA masters; command
  blocks, message buffers and mailboxes live in shared MFbus/MPM memory.

Every host<->controller conversation therefore has the same shape:

1. Producer builds a command/message block in shared memory.
2. Producer sends a short octobus frame (kick or ident) to wake the consumer.
3. Consumer processes, DMAs data as needed, writes status back into shared
   memory.
4. Consumer sends a short octobus frame back (kick/ident/GIVEINT-style) to
   signal completion.

The ND-100 <-> ND-5000 mailbox (X5ACT / X5FIF, see section 4.2) and the
NUCLEUS kick-table model used by DOMINO controllers (section 4.4) are two
instances of this one pattern.

---

## 2. Station map and device catalog

### 2.1 Octobus station assignments [V]

(ND-05.020.01 Appendix 2 section 2.2 and ND-05.017.01 chapter 3; all octal.)

| Station (octal) | Device |
|---|---|
| 1 | ND-100 / ND-120 CPU (normally bus MASTER, lowest station) |
| 2-7 | MFbus controllers (crate masters; station = "Crate id") |
| 10-13 | SCSI controllers (disk) |
| 14-15 | Matra VME |
| 16-17 | Multifunction communication |
| 20 | Hyperchannel |
| 21-23 | FDDI (fibernet) |
| 24-27 | FPS-5000 |
| 30-33 | Graphic controller |
| 34-67 | Free for expansion |
| 70-76 | ND-5000 CPUs (SINTRAN uses 70B-73B for up to 4 CPUs [NPL-V]) |

Station 0 and 77B are not valid ASSIGNED stations, but neither is a hard
illegal destination: ND-14001 section 4.8.1 puts global devices in range
0-17B (0 nominally included) and the MFbus controller PROBES station 77B
(then downward) when hunting free numbers during crate configuration - so
an emulated fabric must treat 77B as "not present -> Ack 00", never as an
exception [V]. Global (cabled) octobus devices
use stations 0-17B set by thumbwheel; local (in-crate) devices are assigned
77B downward by the MFbus controller at configuration time [V] (ND-14001
section 4.8.1). The apparent conflict with FIXED ND-5000 stations is
resolved by ND-05.017.01 chapter 8 (MFbus Test & Maintenance dialog, page
237): station number (70), POWER FAIL DESTINATION (default 1) and REC.
BROADCAST TYPE (default 0) are written per-slot into NON-VOLATILE MEMORY -
stations are pre-provisioned in NVRAM, not rediscovered at every boot [V].
Those two defaults (PF dest=1, BT=0) are the power-up values of BADAP/WOI. SINTRAN itself uses FIXED station
constants (5STATION = 070B + cpu index) and never discovers stations
dynamically [NPL-V], so an emulator may give the stations their numbers beforehand.

### 2.2 DOMINO controller (DIOC) module types [V]

(ND-820026 Table 1. "Module Number" is hardwired per card and read by the
MFbus controller over MFbus PIO; "Hardware-id" selects the boot image name
PMA-<hwid>-<basic-sw-id>:IMAG.)

| Module no (octal) | Hardware-id | Type |
|---|---|---|
| 5 | VMEI | VME-bus interface |
| 20 | IPI3 | IPI level III disk controller |
| 21 | SCSI | SMDE controller (SCSI disk/tape/optical/streamer) |
| 22 | ETH3 | Ethernet III (LAN) |
| 23 | FPS5 | FPS-5000 controller |
| 24 | TERM | Terminal controller |
| 25 | GRAP | Graphic controller |
| 26 | MFCC | Multifunction comms controller |
| 27 | VMEC | VME-bus controller |
| 30 | DMAC | MF-DMA controller |

Live examples [V] (ND-820026 LIST-CONFIGURATION; ND-814009): SCSI controller
at station 13B module 21B image PMA-SCSI-BDIO; Ethernet III at station 12B
module 22B image PMA-ETH3-TCP; DOMINO SCSI setup examples use stations
10B/11B. One hardware type can run different basic software (ETH3 runs
TCPI / COSM / SIBR images).

Module numbers 6B-76B that are NOT in Table 1 present a plain numeric
hardware-id ("006B" etc., ND-820026-1c page 30).

The TPE OCTOBUS B00 "Get module type" (OMD-0 test protocol command 001AB
area) classifies stations as 1 = Domino controller, 2 = MFBus controller,
3 = ACCP [V - from the disassembly and runs of the TPE program, [OCTOBUS-TEST-PROTOCOL-RE.md](OCTOBUS-TEST-PROTOCOL-RE.md);
these type codes are in no manual].

### 2.3 What every DIOC is made of [V]

(ND-14001 chapters 1-2.) All DOMINO controllers share ONE standard hardware
core; only the device-dependent circuitry differs:

- MC68020 CPU, local DRAM 1/2-8 MB + EPROM (OPCOM firmware, selftest) +
  EEROM.
- OBCON gate array = the OCTObus Adapter (transmit/receive, receive FIFO,
  hardware retry/priority, hardware-decoded emergency codes). The "16x16"
  FIFO depth figure is documented only on the ND-5000 CPU side
  (ND-05.017.01 ch 3.4); the DIOC OBCON FIFO depth is NOT documented -
  TPE OCTOBUS test 3 measures it [I same chip family]. On the DIOC it sits at 68020 I/O addresses FF8080-FF80BF, input
  FIFO at FF80C0-FF80FF, OCINT7 (clear level-7 octobus interrupt) at
  FF810E. Also visible to the 68020: DRAM
  parity/INVP and the breakpoint RAM (ND-14001 2.1.3).
- BADAP gate array = MFbus Adapter (MFA): PIO registers RMT/RMS/RECOL/RDS/
  WMT/WMC/WOI/WDC/WLIM the MFbus controller uses to identify, bound and
  start the card; holds the octobus init parameters (STANO station number,
  PF power-fail destination, BT broadcast type).
- MC68901 MFP (timers + console UART), protection tables, RTC, breakpoint HW.
- Software: OPCOM firmware (PROM) + DOMINOS kernel (enhanced PIOCOS:
  processes, events, buffers, PIRCreateDriver for device interrupt vectors)
  + NUCLEUS message-passing library + the per-type application image.

The ND-5000 side equivalent of OBCON is the OCTC gate array on the ACCP
baby card (MC68000 + OCTC) [V] (ND-05.020.01 ch 5.1.2/5.3). Functionally
the same transmitter/receiver/FIFO block. The ND-100 side card
(PCB 3109/3096, part 324118 "Multiport Line Driver with an Octobus
Controller gate array") carries the same OBCON family chip
[UNCERTAIN - these PCB/part numbers are in no manual in
Reference-Manuals/500].

So there is one common core (68020 + OBCON + BADAP + DOMINOS
+ NUCLEUS) with a small part per device on top.

---

## 3. Frame formats and message types

Full detail: [OCTOBUS-ND100-ND5000-REFERENCE.md](OCTOBUS-ND100-ND5000-REFERENCE.md).

### 3.1 The 16-bit software frame [V]

```
bit:  15 14 | 13..8            | 7 6 5 4 | 3..0 (or 7..0)
      C  B  | DEST(send)/      | E K M S | number / data byte
            | SOURCE(receive)  |         |
```

Decode order: E=1 emergency; K=1 kick (number in low bits); C=1,M=1,S=1 SOMB
(OMD in bits 3:0); C=1,M=1,S=0 EOMB; C=1,E=K=M=0 ident; C=0 data byte.
Primary citation for the decode table: ND-05.017.01 section 3.3.1 (page 57)
- in the text version of ND-05.020.01 the columns of figure 64 are mixed up, do not decode from it. The fabric/hardware rewrites bits 13:8 from destination to source
on delivery. Broadcast (B=1) is legal for emergency [V - explicit,
ND-05.020.01 2.6], FORBIDDEN for kicks and idents [V], and for multibyte
only [UNCERTAIN] - the only sign of it is the unreadable column in that figure; section 2.9
does not mention it, the ND-05.017.01 table shows B=0 on every row, and no code has been seen that uses it.

### 3.2 Wire frame (30 bits) [V]

Priority(4-5 bits, lost-access counter) | Dest(6) | C | B | Source(6) |
Information(8) | Parity(2) | Ack(2). Ack: 00 timeout/not present (15
retries), 01 OK, 10 busy (255 retries), 11 parity error / ambiguous
broadcast. From ND-14001 4.2-4.4 and Figure 32
(page 128): on a BROADCAST, ack 11 = ambiguous response with ZERO retries;
the retry counts are DEFAULTS programmable via the OCTObus Transmitter
Control Register; retransmission is flagged in the Transmit Status
Register; the priority (lost-access) counter resets after a successful
transmission and the LOWEST station number wins arbitration ties. All of
this is hardware; software never sees priority/parity/ack except as status
bits (error / not present / busy). A model only needs to give these status results.

### 3.3 Multibyte message envelope (protocol v5) [V]

SOMB(C,M,S, dest OMD) -> data(source OMD) -> data(byte count N) ->
N x data(payload) -> EOMB(C,M, dest OMD). OMD = "Octobus Message Device"
(ND-05.020.01 terminology). The byte count is ONE data frame, so the HARD
protocol limit is a 255-byte body. ND-05.020.01 5.3.48 says that in
test/init mode the ACCP ignores everything except multibyte to OMD 3, but
the test protocol on OMD 0 is answered
([OCTOBUS-TEST-PROTOCOL-RE.md](OCTOBUS-TEST-PROTOCOL-RE.md)). Either "ignored" does not include OMD 0, or the
answer needs ENABLE KICKS; which is not known.
Known OMD allocations:

| OMD | Consumer | Verified where |
|---|---|---|
| 0 | Octobus Test Protocol responder (every station's firmware) | [V] OCTOBUS-TEST-PROTOCOL-RE.md |
| 3 | ACCP command library (OMDACCP, ND-5000 only) | [NPL-V] |
| 4 | MF-controller message channel (MFOMDNO); also SINTRAN J04 receive side for ACCP Messack/Messnak | [NPL-V] |
| 5OMDNO (dynamic) | SINTRAN's receive OMD, announced to each CPU in the CMSYSPAR body | [NPL-V] |
| other | delivered to the ND-5000 microprogram via AOB (on a CPU station) | [V] |

[UNCERTAIN] A global OMD allocation table (how many exist per station, who
assigns them) is not in any manual found so far. The DOMINO
software guide mentions OMD only in an OPCOM LED diagnostic ("error
connecting to OMD"). OMDs work as mailbox numbers per station, connected at
runtime by each station's software.

### 3.4 Kicks [V]

Kick numbers 1-6 (N100KICK=1 activate, 2 activate, CLRKICK=3, 4 clock,
NUCLEUS=5, IDLEKICK=6); 0 and 7-63 rejected by the ND-5800 microcode
(TRAP_NOTREC report 204B). Kick 5 = "NUCLEUS" is a name in the kick table of the manual
(ND-05.020.01 2.7). The code of SINTRAN uses **kick 1** for NUCLEUS in both directions [V]: it sends
kick 1 (NKSEND -> NKICK -> SKICK; NUCKI=000001; 044600 SAA 1,
[NUCLEUS-PRIMITIVES-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/NUCLEUS-PRIMITIVES-CARVE.md)
section 5.2), and an incoming kick 1 starts DKICK at 044747
([CONKI-KICKENT-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/CONKI-KICKENT-CARVE.md)).

### 3.5 Emergency codes

SINTRAN sends EBIT(200B) OR-ed with the CM*
code: 241B master clear, 242B continue ACCP, 244B terminate ACCP
[NPL-V, PH-P2-OPPSTART CH5CPUPRESENT]. The values are also in ND-14001
Figure 35 (page 130). ND-05.020.01 describes the emergency commands in 5.3.50 Terminate
and 5.3.51 ACCP Reset, without byte values.

The DOMINO hardware-decoded set is 241 RESTART / 242 CONTINUE / 243 STOP /
244 INT7 / 245 RESCOUNT / 376 POWERUP / 377 POWERDOWN (ND-14001 Figure 35).
That these are octal follows from Figure 33: the power-down info field is all ones =
0xFF = 377B.

ND-05.017.01 Appendix A has other values: 361B, 362B, 363B, 364B. 361B octal = 241 DECIMAL, and so on, so
the appendix gives the bytes 0xF1-0xF4, not a misprint of 241B. ND-05.020.01 Figure 66's R-bit table
does not decide it (0xFE/0xFF POWERUP/POWERDOWN already break its R=1 "not
used"). SINTRAN sends the 0xA1 family, so the ACCP must accept it [I - strong]. What the
decoder on the card really matches is not known [OPEN].

Reset timing (ND-05.020.01 5.3.51): on print-A/B ACCPs
RESET is LATCHED and requires a CONTINUE after >= 100 ms; print C+
self-pulses. This is why SINTRAN sends 242B after 241B.

Power messages [V] (ND-14001 section 4.5): OBCON broadcasts power-down
(info=377B) / power-up (info=376B) automatically. Receiver disambiguates by
source station: 1-17B means power fail, 20B-76B means "fatal controller
hardware failure" (same frame, different meaning). ND-14001 Figure 34 draws the power-UP info field as ALL
ZEROS while Figure 35 says 376B; both cannot be right (all-zeros with C=1
would decode as an ident; 0xFE fits the hardware-decoded family) - likely
a drawing error [I].

---

## 4. How each CPU talks to devices

### 4.1 ND-100 side (SINTRAN III) [NPL-V + disassembly]

Hardware: octobus interface card at IOX 100400 (+0 input FIFO read, +2 input
status incl. static own-station readback bits 13:8, +3 input control, +5
transmit frame write, +6 output status bit 3 = ready, +7 output control),
idents 40B (receive) / 41B (transmit) on level 13, EVENT-latched interrupt
FFs, IDENT clears request AND enable. Full maps:
[OCTOBUS-ND100-ND5000-REFERENCE.md](OCTOBUS-ND100-ND5000-REFERENCE.md) and
[CARVE-ANSWER-OCTOBUS-STATION-NUMBER-2026-07-18.md](CARVE-ANSWER-OCTOBUS-STATION-NUMBER-2026-07-18.md).

Driver structure (OCSTART, PH-P2-OPPSTART) [NPL-V]: per-interface CENTRY
tables - 16 OMD entries, 16 kick entries, per-source-station ident entries,
each an (OLINK, DLEVE, DFADD) triplet linking to level 10/11/12 drivers.
Receive dispatch (SOCTO / 5OMBREAD) routes by frame type + source station.
Send paths: SKICK (kick/ident single frames), MBSEND (multibyte builder from
an LMFIELD descriptor: MOCTSTATION, MOCTOMD, MBROADCAST, MMSGLENGTH,
MCOMMAND, MDP1...). Details:
[SINTRAN-OCTOBUS-MESSAGE-CATALOG.md](SINTRAN-OCTOBUS-MESSAGE-CATALOG.md).

What SINTRAN sends to stations that are not CPUs [NPL-V, and the code of version L07]:
- MFPREPARE: CMSYSPAR|N100IDENT multibyte to EVERY MF-controller station
  2-6 unconditionally at 5PIT bring-up, on OMD 4 (MFOMDNO = the MF
  controller's RECEIVE OMD; OMD 4 is the ND-100 -> MF direction ONLY).
  The body is 0E 01 <5OMDNO> - byte 2 announces SINTRAN's own
  runtime-allocated receive OMD (5OMDNO, NOT a constant; allocated by
  CONOMD). Absent controllers simply time out (Ack=00);
  5OMBREAD DISCARDS an MFACK reply from an MF station and does not note that the station is alive - SINTRAN cannot distinguish absent from silent MF
  stations. If CONOMD fails at 5PIT, MFPREPARE never runs
  (it waits in WT12, 147273).
- MF -> host error records arrive at STATION 1 on OMD = 5OMDNO (never on
  OMD 4); SEC codes 20B/30B/31B/50B/51B/77B logged via 9FLER. On L07 the
  host's MFACK reply takes its destination station from a
  cell that holds the received byte count, and is only sent for lengths 2..6 (147207-147220) [V bytes]. Why is
  not known [OPEN].
- Bring-up order ([SINTRAN-OCTOBUS-MESSAGE-CATALOG.md](SINTRAN-OCTOBUS-MESSAGE-CATALOG.md) 6.1-6.3): a cold SINTR probes the octobus CARD by
  IOXT, then sends emergencies 241B/242B to SAMSON stations ONLY; SCSI
  stations 10B-13B receive NOTHING from SINTRAN at bring-up.
- BDIO - the DOMINO block-device driver in the kernel [NPL-V]: STRBDIO/REBDIO
  (MP-P2-DISK-START.NPL line ~315, addr 073633B) is a level-12 routine that
  builds a BDIO function-167B message (size 70B) and sends it via the
  NUCLEUS write primitive NKWRI to the DOMINO datafield DOMDF, then waits
  (WT12); REBDIO handles completion and HSTAT BDIO errors. The
  MTRANS-for-DOMINO path converts ND-100 addresses to DOMINO form (DMYAD,
  bit-31 flag). Disk-type code 5DSKC selects the path: 0 = SMD/SCSI-100
  (internal 3201 driver, IP-P2-SCSI-*), 1 = DOMINO (DP-P2-VARIABLES).
  So octobus-attached SCSI (stations 10-13B) has NO dedicated driver -
  it rides the generic BDIO + NUCLEUS + octobus-kick stack. NUCLEUS itself
  is partly in-image: server segments 104/105-NKSE + 106/107-NKNA, started
  by NUCST (PH-P2-OPPSTART); primitives NKSEND=042171B, NKGETINFO=043672B,
  NCALL=050407B, ENKIC=047526B (SYMBOL-1-LIST, L07). The terminal driver
  also emits NUCLEUS kicks (MP-P2-TERM-DRIV NKSEND call, MTAD level 2).
  The
  controller-side firmware (PROMAN boot
  images, BOPCOM server body, DOMINOS, PMA-*-* images) is not in the kernel, and has not been found. ND-814009: MAGTP cannot be used
  with a DOMINO SCSI tape [V].

### 4.2 ND-5000 side (SAMSON CPU + ACCP) [V/NPL-V/MC-V]

- ACCP baby card (MC68000 + OCTC). Octobus frames to a CPU station arrive
  at the ACCP; kicks, idents and multibyte to OMD != 0,3 are forwarded RAW
  to the microprogram via AOB (with ATRAP/OMESS flags); OMD 0 (test
  protocol) and OMD 3 (ACCP command library: selftest, CS load, LPARP/VPARP,
  start/stop micro, CMCPURES, ENABLE/DISABLE KICKS...) are consumed by the
  ACCP itself. Microprogram sends by writing AIB; with kicks enabled the
  word goes to the wire unmodified.
- Data path is the MPM mailbox, not the bus: SINTRAN activates the CPU by
  writing 0 to X5ACT (plain shared-memory write, no IOX, no MAR); the
  octobus kick 1 is only the preempt path. Answers come back through the
  X5FIF ring plus a GIVEINT frame built from the announced 5OMDNO. Full
  model: [CARVE-ANSWER-OCTOBUS-MAILBOX-ACTIVATION-2026-07-19.md](CARVE-ANSWER-OCTOBUS-MAILBOX-ACTIVATION-2026-07-19.md)
  and [CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md](CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md).
- Presence: a SAMSON is "alive" only after the ACCP MFACKs the CMSYSPAR
  multibyte (5OMBREAD sets 5ALIVE) [NPL-V].

### 4.3 Classic ND-500-II [V]

The interface to the ND-500-II CPU is not octobus: it uses the 3022 (ND-100) +
5015 (ND-500) parallel interface (RMAR/RSTA/RCON/MCLR/TERM/TAG registers;
NEC-01 chapter 3). But ND-14001 page 123 says that the octobus cable "is
used to connect MFbus banks, ND-100 and ND-500 model II to the OCTObus", so
a model II is attached to the octobus in DOMINO configurations. Its NUCLEUS
"fast calls" run in the ND-100 at level 12 instead of being microcoded
(ND-820026.1 section 6).

### 4.4 DOMINO controllers (the generalized device model) [V]

Boot (PROMAN, an ND-100 SINTRAN RT program; ND-820026 section 2.6):
hard reset -> EchoTest -> IdentY (ident + selftest status) -> Stop ->
loop { SetBxP (set mailbox pointer), BxDoLd (download image block via the
MFbus-memory mailbox) } -> RegMod (set start PC) -> Go-On -> watchdog.
The bytes of the boot protocol are not in the manuals, but what it looks like from outside is
(ND-820026.1): the reset state machine has preboot (EPROM) and postboot
(standard + device) selftests plus "aborted"/WAITCONT states awaiting an
OPCOM command (2.6 flowchart; test numbers/names in Appendix B); SetBxP
has an ACK/NAK reply with error codes and a timeout-0 convention (ERS
105027B "Unable to set mailbox for controller ... Opcom NAK-error code
('0' means timeout)"); the boot event ladder is ERS 105042B-105045B
(booting started / rebooting / started / selftest status incl. CPU type,
sw-part versions, failed-test lists) plus DOMINOS fatal events
6000B-6007B; OPCOM LED flash patterns diagnose octobus-level failures
incl. "error connecting to OMD"; the DOMINO Monitor reaches OPCOM via
ASYL/SERVER/MAILBOX paths (USE-MAILBOX "MF page number for mailbox: 400B",
SET-DOPCOM-PARAMETERS).

Crate configuration (ND-14001 sections 4.8-4.8.1, which give the registers and the sequence):
phase I = global-node auto-init + master selection (lowest station);
phase II = the CONFIGURATOR (not necessarily the master) broadcasts
"Identify yourself"; the MFbus controller with the HIGHEST station number
configures its crate first. Per slot: read RMT module type (RMT=0 =
empty slot); probe station 77B then downward for a free number; assign
station / power-fail dest / broadcast type via TWO consecutive WOI writes
to slot address + 10B; start the node by writing 1 to MASTA bit 7 at
slot+4B, which GENERATES the OBRES reset signal - after which the node
answers. Then "Finish", and
the next-highest MFbus controller proceeds. Slot addressing: slot*2 forms
the upper address digits (worked example ND-14001 page 136).

Runtime (NUCLEUS; ND-820026 sections 6-7): ports + messages + send
references living in shared MPM ("the NUCLEUS kernel": master block,
descriptor table, hash array, KICK TABLE indexed by octobus station number,
buffer area; TSET/MFbus-semaphore locking). nkSend to a port owned by a
remote processor queues the message in shared memory and emits an octobus
KICK to the port's KICK DEST station; the remote scheduler wakes the
owning process. The kick number is 1 in both directions (section 3.4) [V]. Completion flows back the same way to the message's home port. On the
ND-5000 nkMove/nkSend/nkReceive/nkGetInfo are microcoded; slow calls
always run in the ND-100. In ND-820026's masterblock
display "only descriptor array and kick table have meaning".

SCSI specifically (ND-814009): SINTRAN file system -> pool (BDIO program)
-> PMA-SCSI-BDIO image on the DIOC -> SCSI bus. Device binding = octobus
station + SCSI device no + LUN in DDS-DEVICES:CNFG (DP-SERVICE program) -
how SINTRAN finds the port is in
[DOMDF-INITIALIZER-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/DOMDF-INITIALIZER-CARVE.md).
ND-814009 also has the error codes that the host sees: status tables tape 104701B-104777B, disk/DOMINO
104601B-104677B and 105301B-105377B, incl. 105314B "Missing DOMINO
heartbeat, controller aborted" and 105312B/105313B DOMINO init status.
Tape access library documents the async pattern: taOpen (NUCLEUS
connection), taReserve/read/write (send message, get OpId, return
immediately), tarStatus (collect completion from the returned message).
The record that SINTRAN sends for a disk transfer is known from the kernel code (section 6). What the controller does with it, and the tape and other
SCSI records, are in no manual found so far [OPEN].

---

## 5. Communication-mechanism matrix (summary)

| Mechanism | ND-100 <-> ND-5000 CPU | ND-100 <-> DIOC (SCSI etc.) | ND-5000 <-> DIOC | MF controller |
|---|---|---|---|---|
| Discovery | fixed stations, CMSYSPAR handshake, 5ALIVE [NPL-V] | PROMAN via MFbus RMT + IdentY [V] | via NUCLEUS ports [V] | crate master, station=crate id [V] |
| Doorbell in | X5ACT:=0 memory write; kick 1 preempt [NPL-V] | NUCLEUS kick 1 in both directions [V] | NUCLEUS kick, microcoded fast calls [V] | CMSYSPAR/ident [NPL-V] |
| Command block | X5BEX chain + X5FIF ring in MPM [NPL-V/MC-V] | NUCLEUS message in MPM [V] | NUCLEUS message in MPM [V] | multibyte OMD 4 [NPL-V] |
| Completion | X5FIF insert + GIVEINT frame [MC-V] | NUCLEUS reply message + kick 1 [V] | same | error record to station 1 on 5OMDNO; host MFACK with an odd destination on L07 (section 4.1) |
| Bulk data | MPM window (Port B) | controller MFbus DMA | controller MFbus DMA | n/a |
| Maintenance | OMD-3 ACCP library [V] | OMD-0 test protocol + OPCOM/Monitor mailbox [V] | - | OMD-0 [V] |

---

## 6. What SINTRAN sends to a DOMINO disk [V]

From the code of SINTRAN III version L07. The full listings are in
[domino-nucleus-io](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/README.md).

- **Functions** of BDIO: 166B read, 167B write, 213B compare. They go through the datafield DOMDF (041064B) and the NUCLEUS write primitive NKWRI
  ([BDIO-DOMINO-DRIVER-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/BDIO-DOMINO-DRIVER-CARVE.md)).
- **Address**: DCNVA gives `((addr - ADRZERO<<10) << 1) | bit31`. Outside the multiport memory it returns -3.
- **Length**: DNRPG pages of 2000B words. The sector is the double word DSTBL.
- **Completion** in REBDIO: DSSTS = (0,0) is success. The status codes 104031B, 104651B and 104622B give HSTAT -5, any other error gives -4 and the
  SINTRAN error 1662B. Names for the status codes are in ND-814009 (104601B-104677B, 105301B-105377B).
- **NUCLEUS structures**: a master block, descriptors of 40B words (a port has the KICK DEST station at +20B), and a kick table with entries of 14B words.
  The lock value of TSET is 070000B ([NUCLEUS-PRIMITIVES-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/NUCLEUS-PRIMITIVES-CARVE.md)).
- **The unit** is bound through a named port per pool. The datafields are filled by the file system at first use, with MON 347B
  ([DOMDF-INITIALIZER-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/DOMDF-INITIALIZER-CARVE.md)).
- **The NUCLEUS server** in segment 105 is compiled PLANC; its dispatcher is at 037033B, functions 1 to 14B
  ([NKSE-SERVER-INTERIOR-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/NKSE-SERVER-INTERIOR-CARVE.md)).
- **PROMAN** does not run at the start of the system on the L07 disk that was examined, so the stations 10B-13B get no boot traffic
  ([PROMAN-AUTORUN-RECON.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/PROMAN-AUTORUN-RECON.md)).

---

## 7. What a model of the octobus must do

- **The bus and the station are separate.** The bus carries 16-bit frames, changes the destination station to the source station on delivery, and gives the acknowledge: 01 OK, 00 not present, 10
  busy, 11 parity error. A frame to station 77B, or to any station that is not there, gives "not present".
- **Frames to station 0 or to the own station** come back at once.
- **Busy depends on the receiver's input FIFO.** The sender tries again.
- **A station puts one multibyte message together at a time.** Data frames (C=0) have no OMD, so the OMD is the one from SOMB. The source station must be kept with the message, because the answer
  goes there. At most 255 bytes.
- **Each station has up to 16 OMDs.** OMD 0 is the test protocol, which every station answers. The ND-5000's ACCP takes OMD 0 and 3 itself and passes the rest to the microprogram.
- **After TERMINATE the ACCP still answers OMD 0 and 3**, but kicks, idents and other messages are dropped until CONTINUE (242B), or until the microprogram is started.
- **The lock word X5SEM and the NUCLEUS LOCK are shared by all CPUs.** A take of the lock must be one operation for all of them, also for the TSET instruction of the ND-100.
- **With more than one ND-5000**, every CPU has its own station (70B-73B) and its own part of the mailbox (X500DF + n*200B), and reacts only to writes to its own X5ACT.
- **MFbus controllers**: SINTRAN sends CMSYSPAR to the stations 2-6 in every start. A station that is not configured as an MFbus controller must not answer on OMD 4. An error record from a controller goes to
  station 1 on the OMD that was given in the CMSYSPAR body (5OMDNO).
- **SCSI controllers** (stations 10B-13B) get no frames from SINTRAN during the start.

---

## 8. Not known

1. What the ACCP's hardware decoder matches for the emergency codes: 241B or 361B (section 3.5).
2. The six broadcast-type (BT) encodings. Named in several places and listed in none: broadcast destination
   = "one of six station types" (ND-05.020.01 page 331); module-type field
   = "class of module accessible in broadcast mode" (ND-14001 ch 3); BT is
   written with the second WOI byte (ND-14001 3.6); the receiver default is BT = 0
   (ND-05.017.01 ch 8).
3. How OMD numbers are given out, other than 0, 3, 4 and 5OMDNO (section 3.3).
4. The bytes of the PROMAN/OPCOM boot protocol, and the controller firmware (PMA-*-*), which has not been found.
5. The meaning on the station side of the test-protocol register functions
   0/2/6 (read) and 3/5/7 (write).
6. The field values of Get-Domino-Information on real cards (processor type,
   OPCOM version, compile time).
7. What runs on octobus interrupt levels 10 and 11 in SINTRAN. OCSTART
   connects them; no user of them has been found.
8. Why L07 takes the destination of MFACK from the cell with the byte count (section 4.1).
9. Where the part numbers of the ND-100 octobus card (3109/3096, 324118) come from: they are in no manual in Reference-Manuals/500.

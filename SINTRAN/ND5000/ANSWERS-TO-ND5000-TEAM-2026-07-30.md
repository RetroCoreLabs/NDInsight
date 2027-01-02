# The ACCP and its surroundings: receiving frames, the CPU model, MFbus controllers and the station number

How the ACCP firmware (card ND-324716, PCB 5616, `Installation/Communication/OctobusAccp/eprom/octo.bin`) takes frames from the octobus, where it gets the CPU model and its station
number, what it does when no MFbus controller answers, and what the octobus traffic at a start of SINTRAN looks like. Addresses are ROM addresses. What the firmware does was
seen with it running in the RetroCore emulator of the card.

---

## 1. Receiving frames

- **The receive interrupt (`0x510`, level 3) takes exactly ONE frame per interrupt.** A ten-frame message needs **ten separate interrupts**. An emulator must present the interrupt
  again as soon as it can be taken, also when a source with a higher level (the DUART, level 5) is active at the same time. An emulator that looks at the interrupts only now and then loses frames.
- **`MFCRECEIVE` @`0x14B4` gives up after 10000 poll iterations.** Frames that come later are lost.
- The firmware clears the record of a message when it is complete, and sets up all 64 per-station records and 16 registration entries again at
  `0xF4E6`. A memory dump taken later shows nothing of the message.

A complete message in its buffer has the data area `00 02 80 05 06 00 08 A1 A2 A3 A4` for a six-byte reply; the payload is copied to `0x001131E6`.

The receive path is `0x786C`, reading **`0x880000`** when `0x660001` **bit 2** is set, and the message is put together at `0x6C02`.

### The routine at `0x6C0` is the other direction

```
0698  movea.l #0x00660000,A0      ; status base
069E  movea.l #0x00770004,A1      ; octobus TRANSMIT data register
...
06FE  move.w (0x00440000).l,(A1)  ; read the data port, WRITE it to 0x770004
```

The CPU writes a word to AIB (`0x440000`), and the ACCP sends it on the octobus. `0x6C0` is a subroutine called from `0x4F4` (interrupt level 2) and `0x6AA` (level 4), not from
level 3: IRQ3 = `0x510`, IRQ4 = `0x694`.

So a word that the CPU writes to AIB may go straight out on the octobus, without being read as data by the ACCP.

---

## 2. The CPU model

The ACCP derives a model **class** from its signature matrix, the sixteen reads of `0x220000`. With all of them zero the class is 3.

| Class | Accepted models |
|---|---|
| 1 | `0x5200` |
| 2 | `0x5400`, `0x5500`, `0x5700` |
| 3 | `0x5800`, `0x5900` |

The model itself comes from the **MFbus controller**, where it is a configured value, set with the MFbus Controller Maintenance program (ND-820026). The firmware says so in its error text:
`MFbus controller has incorrect CPU model setting.` The ACCP passes it on and checks it against the class. In an emulator without an MFbus controller it must be a setting.

The microcode has the model in another way: in control-store word 7, with the version in word 1. The two ways use different codes for the model, see
[ANSWER-CPU-MODEL-ENCODINGS-2026-07-30.md](ANSWER-CPU-MODEL-ENCODINGS-2026-07-30.md).

**To test the reply, use ND-5900 (digit 9).** `0x5800` is the default that the firmware writes to `0x001131F8` at `0x11DA` before
it compares anything, so a console that says ND-5800 does not show that the reply was read. `0x5900` comes only from a reply that was read. The digits 2, 4, 5 and 7 must be refused when the class is 3.

---

## 3. MFbus controllers

What an MFbus controller does, from ND-14001 chapter 3 and section 4.8.1:

- reads each slot's RMT register to find populated slots
- writes **WOI** twice to assign the octobus station number, power-fail handler and broadcast type
- writes bit 7 of MASTA at slot+4 octal to start the node
- loads the limit RAMs with each card's legal MFbus address window
- holds the configured CPU model

**With no MFbus controller the ACCP still starts.** It asks the stations 2 to 7 once, with **36 frames** in all, waits at most 10000 poll iterations each time, prints the message, and goes on to the `ACCP:`
prompt. The CPU model is then ND-5800.

There is no manual for the MFbus controller. What exists:

- **ND-14001 chapter 3** specifies the registers that every module must
  have, with the controller side (section 3.5) and the DOMINO-processor side (3.6).
- **ND-14001 Figure 22** (printed page 78) marks which blocks are standard
  and which depend on the device.
- Two documents are cited but have not been found: the **"OCTObus Protocol Specification"** (cited four
  times by ND-14001, with no ND number) and the **"Octobus Driver Programming Guide, DVT,
  15 Oct 1986"** (cited by ND-05.017.01 chapter 8).
- ND-820026 has a listing of a real configuration,
  e.g. `SLOT 11 : Crate id 3 Octobus station 13B ---> SCSI CONTROLLER`.

---

## 4. The station number at `0x900001`

In a correctly configured system the scan of stations 2 to 7 does not run, because the controller has already given the card its number.

ND-14001 section 4.8.1 gives **local** octobus nodes (MFbus backwiring, where the ACCP is) numbers
from **77 octal downwards to 20 octal**. The firmware masks
`0x900001` with **`0x1F`** at `0x1260`, so only **20 octal through 37 octal** can be given there. 20 octal (16 decimal) is the lowest legal local station. Station 1 is the ND-120 CPU.

---

## 5. AFLAG bits 7 and 8

They are data fault and instruction fault from the memory management, and are reached only through
`TRAP_DFC` (data fault) and `TRAP_NDF` -> `TRAP_IFC` / `TRAP_NIF` (instruction fault). Work with the octobus and the ACCP does not need them. See
[ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md](ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md).

---

## 6. The octobus traffic at a start of SINTRAN

Seen with SINTRAN and an emulated ND-5000 station in the RetroCore emulator: 149 commands, all answered, among them 128 `LCS0` control-store
loads and 4 `DUC0` checksum dumps.

- **The answer to `LSYSPAR` comes on another OMD than the command.** It goes to the
  reply-to OMD in the message body (`message[4]` = 5OMDNO). `5OMBREAD` sets
  `CPUAVAILABLE.5ALIVE` only for an answer that arrives there.
- **`ALIVE(037B)` refused with `err=7` before `STAMIC0` is correct.** 037B asks whether the
  microprogram is running, and at that point it is not.
- **SINTRAN sends a 244B (TERMINATE) in a normal start**, after the first three commands have all been answered (16B, 60B, 16B). It is not a sign of a timeout. Afterwards the station must take kicks
  again when the microprogram is started (`STAMIC0`, `CONTMIC` or `RESTMIC`).

---

## Related documents

- [ACCP-COMPLETE-REFERENCE.md](ACCP-COMPLETE-REFERENCE.md) part 4 - the interface between the ACCP and the CPU; part 5 - the signature matrix
- [ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md](ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md) - the CPU side
- [OCTOBUS-OBCON-PROTOCOL-AND-ACCP-DRIVER-2026-07-27.md](OCTOBUS-OBCON-PROTOCOL-AND-ACCP-DRIVER-2026-07-27.md) - the octobus protocol and the ACCP's driver
- [DOMINO-DIOC-GENERIC-CONTROLLER-ARCHITECTURE-2026-07-28.md](DOMINO-DIOC-GENERIC-CONTROLLER-ARCHITECTURE-2026-07-28.md) - what ND-14001 says about building a controller

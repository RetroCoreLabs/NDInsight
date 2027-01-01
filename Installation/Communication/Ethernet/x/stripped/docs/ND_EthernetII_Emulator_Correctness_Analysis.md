# ND Ethernet II: doorbells, interrupts and MFP set-up of the production firmware

How interrupts and doorbells go between the ND-100 interface, the 68000, the MC68901 MFP and the Am7990
LANCE when the production ENCOS firmware runs, and what an emulator must do for it. The wiring behind
this is in [EthII-interrupt-clock-netlist.md](../../../Schema/Analysis/EthII-interrupt-clock-netlist.md).

**Sources:**
- The production ENCOS firmware `encos-ser-all-banks-68k.bin`
  (see [ND_EthernetII_68000_Firmware_COMPLETE.md](ND_EthernetII_68000_Firmware_COMPLETE.md)).
- Manual ND-12.055.1 EN, Ethernet II Controller.

**Confidence tags:** [C]=confirmed from disassembly/manual, [H]=hypothesis, not traced on a running card.

---

## 1. Basic wiring [C]

| Area | Finding |
|------|---------|
| MFP register decode | The registers are on odd addresses: register = (offset)>>1. Offset 0x17 -> reg 11 = VR. Firmware `move.b #0x40,(0xEF00D7)` -> VR=0x40. |
| MFP vector formula | `(VR&0xF0)\|channel`. The firmware vector table confirms the targets: 0x114 (ch5=Timer C) -> `rtc_timer_isr` 0x3A68; 0x138 (ch14=GPIP6) -> `nd_host_interrupt_handler` 0x250E; 0x78 (OPCOM) -> 0x1B00. |
| Interrupt levels | LANCE=2, MFP=3, console=4, parity=5, OPCOM=6, power=7 (manual, section "68000 Interrupt Levels"). |
| LANCE byte order | The LANCE register port and its DMA are big-endian as seen from the 68000. |
| ND interrupt / OPCOM | Control Word bit2 -> GPIP6 -> level 3 vector 0x4E. Bit3 -> level 6 OPCOM. |

---

## 2. The SCIP doorbell: any write raises INT12 [C]

Manual, I/O map: `EF0080 - EF009F | SCIP | W`. SCIP section: *"Using this address range
results in an interrupt on level 12 to the ND-100."* The trigger is the **act of writing**
(Status Change In PIOC) - independent of value, byte lane, or the EF01xx mirror.

The production firmware rings it at 0xEF0080, or at the EF0180 mirror that resolves to it:

| Firmware routine | 68K addr | Instruction | Address and value |
|------------------|----------|-------------|------------------------|
| `post_and_signal_nd100_scip` | 0x1A48 | `move.b #1,(0xEF0080)` | 0xEF0080, direct, value 1 |
| xmsg postbox producer | 0xEACC | `clr.w (0xEF0180)` | mirror -> 0xEF0080/81, value 0 |
| (two more SCIP writers) | 0x224C, 0x249A | `...(0xEF0080)` | 0xEF0080, direct |

An emulator that only accepts some of these writes (for example only non-zero values, or only the
mirror address) drops doorbells of the production firmware, and ENNS0 then waits for ever.

```mermaid
sequenceDiagram
    participant FW as 68000 firmware
    participant IO as Card I/O (0xEF0080)
    participant ND as ND-100
    FW->>IO: move.b #1,(0xEF0080)  (post_and_signal 0x1A48)
    IO->>ND: INT12 (level 12)
    FW->>IO: clr.w (0xEF0180)  (xmsg postbox 0xEACC, value 0)
    Note over IO: mirror resolves to 0xEF0080/81
    IO->>ND: INT12 (level 12)
```

The ND diagnostic TPE ETHERNET-TWO loads a different firmware, which uses this range in its own way: its
tests 5 and 6 seem to poll the MFP GPIP register through 0xEF0080 [H]. The manual gives the range as
write-only.

---

## 3. The timer interrupt is MFP Timer C on level 3 [C]

The RTC of the production firmware is the **MFP Timer C** -> level 3 vectored -> vector 0x45 ->
`rtc_timer_isr` (0x3A68). This follows from the firmware vector table (0x114 -> 0x3A68) and
`init_mfp_registers` (0x396A), which programs TCDCR=0x50 (Timer C /100), TCDR=0xF4, and
enables Timer C in IERB (0xA0). The **level-5 autovector** (address 0x74) points
to a stub (0x1F56), not a timer ISR. The card has no other timer device: 0xEF0140 and 0xEF0160 are
mirrors of the memory-error registers (netlist section 3).

---

## 4. The manual gives the MFP vectors in octal [C]

116 octal = 0x4E, 105 octal = 0x45, 107 octal = 0x47, 117 octal = 0x4F - all
equal `VR(0x40) | channel`, the standard MC68901 formula the firmware relies on. Read as decimal,
116 would be 0x74 and GPIP6 would go to the wrong handler (the firmware installs GPIP6 at vector
**0x4E**).

---

## 5. Production and diagnostic firmware have different addresses [C]

The production MFP init is `init_mfp_registers` at **0x396A**, called from `reset_entry` at 0x1DA0. It
runs on cold boot and programs VR=0x40, IERA/IERB, IMRA/IMRB and starts Timer C. The addresses 0x25F0
(MFP init), 0x30CA and 0x2598 (timer init) belong to the **diagnostic** firmware.

---

## 6. Only OPCOM can wake the card after boot [C]

`reset_entry` ends in `stop #0x2500` (SR = supervisor, IPL 5). At IPL 5 only level 6
(OPCOM) or level 7 (power) can wake the 68000 - a level-3 ND-interrupt (GPIP6) cannot. So
the ND-100 **must** wake the 68000 out of the boot STOP with **OPCOM** (Control Word bit 3),
not the ND-interrupt bit (bit 2).

---

## 7. MFP programming reference (from init_mfp_registers, 0x396A) [C]

Base 0xEF00C0, odd-address registers (offset = 2*regnum+1):

| Reg | Offset | Value | MC68901 register | Effect |
|-----|--------|-------|------------------|--------|
| 1 | 0x03 | 0x00 | AER | active edge = low |
| 2 | 0x05 | 0x00 | DDR | all GPIP inputs |
| 3 | 0x07 | 0xC0 | IERA | enable GPIP7 + GPIP6 |
| 4 | 0x09 | 0xA0 | IERB | enable GPIP5 + Timer C |
| 9 | 0x13 | 0xC0 | IMRA | unmask GPIP7 + GPIP6 |
| 10 | 0x15 | 0x80 | IMRB | unmask GPIP5 (Timer C masked until firmware unmasks) |
| 11 | 0x17 | 0x40 | VR | vector base 0x40, auto-EOI |
| 14 | 0x1D | 0x50 | TCDCR | Timer C prescale /100 (RTC) |
| 17 | 0x23 | 0xF4 | TCDR | Timer C reload = 244 |

MFP vector map (VR=0x40): GPIP6/ND-100 = 0x4E; GPIP7/write-viol = 0x4F; GPIP5/LANCE-err =
0x47; Timer C/RTC = 0x45; USART RxFull/RxErr/TxEmpty/TxErr = 0x4C/0x4B/0x4A/0x49.

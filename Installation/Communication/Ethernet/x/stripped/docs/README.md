# ND Ethernet II (PCB 3094) - 68000 Firmware RE Documentation

**Reverse-engineering documentation for the ENCOS 68000 firmware (`../encos-ser-all-banks-68k.bin`) and the RetroCore emulator work built on it.**

Read order: start with the QuickMap, use COMPLETE as the reference.

---

## Files

| File | Contents |
|------|----------|
| [ND_EthernetII_68000_Firmware_COMPLETE.md](ND_EthernetII_68000_Firmware_COMPLETE.md) | **The authoritative complete firmware reference** - intended to be sufficient to re-implement the controller. All 116 functions and data globals named. |
| [ND_EthernetII_68000_Firmware_QuickMap.md](ND_EthernetII_68000_Firmware_QuickMap.md) | Condensed quick map of the firmware (entry points, tables, ISRs) |
| [ND_EthernetII_68000_Firmware_ReverseEngineering.md](ND_EthernetII_68000_Firmware_ReverseEngineering.md) | The first-pass RE document - superseded in places by COMPLETE (kept for provenance; its header lists what was later resolved) |
| [ENNS0-PRKEY-FIRMWARE-FIXPOINT-2026-07-23.md](ENNS0-PRKEY-FIRMWARE-FIXPOINT-2026-07-23.md) | Where the firmware writes PRKEY when the network server starts, and why the 68000 must really be reset |
| [ND_EthernetII_Emulator_Correctness_Analysis.md](ND_EthernetII_Emulator_Correctness_Analysis.md) | Doorbells, interrupts and MFP set-up of the production firmware, and what an emulator must do for it |

---

**Parent:** [../README.md](../README.md) - the stripped firmware binaries and BPUN container analysis
**Sibling:** [../protocode/](../protocode/README.md) - C# behavioral model of the firmware

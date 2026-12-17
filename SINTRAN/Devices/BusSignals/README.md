# ND-100 Bus Signals

Reference material for the physical bus of the ND-100/ND-110/ND-120 shared backplane.

## Moved to LOKI

The design documents of the LOKI controller card that used to live here are kept in the
**LOKI** repository (RetroCoreLabs/LOKI). LOKI has since split both of these into its
[docs/](https://github.com/RetroCoreLabs/LOKI/tree/main/docs) pages (start with `HARDWARE.md`):

- `CONTROLLER-DESIGN.md` - the LOKI multi-device controller card (Olimex RP2350-PICO2-BB48R):
  architecture, pin allocation, PIO state machines, power, design reasoning
- `SCHEMATIC-CAPTURE.md` - schematic capture reference: designators, net names, per-IC pin
  tables, connector net assignments, PCB stackup, part numbers

The card's KiCad project is in LOKI too, under `hardware/kicad/controller/`.

## Contents (stays here)

- `ND-100-IO-ND-06.016.01_NORD-100_Input_Output_System_1980.pdf` - the original Norsk Data
  I/O System manual (OCR text: `Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.md`)
- [ND-100-BUS-C-CONNECTOR.md](ND-100-BUS-C-CONNECTOR.md) - complete C connector (ND-BUS) signal
  reference: DIN 41612 pinout, all 60 logic signals, ND-120 driver/receiver ICs, bus cycle
  protocols, daisy chains, 5V/3.3V level shifting
- [ND-120-CPU-A-PLUG.md](ND-120-CPU-A-PLUG.md) - the ND-120 CPU card's own A connector (not a bus): operator
  panel buttons and key, panel lamps, console RS-232 / current loop and supplies, read pin by pin from
  ND print 3202N sheet 2; every statement marked READ / INFERRED / OPEN
- [ND-100-BUS-TERMINATION.md](ND-100-BUS-TERMINATION.md) - ND's 1988 sheet on how every bus line
  is terminated on the backplane: values, supply, resting voltage, full C connector pin table
- [ND-100-BUS-CYCLES.md](ND-100-BUS-CYCLES.md) - every ND-100 bus cycle (allocation, IOX in/out, IDENT,
  DMA read/write, timeout) step by step from ND-06.016.01, with timing and sequence diagrams
- [3207-BUS-INTERFACE.md](3207-BUS-INTERFACE.md) - how the real ND-100 SCSI/floppy card 3207 talks to the
  bus, read gate by gate from the ND-Schematics drawings (SCSI side, sheets 20-24), as a reference for the
  LOKI FPGA bus interface; every statement marked READ / INFERRED / OPEN
- [ND-Compact-Backwiring/](ND-Compact-Backwiring/README.md) - photos of an ND Compact backplane
  board (ND print 324409), connector side and solder/backwiring side (PL1..PL12)
- [Olimex-rp2350/](Olimex-rp2350/) - Olimex RP2350-PICO2-BB48R and Raspberry Pi datasheets
  and pinout reference
- [Backplane-Kicad/](Backplane-Kicad/README.md) - third-party backplane KiCad reference design
  (RetroBrew Computers "ECB Backplane-4", same DIN 41612 connector family as the ND-100 bus)

## Source Data

Signal data extracted from: `ND-120 Commands.xlsx` (sheets: C-BUS, C-PLUG (ND-BUS), Signal Names)

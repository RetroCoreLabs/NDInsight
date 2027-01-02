# ND-5000 (SAMSON) Documentation Index

Documentation for the ND-5000 generation: the SAMSON CPUs, the Octobus, the ACCP access
module, the ND-5800 microcode, and how the ND-100 and the ND-5000 work together.

Evidence marking used in the documents: [V] = verified in bytes or in a run, [I] =
interpretation/inference, [C] = contradiction, [UNCERTAIN] or [OPEN] = not known.

## The octobus

1. **[OCTOBUS-ND100-ND5000-REFERENCE.md](OCTOBUS-ND100-ND5000-REFERENCE.md)** -
   START HERE. The protocol: the frame format
   (C=15, B=14, station=13:8, E/K/M/S=7/6/5/4), CM* command codes,
   emergencies, kick numbers 1-6, and the idents (40B/41B level 13).
2. **[OCTOBUS-DEVICE-CONTROLLERS-ANALYSIS-AND-EMULATION-PLAN-2026-07-19.md](OCTOBUS-DEVICE-CONTROLLERS-ANALYSIS-AND-EMULATION-PLAN-2026-07-19.md)** -
   All types of octobus device: the station map, the DOMINO controller modules, the MFbus
   controllers, how each CPU talks to them (the octobus signals, the MFbus memory carries the data), what
   SINTRAN sends to a DOMINO disk, and what a model of the octobus must do.
3. **[OCTOBUS-TEST-PROTOCOL-RE.md](OCTOBUS-TEST-PROTOCOL-RE.md)** -
   The "Octobus Test Protocol" on OMD 0, used by the test program TPE OCTOBUS B00:
   request and reply formats, the data of each command, and the status codes.
4. **[CARVE-ANSWER-OCTOBUS-STATION-NUMBER-2026-07-18.md](CARVE-ANSWER-OCTOBUS-STATION-NUMBER-2026-07-18.md)** -
   How the ND-100 octobus card tells its own station number [V]: INPUT STATUS (+2)
   bits 13:8, a static readback of the thumbwheel. With the full bit maps of +2 and +6.
   SINTRAN never reads a station number (ND-5000 stations =
   constant ASTAT 070B + cpu index).
5. **[SINTRAN-OCTOBUS-MESSAGE-CATALOG.md](SINTRAN-OCTOBUS-MESSAGE-CATALOG.md)** -
   Every octobus message SINTRAN sends or expects: kicks,
   the CMSYSPAR/CMCPURES multibyte messages, the receive dispatch 5OMBREAD,
   the startup steps CH5CPUPRESENT/OCSTART/XX5CONOMD, error
   records from MF controllers, and the LMFIELD record layout.
6. **[DOMINO-DIOC-GENERIC-CONTROLLER-ARCHITECTURE-2026-07-28.md](DOMINO-DIOC-GENERIC-CONTROLLER-ARCHITECTURE-2026-07-28.md)** -
   The common hardware of the DOMINO controllers. ND-14001 Figure 22 shows which parts are standard (OBA, MFA,
   console and trace, the 68020 CPU part) and which depend on the device. Also the MFA registers (RMT/RMS/WOI/MASTA), how station numbers are given, and why the ACCP is
   not such a controller.
7. **[DOMINO-NUCLEUS-PROMAN-2026-11-04.md](DOMINO-NUCLEUS-PROMAN-2026-11-04.md)** -
   What DOMINO, NUCLEUS and PROMAN are, the start-up order (XMSG, START-SERVERS, then the
   ND-5000), PROMAN's steps and files, the error codes, and the CPU type check in the
   NUCLEUS server (MON 262B at 036361B, goes on only for type 5 = ND-110/CX or ND-120/CX
   with 32-bit floating point).
8. **[NUCLEUS-OCTOBUS-ND5000-COMPLETE-REFERENCE-2026-08-24.md](NUCLEUS-OCTOBUS-ND5000-COMPLETE-REFERENCE-2026-08-24.md)** -
   How an ND-5000 program reaches an I/O device through NUCLEUS, the octobus and the DOMINO controllers, without going through SINTRAN.

## The ACCP (access processor card ND-324716)

The firmware of the card is the 68000 ROM `octo.bin` (December 5 1988), in `Installation/Communication/OctobusAccp/eprom/`.

- **[ACCP-COMPLETE-REFERENCE.md](ACCP-COMPLETE-REFERENCE.md)** - everything known about the card, in six parts:
  - *part 1* - memory map, vector table, PLANC conventions, the routines, and the selftest microcode in the ROM
  - *part 2* - every use of a peripheral address in the ROM
  - *part 3* - all 43 console commands with codes, parameters and handler
    addresses
  - *part 4* - the interface between the ACCP and the ND-5000 CPU, seen from both sides: the registers, the handshakes, the AIB command
    channel (1/2/3), kick and trap classes, and how the CPU model goes from the MFbus
    controller through the ACCP and the microcode to `5ALIVE`
  - *part 5* - how the card finds the class of the CPU from the sixteen reads of `0x220000`
  - *part 6* - comparison with PIOC-OS. The ACCP uses the same PLANC-MC compiler, but not that kernel
- **[ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md)** - the 46 octobus commands. More on their names:
  [CM-SYMBOLS-ARE-THE-OCTOBUS-ARM-CODES-2026-08-03.md](CM-SYMBOLS-ARE-THE-OCTOBUS-ARM-CODES-2026-08-03.md) (the codes are SINTRAN's `CM*` symbols),
  [REPLY-OCTOBUS-COMMAND-TABLE-12-ROWS-2026-08-03.md](REPLY-OCTOBUS-COMMAND-TABLE-12-ROWS-2026-08-03.md) (the names that are less certain) and
  [REPLY-OCTOBUS-0x22-0x23-RESOLVED-2026-08-03.md](REPLY-OCTOBUS-0x22-0x23-RESOLVED-2026-08-03.md) (RMIR and TBUS).
- **[ACCP-ORACLE-ANSWERS-TO-INIT-HANDOFF-2026-08-02.md](ACCP-ORACLE-ANSWERS-TO-INIT-HANDOFF-2026-08-02.md)** - the registers, all commands of the control port `0x220000`, the mode register,
  the trap signals ATRAP and FATAL, and how to run one microinstruction.
- **[HANDOFF-ACCP-CONTROL-STORE-MODEL-CORRECTED-2026-08-04.md](HANDOFF-ACCP-CONTROL-STORE-MODEL-CORRECTED-2026-08-04.md)** and
  **[HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md](HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md)** - how the ACCP writes and reads the control store, loads the MIR, and starts
  and stops the microprogram; the start/stop test and its error text.
- **[ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md](ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md)** - the AFLAG bits that the microcode tests and where
  each test goes, and the **one-word condition delay** that one must know to decode a bit test in the B30 microcode.
- **[HANDOFF-EXUC-AFLAG-AND-ACCP-INTERFACE-2026-08-02.md](HANDOFF-EXUC-AFLAG-AND-ACCP-INTERFACE-2026-08-02.md)** - the sneak cycle (EXUC), and where the manuals contradict themselves.
- **[CARVE-ANSWER-OCTOBUS-ACCP-COMMAND-DISPATCH-AND-RTEST-2026-08-02.md](CARVE-ANSWER-OCTOBUS-ACCP-COMMAND-DISPATCH-AND-RTEST-2026-08-02.md)** - the selftest status word, the command dispatcher, and the form of a reply.
- **[CARVE-ACCP-E2-P1-COMMAND-BYTE-MAP-2026-08-08.md](CARVE-ACCP-E2-P1-COMMAND-BYTE-MAP-2026-08-08.md)** - the address in the firmware and the command byte of all 46 octobus commands.
- **[CARVE-ACCP-E2-P2-HANDLER-LOG-2026-08-09.md](CARVE-ACCP-E2-P2-HANDLER-LOG-2026-08-09.md)** - what the handler of each command does, one by one.
- **[CARVE-ACCP-CMDWW-0x14-HANDLER-2026-08-09.md](CARVE-ACCP-CMDWW-0x14-HANDLER-2026-08-09.md)** and
  **[CARVE-ACCP-CMDRW-0x16-HANDLER-2026-08-09.md](CARVE-ACCP-CMDRW-0x16-HANDLER-2026-08-09.md)** - the commands that write and read one control-store word.
- **[CARVE-ANSWER-OCTOBUS-ACCP-SELFTEST-CSLOAD-2026-07-18.md](CARVE-ANSWER-OCTOBUS-ACCP-SELFTEST-CSLOAD-2026-07-18.md)** - selftest, load of the control store, and terminate, as SINTRAN does them.
- **[CARVE-ANSWER-OCTOBUS-CSLOAD-MICROSTART-2026-07-18.md](CARVE-ANSWER-OCTOBUS-CSLOAD-MICROSTART-2026-07-18.md)** - the frames from the selftest to the start of the microprogram, and the answers needed.
- **[CARVE-ANSWER-OCTOBUS-CSLOAD-VERSION-CHECK-2026-07-19.md](CARVE-ANSWER-OCTOBUS-CSLOAD-VERSION-CHECK-2026-07-19.md)** - VPARP checks the parameter pointer, not a version.
- **[CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md](CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md)** - where the text "Wrong microprogram" comes from.
- **[MEASUREMENT-ALIVE-ANSWERED-BY-REAL-CARD-2026-08-04.md](MEASUREMENT-ALIVE-ANSWERED-BY-REAL-CARD-2026-08-04.md)** - the frames that the firmware sends as its answer to ALIVE.
- **[ANSWERS-TO-ND5000-TEAM-2026-07-30.md](ANSWERS-TO-ND5000-TEAM-2026-07-30.md)** - receiving frames, where the card gets the CPU model and its station number, and what it does without an MFbus controller.
- **[ANSWER-CPU-MODEL-ENCODINGS-2026-07-30.md](ANSWER-CPU-MODEL-ENCODINGS-2026-07-30.md)** - the two codes for the CPU model.
- **[OCTOBUS-OBCON-PROTOCOL-AND-ACCP-DRIVER-2026-07-27.md](OCTOBUS-OBCON-PROTOCOL-AND-ACCP-DRIVER-2026-07-27.md)** -
  the octobus protocol from ND-14001 chapter 4 (frame, acknowledge codes, station ranges,
  hardware-decoded messages), the information byte (`E K M S` flags plus a 4-bit code), and the ACCP's driver:
  TX `0x770004`, RX `0x880000`, and `ObconRequestDispatch` @0xF686 with 17 function
  codes.

## The microcode, and the work between SINTRAN and the ND-5000

- **[ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md](ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md)** -
  every routine in the ND-5800 control store that works with the ACCP
  (ACCP_READ/ACCP_WRITE/TRAP_OMESS, OCB_DEC_K kick dispatch), the AFLAG
  bits, and the report formats of TRAP_OCBM.
- **[OCTOBUS-MAILBOX-MICFU-SEQUENCE-REFERENCE-2026-07-28.md](OCTOBUS-MAILBOX-MICFU-SEQUENCE-REFERENCE-2026-07-28.md)** - the messages in the mailbox during the start of the ND-500 system, one by one.
- **[OCTOBUS-KICK-AND-MAILBOX-GAP-REGISTER-2026-07-30.md](OCTOBUS-KICK-AND-MAILBOX-GAP-REGISTER-2026-07-30.md)** - the kicks, what the microcode does for each, and the mailbox cells SINTRAN looks at afterwards.
- **[CARVE-ANSWER-OCTOBUS-CPU-PRESENCE-2026-07-18.md](CARVE-ANSWER-OCTOBUS-CPU-PRESENCE-2026-07-18.md)** - how SINTRAN finds that an ND-5000 CPU is present (`5ALIVE`).
- **[CARVE-ANSWER-OCTOBUS-MAILBOX-ACTIVATION-2026-07-19.md](CARVE-ANSWER-OCTOBUS-MAILBOX-ACTIVATION-2026-07-19.md)** - where the mailbox is, and how SINTRAN activates the CPU by writing 0 to `X5ACT`.
- **[CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md](CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md)** - the cells of the activation path and the work flag polled by the microcode.
- **[CARVE-ANSWER-SYSPAR-LSYSPAR-DISAMBIGUATION.md](CARVE-ANSWER-SYSPAR-LSYSPAR-DISAMBIGUATION.md)** - two different structures called "system parameters".
- **[STOP-SYSTEM-ANALYSIS-AND-CLRKICK-GAP-2026-07-30.md](STOP-SYSTEM-ANALYSIS-AND-CLRKICK-GAP-2026-07-30.md)** - what `stop-system` does when an ND-5000 is connected.

## The ND-5000 family

- **[ND5000-FAMILY-MODELS-REFERENCE.md](ND5000-FAMILY-MODELS-REFERENCE.md)** - the models.
- **[ND5000-HW-MAINTENANCE-MANUAL-ANALYSIS-2026-07-18.md](ND5000-HW-MAINTENANCE-MANUAL-ANALYSIS-2026-07-18.md)** - what the hardware maintenance manual ND-05.017.01 says about the ACCP and the octobus.

## Related documentation elsewhere

| Topic | Where |
|---|---|
| Octobus card register layout + protocol intro | [../Devices/Octobus/](../Devices/Octobus/README.md) |
| ND-500 side of octobus HW + MON 60 subfunction table | [../ND500/ND500-BUS-OCTOBUS-HW-INTERFACE.md](../ND500/ND500-BUS-OCTOBUS-HW-INTERFACE.md) |
| Shared-memory mailbox / X500DF / X5FIF | [../ND500/ND500-BUS-INTERFACE-REFERENCE.md](../ND500/ND500-BUS-INTERFACE-REFERENCE.md) sections 6.5 + 7.5 |
| ND-500 mailbox message catalog (MON call stop records) | [../ND500/ND500-MAILBOX-MESSAGE-CATALOG.md](../ND500/ND500-MAILBOX-MESSAGE-CATALOG.md) |
| Disassembled SINTRAN driver routines (SOCTO/SKICK/MBSEND/...) | `tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/026-S3IMPIT/026-S3IMPIT.asm` |
| NPL sources (PH-P2-OPPSTART, MP-P2-N500, 5P-P2-MON60) | [../NPL-SOURCE/NPL/](../NPL-SOURCE/README.md) |
| Hardware manual (ch. 5 The Access Module + Appendix 2 Octobus Protocol v5) | [ND-05.020.01 EN ND-5000 Hardware Description](../../Reference-Manuals/500/ND-05.020.01%20EN%20ND-5000%20Hardware%20Description.md) |

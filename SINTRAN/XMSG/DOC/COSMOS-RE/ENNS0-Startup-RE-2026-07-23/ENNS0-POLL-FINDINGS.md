# ENNS0: no direct access to the Ethernet card

What the ND-100 program ENNS0 (`encos-err-i-b01.brf`) does itself, and what it leaves to SINTRAN.
Found with the linker in [tools/](tools) and an ND-100 disassembler.

## Read from the image

- The object file links to the end: 174 units, MAIN = ENNS0 at 031655 (octal), 215 defined symbols
  including the PIOCM wrappers.
- ENNS0 contains **no IOX and no IOXT** instruction. The same is true for the programs
  `encos-mon-i` and `encos-mon-ii`. So ENNS0 never reads the Ethernet status or control register, or
  any word of the card's memory, directly.
- All access to the card is through SINTRAN monitor calls:
  - MON 200B, 2 times = XMSG (SAT 0; MON 200; SAT 1; MON 200) at 030230/030233: XFDUM and XFDCT, a test
    that XMSG is running;
  - MON 255B, 10 times = the PIOCM wrappers: READPIO, SEGLOAD (T=4), UNLOAD (T=5), START_P (T=6),
    STOP_PI (T=7), RES_SLO (T=0), REL_SLO (T=5), SEND_KI (T=7), REC_KIC (T=3) and an unnamed second read
    block. INT2GET builds a block and makes no monitor call.
- The start sequence is at 030200-030710: XMSG test -> MON 322/124/125 -> SEGLOAD (firmware banks) ->
  START_P -> a loop with a retry count at 030657-030700 (backward `JMP *-17`) that ends at
  `SKP IF DA LST SB`.

## The status word

- `$1001` = bank 16 (0x10 in status bits 15-8) and bit 0 (interrupt enabled). Status bit 2 = "interrupt
  set for ND-100 on level 12" (hardware manual).
- The firmware reports through the monitor postbox: monitor_code (0x40C), monitor_counter (0x40A),
  monitor_request_flag (0x412); then post_and_signal_nd100_scip (0x1A48) raises SCIP -> INT12.

The start itself is controlled by a cell in the card's memory, not by the status register:
[ENNS0-PIOCM-START-FINDINGS-2026-07-23.md](ENNS0-PIOCM-START-FINDINGS-2026-07-23.md).

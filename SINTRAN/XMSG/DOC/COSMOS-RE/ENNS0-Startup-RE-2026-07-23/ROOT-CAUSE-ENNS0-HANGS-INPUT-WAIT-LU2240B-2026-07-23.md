# ENNS0 waiting for input on logical unit 2240B

What `LIST-RT-DESCRIPTION ENNS0` shows for the COSMOS Ethernet network server, what the wait means,
and what ends it.

**In short:** ENNS0 is normally passive, in RTWT, with logical unit 2240B INPUT reserved. That is what
it looks like between frames, also on a machine where Ethernet works. **The wait is not a sign of a
fault.** It was seen on a machine that answered and on one that did not, with the same registers
([captures/XMSG-DEGRADE-2026-08-24](../../captures/XMSG-DEGRADE-2026-08-24/README.md)).

`[V]` = verified, `[I]` = inferred. The disassembly is of `encos-err-i-b01.brf`.

## What the command shows [V, RetroCore emulator]

```
PASSIVE  ...  RTWT  ...
START ADDRESS: 32241B      LAST STARTED: <n> SECS
  P      X      T      A      D      L      S      B
030440 000044 000002 000000 000000 001753 000100 000236
RESERVED  DATAFIELDS 103356B   LOGICAL UNIT 2240B  INPUT   (FIRST WAITING)
```

`LIST-EXECUTION-QUEUE` shows RTRFA, XROUT, BAK01, ERS3WD and DUMMY. ENNS0 is not in it, because it is
passive.

## What logical unit 2240B is

Ethernet controller 0. The TCP/IP program TCPP reserves the same unit when it has the card
([RUNNING-TCPIP-ON-RETROCORE.md](../../../../../Installation/Communication/TCP/RUNNING-TCPIP-ON-RETROCORE.md)
section 4.1). More on the datafield:
[ENNS0-LU2240B-DEVICE-PIN-2026-07-23.md](ENNS0-LU2240B-DEVICE-PIN-2026-07-23.md).

On the hardware side the ND Ethernet II card has device numbers 140360B-140363B, ident code 140034B
and interrupt level 12.

## The code around the wait [V]

```
030375  153322   MON 322     ; GSGNO GetSegmentNo
030427  153124   MON 124     ; PRSRV ForceReserve (force-reserve a device)
030430  004616   STA -114,B  ; save PRSRV status
030432  131012   JAZ  030444 ; if status==0 -> ok branch
030433..030437               ; build a small parameter block: X+6 = <val@030451>, X+7 = 50B
030440  135012   JPL I *12   ; the P shown above: call the routine at ptr@030452
...
030472  153125   MON 125     ; PRLS ForceRelease (release the device)
```

- MON 322 = **GSGNO** GetSegmentNo; MON 124 = **PRSRV** ForceReserve, "Force reserve a device";
  MON 125 = **PRLS** ForceRelease, "Release another program's device" (ND-860228-2 Monitor Calls).
- RTWT = MON 135B, WaitForRestart.
- The unit number is not a constant in the program. The one word `002240` in the image, at 030327, is
  the instruction `STZ -96,X`.
- 030440 lies on the branch taken when PRSRV answers a status other than 0, while the descriptor says
  that the unit is reserved. The word at 030452 is 0146547B, outside the program image
  (001756B-073116B). What that routine is, and how the two fit together, is not known.

## What ends the wait

- The card has no data register for input. What the ND-100 can reach is the status and control
  registers, the 512 KB memory window, and the interrupt (SCIP -> level 12, ident 140034B, no data).
- SINTRAN's own level-12 driver **PDRIV** (`MP-P2-PIOC-DRIV.NPL`) takes the interrupt. It walks the
  **superkick** ring in the card's memory (SUKOF = 1012B, pattern 52525/125252) and wakes the waiting
  RT program with `XRTEN`/`RTACT`. `NXRTF`: "BIT 0 SET BY PIOC WHEN RTWAK REQUESTED, BIT 2 SET BY
  ND100 WHEN RTWAK COMPLETED."
- So the firmware of the card must put a superkick in the ring and raise the interrupt. It does that
  when it has something for the ND-100: a received frame that passes its tests, or an answer to a
  message from the ND-100. An emulator of the card must not invent an input completion of its own.
- The superkick ring is not the same channel as the monitor postbox, where PRKEY (0x0404) and
  MON_CODE are written during the start.

## The card while ENNS0 waits [V, RetroCore emulator]

- The 68000 is idle, not stopped. The main loop 0x2CB6-0x2CEE goes through 16 work slots
  (`moveq #64,D0; subq #4; move.l (0,A0,D0.w),A1; btst #1,(23,A1)`), runs those marked pending, and
  else executes `STOP` (4E72 at 0x2CEA) until the next interrupt.
- The clock interrupt (MFP Timer C, channel 5, vector 0x45, service routine 0x3A98) wakes it on every
  tick. Timers A, B and D are not used.
- The ND-100's kick comes in as GPIP6 (channel 14, vector 0x4E).
- The start order reaches the handler at 0x1B00-0x1C60 and goes to 0x1C48, the path for MPIOC = 5,
  which is the start function that PISTA writes. It answers MON_CODE = 1, clears STARTED, and raises
  the interrupt through 0xEF0080.
- The superkick is written by the code at 0xEAA6/0xEACC, reached from the message layer (0xBFF8). A
  slot is made ready to run at 0x259A (`bclr`), called from 0x2562, which is reached from the
  ND-100's kick (0x250E) or from a received frame.
- A broadcast frame of a type COSMOS does not use (ARP, 0x0806, 64 bytes) was received by the LANCE
  and gave its interrupt (CSR0 = 0x0473, written back as 0x0073), and was then dropped by the firmware
  without a word to the ND-100. Why: [ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md](../ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md).

Whether the card's server name `*XM-ENNS0` exists does not depend on a received frame: it is made
during the start, see
[ENNS0-XROUT-UNKNOWN-NAME-ROOTCAUSE-2026-07-23.md](ENNS0-XROUT-UNKNOWN-NAME-ROOTCAUSE-2026-07-23.md).

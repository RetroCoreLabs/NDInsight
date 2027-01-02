# HDLC Emulator Implementation Guide

What an emulated HDLC interface must put in its status registers, and when, so that the SINTRAN III driver sends and
receives frames. The rules are read from the driver, `SINTRAN/NPL-SOURCE/NPL/MP-P2-HDLC-DRIV.NPL`. The driver's own logic is
written out in [Appendix-A-Pseudocode.md](../appendices/Appendix-A-Pseudocode.md), and all register bits are in
[Register-Reference.md](../reference/Register-Reference.md). The C# code below shows the tests; it is not a whole emulator.

## The bits that decide

| Register | Bit | Mask | Name | Effect in SINTRAN |
|---|---|---|---|---|
| RTTS | 1 | 0x0002 | transmitter underrun (`TXUND`) | the frame is reported as failed |
| RTTS | 15 | 0x8000 | illegal key or format (`SILFO`) | the frame is reported as failed |
| RRTS | 11 | 0x0800 | list empty (`EMTY`) | the driver takes the receiver as stopped |
| RRTS | 13 | 0x2000 | X.21 data error (X21D) | saved in the block as an error |
| RRTS | 14 | 0x4000 | X.21 clear indication (X21S) | the block is finished with an X.21 error |
| RRTS | 15 | 0x8000 | receiver overrun | |

### Transmission

```csharp
// SINTRAN: IF A/\ "SILFO+TXUND" = 0 THEN success
// SILFO+TXUND = 0x8000 | 0x0002 = 0x8002

public bool IsTransmissionSuccessful(TransmitterStatusBits rtts)
{
    // Success when BOTH error bits are clear
    return (rtts & (TransmitterStatusBits.Illegal | TransmitterStatusBits.TransmitterUnderrun)) == 0;
    // Same as: (rtts & 0x8002) == 0
}
```

After a good transmission bits 1 and 15 must be 0. TransmitBufferEmpty (0x0001) and ReadyForSending (0x0040) may be set;
this test does not look at them.

### Reception

The DMA driver does not decide from RRTS alone. It reads RRTS for the X.21 errors and for list empty, and then goes through
the DMA list. A frame is good when the list key of the block (LKEY) has block done (bit 8) set and
`LKEY AND 060377₈ = 3`: start and end of message set, every other bit in that mask clear. So for a good frame the
interface must:

1. put the data in the buffer and the byte count in the list entry;
2. set LKEY to a full receiver block with start and end of message, 1403₈ (0x0303);
3. set RRTS with the X.21 bits (0x6000) and list empty (0x0800) clear;
4. interrupt on level 13.

RRTS bit 0, data available, is not tested by this driver. The HASP modem driver does test it, and takes its error way if
bit 0 is clear or an X.21 bit is set (`MP-P2-HASP-ETC.NPL` line 377). Setting bit 0 when there is data suits both.
Receiver active (bit 2) should be 0 when the frame is complete; status available is bit 1 and flag received is bit 3.

## When something goes wrong

### Frames are sent again and again

Look at RTTS after a transmission that went well. If `(rtts & 0x8002) != 0`, SINTRAN takes the frame as failed.

### Received frames are dropped

- The key in the DMA list is not as above: without block done the driver sees no frame; with other error bits it reports
  an input error.
- `(rrts & 0x6000) != 0`: the driver sees an X.21 error.
- `(rrts & 0x0800) != 0`: the driver takes the receiver as stopped.

### The receiver stops

List empty (bit 11) is set in RRTS:

```assembly
IF HASTAT/\"EMTY" >< 0 THEN  % If ListEmpty bit set
   0=:ACTSW                  % Stop device
   MIN STPCNT                % Increment stop counter
```

Set list empty only when there really are no receive buffers left. The driver starts the receiver again when it has gone
through the list and finds an empty block.

## Timing

### Reading a status register clears bits

The DMA bits, 8-15, are cleared when the transfer status is read. Read once and keep the value:

```csharp
TransmitterStatusBits rtts = ReadRTTS();   // the DMA bits are now cleared in the register
// Use 'rtts' for all subsequent checks
```

Some error bits in the high half stay until they are cleared another way; [Register-Reference.md](../reference/Register-Reference.md)
says which.

### The status must be ready before the interrupt

```text
1. The DMA transfer completes
2. Set the status bits in RTTS or RRTS, and the key in the DMA list
3. Interrupt: level 12 for transmit, level 13 for receive
4. SINTRAN reads the status and processes the frame
```

An interrupt that comes when the driver expects nothing is counted as a dummy interrupt and otherwise ignored.

## List bits

```csharp
// Receive: set list empty only when the buffers are used up
if (receiveBuffersEmpty)
    currentRRTS |= ReceiverStatusBits.ListEmpty;       // bit 11

// Transmit: set list end when there are no more blocks to send
if (transmitListComplete)
    currentRTTS |= TransmitterStatusBits.ListEnd;      // bit 10
```

## What to test

| Case | Expected |
|---|---|
| Good transmission | `(rtts & 0x8002) == 0`, interrupt on level 12 |
| Good reception | `(rrts & 0x6000) == 0`, `(rrts & 0x0800) == 0`, LKEY = 1403₈, interrupt on level 13 |
| Receive buffers used up | RRTS bit 11 set, the receiver starts again when the driver gives it new buffers |
| X.21 clear indication | RRTS bit 14 set, the driver ends the block with an X.21 error |

It helps to log what the driver logs: for each interrupt the first word of the frame, the device number and the status.
SINTRAN keeps the last 16 of each, for transmit and for receive, when its trace is patched on (`BUFF0`, `BUFF1`, `BUFF2`).
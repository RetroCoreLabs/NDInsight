# ENCOS firmware: exception vectors, the 27 services of PIOC-OS, and the statistics report

ENCOS is the COSMOS program for ND's Ethernet II card (68000, written in PLANC). This page has what was read in its image
`encos-ser-all-banks-68k.bin` about the operating system on the card. The image is in
`Installation/Communication/Ethernet/x/stripped/`. The Ghidra scripts that help to read PLANC code for the 68000 are described in
[tools/ghidra-planc/README.md](../../../../tools/ghidra-planc/README.md).

## 1. Exception vectors

| Vector | Offset | What it is |
|---|---|---|
| 34 (TRAP #2) | 0x088 | PIOC-OS kernel entry - function code in D0, argument block in A0; dispatcher bounds-checks D0 to 0..0x1A via `tbl_piocOsTrap2FunctionDispatch` |
| 32 (TRAP #0) | 0x080 | same handler as TRAP #2 |
| 69 | 0x114 | RTC / MFP timer tick - drives preemptive scheduling, bumps tick counters at 0x0FC2 / 0x0FCA |
| 78 | 0x138 | ND-100 host doorbell - statically points at the default handler, but POMNPROCES saves that to 0x199E8 at runtime and installs its own in front, chaining back with `move.l (0x199E8).l,-(SP) ; rts` |

The table can be changed while the card runs, so a running card may differ from the image. What the other vectors from 64 to 255 belong to is not
known.

**Every processor fault ends in `trap #1`.** Vectors 4-11 point at 2-byte stubs at 0x1F24 and on, each `4E 41` (`trap #1`). Vector 33 reports
the fault, and the address of the stub tells which one it was.

## 2. The services of PIOC-OS (`trap #2`)

The table is at **0x0C6A**, 27 longwords, indexed by D0 (0..0x1A):

| Code | Handler | Service |
|---|---|---|
| 0x00 | 0x2E72 | resolve + validate current process |
| 0x01 | 0x2DEC | composite: claim slot then slot-op |
| 0x02 | 0x2D94 | wrapper around 0x14 |
| 0x03 | 0x2E98 | create object/process |
| 0x04 | 0x3046 | start process |
| 0x05 | 0x30F2 | **delete object** - clears the object-table slot at 0x0A8A[handle] |
| 0x06 | 0x3176 | handle existence check |
| 0x07 | 0x31D4 | **lookup object by name -> handle** |
| 0x08 | 0x3218 | **get object name by handle** (inverse of 0x07) |
| 0x09 | 0x3476 | post/signal; fast-pathed at 0x349C, slow path runs the FREE idle entry 0x1A96 |
| 0x0A | 0x3286 | store arg+4 into currentProc+0x7A, then 0x2BD8 |
| 0x0B | 0x32CA | identical to 0x0A but calls 0x2C34 |
| 0x0C | 0x330E | **atomic read-and-clear of pending events** at currentProc+0x76 |
| 0x0D | 0x3EA6 | timer arm (caveat below) |
| 0x0E | 0x3FBE | **timer cancel**, wildcard when arg+2 == 0, -6 if no match |
| 0x0F | 0x3396 | install a 68000 exception vector |
| 0x10 | 0x33EA | store arg longword into global 0x050E |
| 0x11 | 0x31A8 | get own process handle |
| 0x12 | 0x2340 | claim slot ownership |
| 0x13 | 0x23CA | release slot ownership |
| 0x14 | 0x2424 | slot table lookup via the word array at 0x0B96 |
| 0x15 | 0x24AA | slot operation |
| 0x16 | 0x40A2 | **unimplemented**, returns -0x0B |
| 0x17 | 0x1F08 | **unimplemented**, returns -0x0B |
| 0x18 | 0x403A | timer family; arg[0] must be **2**, not 1 |
| 0x19 | 0x3348 | **suspend/block self** - sets reschedule flag 0x0660, sets bit 1 of currentProc flags |
| 0x1A | 0x3150 | terminate process |

An object is created with 0x03, started with 0x04, looked up by name with 0x07, named from its handle with 0x08 and deleted with 0x05. 0x1A ends
the calling process.

- **Handlers begin with `jsr 0x4492 ; dc.l N`**, where N is the size of the PLANC frame, not an instruction. A disassembler shows it as
  `ori.b #N,D0b`.
- **Code 0x0D** pairs with 0x0E (cancel) and works on timers, so "arm a timer" fits. A wait with a time limit would look the same from outside.
- **Argument blocks have a version.** Most begin with a word that must be 1; code 0x18 wants 2. Otherwise the service returns -1 and does
  nothing.
- **Code 0x0C** reads and clears the pending events in one step: `move.l (0x76,A2),(A1)` / `clr.l (0x76,A2)` / `move (SP)+,SR` at 0x3336.
- **Code 0x0F** takes `{word vectorNum, long handler}`, allows vectors 8 to 255, and writes `vectorTable[vec*4]`.

Not known: what 0x0A and 0x0B do (0x2BD8 and 0x2C34 were not read), what 0x19 waits for (0x21D6), and what 0x10 stores in 0x050E.

## 3. The code at 0x68BDE-0x6C077

It writes reports and error messages about the Ethernet: digits to ASCII at 0x69180, formatting, reading of counters. Its texts are at
0x65F00-0x663DF, in fields of fixed width separated by PLANC's format mark `I14$`:

```
"bad address received"  "restarts"  "missing transceiver heart beat"
"jabber detected"       "memory error"  ...
```

It has its own copy of the PLANC run-time routines (frame allocation at 0x6BE20, `XRET` at 0x6BE92, multiplication at 0x6BCF0). It is linked at
the address where it stands: a call from it to `0x0000BCF0` goes to shared code in the low part (`COPY`, 0xBCDE), not to 0x6BCF0. No `jsr` or
`jmp` with an address of the form 0x6xxxx was found in the image, so how this code is reached, or whether it is, is not known.

## 4. The statistics report and the counters

The texts of the printed report are at 0x65B76 and on. The first fourteen come in the same order as the counters in memory:

| # | Counter | ND's text |
|---|---|---|
| 1 | `STAT_txFramesOk` 0x1888E | "frames transmitted successfully" |
| 2 | `STAT_txOneRetry` 0x18892 | "including after one collision" |
| 3 | `STAT_txMoreThanOneRetry` 0x18896 | "and after multiple collisions" |
| 4 | `STAT_txRetryErrors` 0x1889A | "frames aborted(excess collisions)" |
| 5 | `STAT_rxFramesDelivered` 0x1889C | "frames received and given to user" |
| 6 | `STAT_rxDroppedNoPoolNode` 0x188A0 | "received and dropped" |
| 7 | `STAT_rxMissedPackets` 0x188A4 | "missed" |
| 8 | `STAT_rxCrcErrors` 0x188A8 | "CRC errors" |
| 9 | `STAT_rxFramingErrors` 0x188AA | **"alignment errors"** |
| 10 | `STAT_rxOverflowErrors` 0x188AC | "FIFO overflows" |
| 11 | `STAT_rxBufferErrors` 0x188AE | "buffer overflows" |
| 12 | **`STAT_rx8023LengthMismatch` 0x188B0** | **"bad MA length field"** |
| 13 | `STAT_maRestartsAfterHwError` 0x188B2 | "restarts" |
| 14 | `STAT_txLostCarrier` 0x188B4 | "loss of carrier" |

The names of the counters were made from what the code does; the texts are ND's. Counter 12 counts frames whose length field does not fit, among
them every Ethernet II (DIX) frame while the card is set to 802.3
([ETHERNET-II-FEASIBILITY-AND-MODE-WORD-RE-2026-07-25.md](ETHERNET-II-FEASIBILITY-AND-MODE-WORD-RE-2026-07-25.md)). ND calls it "bad MA length
field".

After "loss of carrier" the texts go on with "jabber detected", "bad length", "unexpected interrupts" and "buffer request when active". These do
not fit what the code does with 0x188B6-0x188C4 (frame length out of range, address filter, hardware errors). Which of the two is right is
not known.

See also
[ENCOS-FIRMWARE-SYMBOL-TABLE-2026-07-26.md](../../../../Installation/Communication/Ethernet/x/stripped/docs/ENCOS-FIRMWARE-SYMBOL-TABLE-2026-07-26.md).

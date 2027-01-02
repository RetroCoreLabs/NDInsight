# START-NETWORK-SERVER answering "Unknown name": what XROUT was asked

What goes between ENNS0, the command program and XROUT when `START-NETWORK-SERVER` ends with
"Unknown name (of server or system)". Read from a trace of the monitor call MON 200B on the
RetroCore emulator, running the real SINTRAN III and XMSG (banner: "XROUT: XMSG version M00
(88.03.25) started"). The answer comes from ND's own XROUT; the emulator only records the calls.

**In short:** XROUT answers error 2 (`XRUNN`, "Unknown name") because no port has the name
**`*XM-ENNS0`** at that moment. That name is created by the server on the Ethernet card itself: the
card sends XROUT the service `XSNAM` (66) from its own server port during the start. See
[ennS0-exchange/README.md](../ennS0-exchange/README.md) for a complete good start and
[ENNS0-DEF-NETWORK-CONN-MESSAGE-SEMANTICS-2026-08-10.md](../ENNS0-DEF-NETWORK-CONN-MESSAGE-SEMANTICS-2026-08-10.md)
for the meaning of each message.

---

## 1. The request that fails

The calls made by the command program, in order:

- `XFPRV` (ask for privilege) - this prints "*- WARNING: You can now bypass system protection
  mechanisms -*".
- `XFOPN` open port, `XFGET` get a message, `XFSCM` set current message.
- `XFWRI`, 28 bytes into the message (big-endian words):
  `0154 0018 FF09 2A58 4D2D 454E 4E53 3000 FD05 454E 4E53 3000 0A02 0001`

  | Bytes | Meaning |
  |---|---|
  | `01` | serial number of the request |
  | `54` | service 84 = `XSLEK`, send a letter and kick the server |
  | `0018` | length of what follows, 24 bytes |
  | `FF09` + 9 characters | string parameter 1 = **`*XM-ENNS0`** |
  | `FD05` + 5 characters | string parameter 3 = **`ENNS0`** |
  | `0A02 0001` | integer parameter 10 = 1 |

- `XFSND` to port 0, from port 4. **Port 0 is XROUT.**
- a second `XFWRI`/`XFSND` with the same `*XM-ENNS0` bytes, to port 1; then `XFRCV` on ports 1 and 4,
  and `XFREA` of the answer.
- the console prints "Server not yet started ..." and then the error.

## 2. Names created before the failure

- `*XM-FIDO`: XMFIDO gives its own port a name when `START-XMSG` brings XMSG up. Bytes sent to
  port 0: `FF08 2A58 4D2D 4649 444F`.
- During `@RT ENNS0` these calls were seen: `XFPRV`, `XFOPN`, `XFWDF` (define wake-up, drivers
  only), `XFDBK` (define bank, drivers only), and `XFDUM`/`XFDCT`. **Nothing was sent to XROUT with
  the name `*XM-ENNS0`.**

The program ENNS0 on the ND-100 contains only the two calls `XFDUM` and `XFDCT`
([ANNOTATED-ENNS0-DISASSEMBLY-2026-07-23.md](ANNOTATED-ENNS0-DISASSEMBLY-2026-07-23.md)). The others
belong to the start of the card's server, whose XMSG calls SINTRAN's PIOC driver makes on its behalf
[inferred from the order of the calls in a good start]. If the card's server does not get as far as
`XSNAM`, or if its port has been closed again, the name is missing and XROUT's answer is right.

## 3. What was already in order on the card

In the same run the card had started: the 68000 was running, the firmware had written its alive mark
`PRKEY` (052163B) at 0x0404, STARTED_FLAG = 0x0001, and MON_CODE = 0x03 (ready), with the level-12
interrupt that goes with it. A bus error at 0x200440 in the 68000's supervisor program space also
occurred; the firmware handles it and goes on.

## 4. Not to be seen on the wire

This exchange is local to the ND-100 and its card, through MON 200B. It comes before any Ethernet
or HDLC frame, so no wire capture can show it. Which `XRUNN` tests XROUT makes is in
[XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md](XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md).

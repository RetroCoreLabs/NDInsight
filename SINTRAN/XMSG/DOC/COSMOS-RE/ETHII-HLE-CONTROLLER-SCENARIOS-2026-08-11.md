# ND Ethernet II: what the card does when ENNS0 starts and connects

The behaviour of the card's firmware seen from outside, step by step: what SINTRAN writes, which XMSG calls
the card makes, and what it answers. Recorded on the RetroCore emulator with the card's real 68000 firmware
(`START-NETWORK-SERVER ENNS0,,,N` with SINTRAN III and XMSG version M). The messages themselves are in
[ennS0-exchange/](ennS0-exchange/README.md).

---

## How the card works

The card moves one step for each ring from the ND-100. SINTRAN writes the control word 0x0005 (with the
interrupt bit); that reaches the 68000 on GPIP I6 and enters the routine at 0x250E. The card makes **one** XMSG
call, raises its own interrupt to the ND-100, and waits for the next ring. It does not poll. In the whole start
and one connection it made only these calls: 1x XFOPN, 1x XFGET, 1x XFSND, 1x XFRCV, 1x XFREA, 6x XFRRE, 2x
XFDBK, 1x XFWDF, 1x XFDUM.

Control words from SINTRAN to the card:
- 0x0030 = reset and halt (once, at the start)
- 0x0009 = interrupt enable and start command (once, sets off the self-test)
- 0x0005 = interrupt enable and ring (35 times)
- 0x0001 = interrupt enable (36 times, after an interrupt from the card has been served; not a ring)
- 0x0000 = none

The mailbox contents at a ring are always REQUEST=0, SUBFUNCTION=5 (46 times); only the first has REQUEST=1. So
the mailbox does not say what to do. The card's own state decides the step.

---

## 1. Start of the card

1. SINTRAN writes 0x0030; the card goes into reset.
2. The reset ends; the card writes its alive mark and start report in the mailbox and interrupts.
3. SINTRAN writes 0x0009; the card runs its self-test, then reports the result and interrupts.

`START-NETWORK-SERVER` sets this off. In the recording 0x0030 is written once, after the `DEF-REMOTE` commands,
when the command has found no server and ENNS0 is started. Before that the card is idle: no XMSG call and no
interrupt.

## 2. Naming the port

Each line is one ring and one call, about 40 ms in all:

| step | XMSG call | seen | meaning |
|------|----------------|--------------------------|-----------|
| 1 | XFDBK (0x23)  | A=0x0010 X=0x0AC7        | define bank number (drivers only) |
| 2 | XFWDF (0x22)  | A=0x807B                 | define wake-up context (drivers only) |
| 3 | XFDUM (0x00)  | A=0 X=0                  | dummy function |
| 4 | XFOPN (0x0A)  | -> port 5 | open the server's port |
| 5 | XFGET (0x02)  | -> message handle | get a message buffer |
| 6 | XFDBK (0x23)  |                          | define bank number |
| 7 | XFSND (0x0C)  | from port 5 to 0x00000000 (XROUT) | `0x5342` XSNAM "*XM-ENNS0" |
| 8 | XFRCV (0x0D)  |                          | receive the answer |
| 9 | XFREA (0x06)  | at 0xE9A8, 2 bytes             | read the answer |

Port numbers and handles are given at run time; an emulator must not copy the values above. The port is 5 here
because the command program already has port 4.

## 3. The first letter

About 12 s later the command program sends `0x0141` (XSLET to `*XM-ENNS0`, parameter 10 = 1). XROUT passes it on
to the card's port and SINTRAN rings the card. The card receives with XFRRE (0x29) on its port and answers `0x0100`.
The command program then sends XSNET with the card's magic number. Why it waits 12 s has not been decoded.

If the name is missing when the command program asks, XROUT answers status 2, "Unknown name": the name table has
no entry ([XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md](ENNS0-Startup-RE-2026-07-23/XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md)).

## 4. DEFINE-NETWORK-CONNECTION

The command program sends the letter `0x0441` to `*XM-ENNS0`, with parameter 11 = the number of the remote system
and parameter 10 = 2. The card:

1. receives it with XFRRE;
2. gets the sender's magic number with XFMST;
3. sends the record `0x0400` to that magic number.

The answer in the recording:

```
[0x0400][0x0024][0x1102][0x2648][0x2702][0x0001][0x0302][0x0001][0x0402][0x0000][0x2753][0x3000][0x0A02][0x0001]
= serial 4, status OK | length 0x24 | param 0x11 = 0x2648 (9800, the card's own system number) | param 0x27 = 1 |
  param 0x03 = 1 | param 0x04 = 0 | param 0x27 (string "0") | param 0x0A = 1
```

The command program reads it, sends `0x054A` XSDSY {remote system, 9800} to XROUT, and XROUT answers `0x0500`, OK.
`LIST-ROUTING-INFO` then shows `*->WAN?->` for the system, which means that the route has not been used yet.
`DEFINE-NETWORK-CONNECTION` for the machine's own system number answers "cannot make ... for the local defined
system".

What does **not** work, tried with an emulated card in place of the firmware:

- The short answer that `*TADADM` gives, `01 02 0000 02 02 000A`: the command says "Unknown name".
- The card sending XSDSY itself: XROUT answers `0x050A`, status 10 = XRPRV, "caller not privileged". The command
  program is privileged; the card is not.
- XFMST without reading the message first: it gave an empty magic number. With XFREA first it gave the right one.
  This was seen with the emulated card only.

A letter that XROUT passes on to the card's port comes in through XMSG's own wake-up, and the card must notice it
also when it is waiting.

## 5. Sending and receiving frames

Not in this recording. Transmit: a command node from the ND-100 goes to DATASERVIC, subfunction 16, and on to the
LANCE's transmit ring; the completion goes on the ready ring and gives one interrupt. Receive: a frame is copied to a
posted receive buffer, the node goes on the ready ring, and there is one interrupt. Frames dropped for lack of a
buffer, for wrong size or for a LANCE error are only counted; the ND-100 gets no interrupt. Receive is described in
[ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md](ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md).

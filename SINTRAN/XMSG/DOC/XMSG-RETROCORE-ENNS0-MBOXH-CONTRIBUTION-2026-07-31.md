# The ND Ethernet II card as an XMSG server: how it reaches XMSG, and the letter it gets

The firmware on the ND Ethernet II card is the XMSG server `*XM-ENNS0`. It is a client of the ND-100's own XMSG: it puts
monitor call requests in a queue in the card's memory (the "activation queue", MBOXH), and the ND-100's driver
(PDRIV/PISAC) carries them out as `MON 200B` and writes the answer back. Seen on the RetroCore emulator with the card's
real 68000 firmware.

## 1. The calls it uses

`XFOPN`(10) open its port, `XFGET`(2), `XFWRI`(7), `XFSND`(12), `XFRRE`(41) receive and read, `XFMST`(9) sender's magic
number and type, `XFSMC`(36) several functions in one call, `XFREL`(3). Each request is a parameter block: function word,
A/D/X, and the address of a buffer.

## 2. The letter from DEFINE-NETWORK-CONNECTION

`DEFINE-NETWORK-CONNECTION D2XX,ENNS0` sends an XSLET letter to `*XM-ENNS0`:
```
0441 0024                      serial 4, XSLET (service 0x41), length 0x24 = 36
0B02 45B8                      parameter 11 = the remote system, 17848
FF09 2A58 4D2D 454E 4E53 3000  parameter 1 = "*XM-ENNS0" (server name)
F401 3000                      parameter 12 = "0"
0D02 0000  0E02 0000  0F02 0000
0A02 0002                      parameter 10 = 2
```
The 36 bytes end here. In the buffer there follow `F60C "LINE-PRINTER" 0B02 0001`; they lie after the given length and
are not part of the letter.

- `*XM-ENNS0` is the card's own XMSG port; the card gave the name when it started.
- The sender waits in `XFRCV`. Its magic number in the recording was `0x00640271`: system 100, port `0x0271>>7` = 4,
  random part 0x71 (`system<<16 | port<<7 | random`).
- The card does `XFRRE` (handle 0xE385), `XFMST` (magic `0064 0271`, NBYTES 0x1C), one `XFSMC` that builds the answer,
  `XFSND` with function word 0x020C to `0064 0271`, and `XFRRE` again.
- Port numbers and handles are given at run time and differ from one start to the next.

What the answer contains is in [ennS0-exchange/](COSMOS-RE/ennS0-exchange/README.md) and
[ETHII-HLE-CONTROLLER-SCENARIOS-2026-08-11.md](COSMOS-RE/ETHII-HLE-CONTROLLER-SCENARIOS-2026-08-11.md).

Between the start and this letter, 54 s in one recording, the card's port stays empty: every `XFRRE` is the same (A = port,
D = 0x0004, X = 0xE97C).

## 3. A received message must not be sent back with XFRTN

An emulated card that answered with **`XFRTN`** (return the received message) stopped XMSG with `XMSG error code 23B`,
`XMFIDO ABORTS` (internal inconsistency). Writing an answer and sending it with `XFSND` to the sender's magic number did
not. The explanation given, that the receive had handed out a block of XMSG's internal pool, is a guess.

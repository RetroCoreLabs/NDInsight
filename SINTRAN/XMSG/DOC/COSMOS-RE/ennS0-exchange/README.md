# The start of ENNS0 and DEFINE-NETWORK-CONNECTION, message by message

Two decoded recordings of the XMSG traffic between the command program, XROUT and the server on the ND
Ethernet II card, during `start-net-server,enns0,,,N` and `DEFINE-NETWORK-CONNECTION`. Recorded on the
RetroCore emulator with SINTRAN III and XMSG version M.

| File | Card | Result |
|---|---|---|
| `lle-oracle-exchange.json` | the card's real 68000 firmware, run in the emulator | the good start |
| `hle-exchange.json` | a card written as a C# program, without the firmware | a failing start, for comparison |

Each file has `counts`, the text on the `console`, and a `timeline[]` of events: `call` (XMSG function with
registers and ports), `record` (a decoded XROUT message: serial number, service name or status, and the
parameters), `mailbox_kick`, `control` and `prkey`. In a call, `pil` 1 is the command program or XROUT, and
`pil` 12 is a call that SINTRAN's driver makes for the card. The coding of the records is in
[XROUT-DIRECTORY-RECORD-TAGS-DECODE-2026-08-10.md](../XROUT-DIRECTORY-RECORD-TAGS-DECODE-2026-08-10.md).

## Services used (XMSG-VALUES-M.SYMB)

XSDRN=73 (define remote name), **XSLEK=84** (send letter and kick if unavailable), **XSLET=65** (send a
letter), XSNAM=66 (name this port), XSNET=85 (start network server), **XSGSY=75** (get routing info),
**XSDSY=74** (define routing for a system).

## The start

1. `XSDRN`, once for each `DEF-REMOTE` command -> OK.
2. `0x0154` **XSLEK** `*XM-ENNS0`/`ENNS0`, parameter 10 = 1, from port 4 to XROUT. There is no such server yet;
   ENNS0 starts, resets the card (control word 0x0030, 0x0000, 0x0009) and loads it.
3. About 3.3 s later: `0x5342` **XSNAM** `p1="*XM-ENNS0"` from the card's port 5 to XROUT -> `0x5300`, OK.
4. About 12 s later: `0x0141` **XSLET** with the same parameters. XROUT passes it on to the card's port
   (magic 0x006402FE); the card answers `0x0100`, OK, to port 4. The command program reads the card's magic
   number from that answer.
5. `0x0255` **XSNET** `p1=0x006402FE` -> `0x0200`, OK, p1=3 p2=1. The console prints "Network server ENNS0
   started, sysid 9800".

## DEFINE-NETWORK-CONNECTION

```
0x0441 request XSLET   p11=0x45B8 p1="*XM-ENNS0" p10=0x0002     <- a letter to the card, about system 0x45B8
0x0400 reply   OK      p17=0x2648 ...                           <- same serial number 4, own number 9800
0x054A request XSDSY   p1=0x45B8 p2=0x2648                      <- to XROUT: that system goes via 9800
0x0500 reply   OK                                               <- the route exists
```

0x45B8 = 17848 is the number given to the system `D2XX` in this recording.

If the letter is not answered with the right serial number, status OK and parameter 17 = the server's own
system number, the command program does not send XSDSY, no route is defined, and the command ends with "Unknown
name of server or system". `hle-exchange.json` shows that: the answer there is `0x0102`, serial number 1 and
status 2.

# A frame reject after six SABMs: a start-up race on the LAPB link

`frmr-on-innak.pcapng` shows D100 (SINTRAN, on the RetroCore emulator) and a node in software (19999) bringing up an HDLC link, and the node
answering D100's frames with FRMR. Each side follows the LAPB rules, and the link still fails, because the node sent its first frame in
the middle of a burst of SABMs. `after-fix.pcapng` shows the same start-up with a node that waits. The logs of the node are
`relay-run.log` and `after-fix-run.log`.

Captured with `tshark -i \Device\NPF_Loopback -f "tcp port 10362 or tcp port 10364 or tcp port 10366"`, decoded with
`SINTRAN/Devices/HDLC/WireShark/hdlc_tcp.lua` (`-Y hdlc_lapb`). Port 10364 is D100, port 28910 the node.

## The reject

```
frame 381   10364 -> 28910   D100 to the node
            7e 09 20 | 21FE 0017 4E1F 0064 FFFF FFFD 8F69 | b271 7e
            LAPB  I  N(S)=0 N(R)=1

frame 383   28910 -> 10364   the node to D100
            7e 01 97 | 20 00 08 | aef2 7e
            LAPB  U  FRMR P/F      address 0x01 (link management), control 0x97
```

There are six FRMRs, frames 367, 383, 387, 391, 395, 399. The frame that is rejected is an INNAK (`21FE 0017`, see
[SUBTYPE-17-INIT-REJECT-2026-08-07.md](../../SUBTYPE-17-INIT-REJECT-2026-08-07.md)), but what it carries does not matter: it is its N(R) that
is refused. The information field `20 00 08` is the rejected control byte `0x20` and the reason **Z = `0x08`**, "N(R) invalid (outside
`[V(A), V(S)]`)".

D100 then sends the same data again and again: five times more, about 2.0 s apart (frames 365-401).

## What happened

```
335  node -> D100   SABM
337  D100 -> node   SIX SABM P/F frames + a UA, ALL IN ONE 100-byte TCP segment
339  node -> D100   UA                      (answering SABM #1)
341  node -> D100   RR N(R)=0
343  node -> D100   I N(S)=0 N(R)=0         its announcement  -> V(S) = 1
345..363         UA + RR, five more pairs (answering SABM #2..#6)
                                          -> each one hard-zeroes V(S) back to 0
365  D100 -> node   RR N(R)=0 | I N(S)=0 N(R)=1   D100 acks the announcement, correctly
367  node -> D100   FRMR(Z)                 N(R)=1 is outside [0,0]
```

On every SABM a station sets `V(S) = V(A) = V(R) = 0`. The node sent its announcement after the first SABM, and the next five set `V(S)`
back to 0. D100 did not forget the announcement and acknowledged it with `N(R)=1`. By then `[V(A), V(S)]` was `[0, 0]`, and the
acknowledgement was out of range.

**So a node should take in everything that has arrived before it sends its first I-frame.** With a node that does, `after-fix.pcapng` has
no FRMR.

Why six SABMs come at once is not proven. They fit SABMs that D100 repeated while nobody was connected to its TCP port, and that the
emulator sent when the connection came.

## Who the data was for

The data frames of D100 in this capture go to `4E1F` = 19999, not to 103 behind it. D100 is asking the node about system 103; it is not
yet sending anything through it.

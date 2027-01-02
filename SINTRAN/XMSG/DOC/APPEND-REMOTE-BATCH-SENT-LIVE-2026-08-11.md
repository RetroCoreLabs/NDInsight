# An APPEND-REMOTE-BATCH request on the wire, and D100's answer

A request to run a batch job on another machine, sent by a node in software (19999) to D100 (SINTRAN, on the RetroCore emulator) over the COSMOS
Ethernet. The request between two SINTRAN machines is in
[XMSG-APPEND-REMOTE-BATCH-CAPTURED-2026-07-31.md](XMSG-APPEND-REMOTE-BATCH-CAPTURED-2026-07-31.md).

## The request

One XSLET letter to XROUT (port 0), for the name `*XFTRA`:

```
1B 41 0044 FF06 2A5846545241 FE04 44313030 F406 53595354454D
0D02 0000 F80C 41524254455354 3A53594D42 F704 53594D42
0A02 0400 0B02 0003 F00B 4152424F55543A53594D42 00
```

| Bytes | Meaning |
|---|---|
| `1B` | serial number, chosen by the sender |
| `41` | service XSLET |
| `0044` | length |
| `FF06` `*XFTRA` | server |
| `FE04` `D100` | system |
| `F406` `SYSTEM` | user |
| `0D02 0000` | parameter 13: password, none |
| `F80C` `ARBTEST:SYMB` | parameter 8: the batch input file |
| `F704` `SYMB` | parameter 9: its type |
| `0A02 0400` | parameter 10 |
| `0B02 0003` | parameter 11: the operation, **3 = APPEND-REMOTE-BATCH** |
| `F00B` `ARBOUT:SYMB` | parameter 16: the batch output file |

## The answer

D100 acknowledged the letter with the same Flags 1, and then sent a data frame:

```
[arb] answer-ish frame from node 100: subtype=Ack  Flags1=0x0016 Flags2=0x0001
[RX] 100->19999 sub=Data f1=0x0000
     info=2113000E4E1F0064000000489013 2100 8600 4E1F0211 4E1F0211 0048 1B 16 0004 01 02 002E
```

The body is `1B 16 0004 01 02 002E`: the serial number `1B` of the request, `16`, a length of 4, and parameter 1 with the value `0x002E` = 46. In
the list of XROUT errors 46 is `XRNCO`, "No connection to this system".

So the letter reached a server, which answered it, and the serial number tells which request an answer belongs to. D100 then sent the same
answer again several times; what it expects in return has not been captured.

## Not known

- What `16` in the answer means. It was seen once.
- Whether parameter 1 of an `*XFTRA` answer is always a status. The value fits an XROUT error, which is not proof.
- Why it is `XRNCO`. The letter names D100 as the system and was sent to D100, as in the captured request.

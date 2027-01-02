# Remote file access from D100 and D103 to a relay node, with two that stall

D100 and D103 (SINTRAN, on the RetroCore emulator) use the file server of a node in software, 19999, that sits between them on two HDLC links.
The captures show a complete conversation, a `CREATE-FILE`, and conversations that stop because the node's sequence number is wrong. TCP
ports: 10364 (D100) and 10366 (D103).

| File | Holds |
|---|---|
| `fa-ops.pcapng` | D100: a letter that is acknowledged and never answered |
| `fa-ops-d103.pcapng` | D103: a listing, `CREATE-FILE`, the close, and a conversation that stops |
| `fa-stall-confirm.pcapng` | D103: a confirmation with the wrong sequence number |

## 1. A letter that gets no answer

`LI-FI D19999(SYSTEM).,,` typed on D100 (`fa-ops.pcapng`, frames 79-93):

```
frame 85  D100 -> node   2113 000E 4E1F 0064 0000 0024 9037    header, subtype 000E = Data
                       2100 86E4 4E1F 0000 0064 021F 0024    sub-header, dest port 0000 = XROUT
                       1B41 0014 FF0A 2A46412D534552564552   XSLET letter, "*FA-SERVER"
                       FE06 443139393939 07E2 ...            "D19999" and the extras
frame 87  node -> D100   2113 0003 0064 4E1F 0000 0001 9065    subtype 0003 = Ack. And nothing else.
```

The node had no file server on that link. An acknowledgement only says that the datagram arrived. The terminal waited about two minutes and
printed:

```
NO ANSWER FROM REMOTE SYSTEM; FILE-ACCESS CONNECTION ABORTED
```

In the letter `FF0A` and `FE06` hold the length of the text in their second byte. A longer system name changes nothing else.

## 2. A listing

```
FILE 0 : D19999.(PACK-ONE:SYSTEM)BIG:TXT;1
FILE 1 : D19999.(PACK-ONE:SYSTEM)HELLO:TXT;1
FILE 2 : D19999.(PACK-ONE:SYSTEM)README:TXT;1
FILE 3 : D19999.(PACK-ONE:SYSTEM)THIRD:TXT;1
```

## 3. CREATE-FILE

`CREATE-FILE D19999(SYSTEM)."NEWF1:TXT",10` arrives as operation `92 000A` with the name **`"NEWF1:TXT"`, quotes included**, and 10 pages. The
answer has 18 bytes, as the other short ones: `07F000028800908192000A920009F200...`.

## 4. The close

```
ReleaseFileEntry from D103, accepted
D103 ends the conversation 0x0882 with 0x0782
the node answers                         07C0 0002 0882 0000
D103 -> 19999   acknowledgement, Flags 1 = 0x0015
```

Nothing comes after it, in particular no `XEIMA`.

## 5. Conversations that stop

| Time | Client | Conversation | Result |
|---|---|---|---|
| 15:57 | D100 | 0x0802 | stopped after the answer to ReserveFileEntry |
| 16:01 | D103 | 0x0882 | complete: listing, CreateFile, close |
| 16:03 | D103 | 0x0883 | stopped after the answer to ReserveFileEntry |

The two requests of D103 are the same except for the conversation number:

```
16:01  ... 07F0 0882 8000 0001 920002 920001 F20001 A207D0 F20002 8C06 ...   walked on
16:03  ... 07F0 0883 8000 0001 920002 920001 F20001 A207D0 F20002 8C06 ...   stopped
```

What differs is the datagram number, Flags 1: `0x0001` in the one that ran, `0x0017` in the one that stopped.

`fa-stall-confirm.pcapng` shows why. The node had been restarted and began to count at 0, while D103 had reached `0x001B`:

```
letter in               2113 000E 4E1F 0067 001B 0024 9019     F1 = 001B
acknowledgement         2113 0003 0067 4E1F 001B 0001 9047     F1 = 001B
the node's confirmation 2113 000E 0067 4E1F 0000 0008 9050     F1 = 0000
D103                    7E 0961 0067 954D                      a LAPB RR, no datagram acknowledgement
```

D103 takes a number that is behind for an old datagram and drops it without an answer. It sends the letter twice more, and then the
terminal gives up. Sending the confirmation with the letter's number instead was refused with `0xFFDE` = `XENSE`, a network error.

**The rule:** an acknowledgement repeats the number of the datagram it answers; a datagram that a system originates has the next number of its
own count towards that system. In captures of two SINTRAN machines the two counts are often equal, because both have sent equally many; that
looks like one shared number, or like an echo, and is neither. See
[../ND-TO-ND-2026-08-08/RIG.md](../ND-TO-ND-2026-08-08/RIG.md), section 4, and
[../TRIO-SEQUENCE-2026-08-11/FINDINGS.md](../TRIO-SEQUENCE-2026-08-11/FINDINGS.md).

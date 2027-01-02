# What COSMOS machines do on the link: window, sequence number, ports and errors

What two SINTRAN machines (on the RetroCore emulator) do around a remote file access, read from captures, and where the error messages that
come out of a failure are in SINTRAN. The captures are `capture-list-files.txt` and `capture-read.txt` in
[captures/FA-READ-WRITE-2026-08-04/](captures/FA-READ-WRITE-2026-08-04/) and those in
[captures/ND-TO-ND-WRITE-2026-08-10/](captures/ND-TO-ND-WRITE-2026-08-10/).

## 1. The Ethernet link: at most four frames without an acknowledgement

This is the link layer of the COSMOS Ethernet, below XMSG. A listing never has more than two frames outstanding, the short acknowledgement and
the answer. A file read has **four**, the whole answer to one request at once:

```
02:29:50.792  D102 -> D100  seq 44   36 bytes   short acknowledgement
02:29:50.803                seq 45   52 bytes   reply
02:29:50.810                seq 46  622 bytes   content, fragment 1
02:29:50.810                seq 47  452 bytes   content, fragment 2
02:29:50.827  D100 -> D102  acknowledges up to 44
02:29:50.844                acknowledges up to 47
```

In three captures no machine had more than four outstanding. That is the widest burst seen, not a limit read in a program. The
acknowledgement frame has no field for a window; its last word is `0000` on every one from both machines. The protocol has a separate window
frame (type 4), which was never captured.

**The frame number has seven bits.** In the three captures the highest is `0x7F` and bit 7 is never set; D102 sends `0x7F` and then `0x00`.

**What happens when a node ignores the window.** A node that sent every frame at once, without waiting for acknowledgements, had up to 33
unacknowledged frames after three seconds. D100 then sent the same frames again and again:

```
23:19:07.199  REPEAT of their seq 5    the node's unacknowledged frames: 6
23:19:07.428  REPEAT of their seq 9                               7
23:19:08.001  REPEAT of their seq 12                             15
23:19:09.676  REPEAT of their seq 24                             33
```

In that state D100 sent nine connect letters, did not get past entry 0 of the listing, and ended with SINTRAN error 267 (octal). With a
window of four and seven-bit numbers the same listing ran with one letter, no repeated frame and all files printed.

A repeated frame is an acknowledgement that got lost or came too late. It has to be acknowledged again, and not passed up a second time as a
new request.

What a real server does with a request that is repeated on the level of the file access - the same answer again, or a new one with a new
number - is not known.

## 2. The port of the answers belongs to the server

D100 answers from port word `0x05B9` in all captures, over three days, to two client ports and four connections. In `nd-to-nd-write.pcapng` a
client ends one conversation and opens another, and the server confirms the second from the same port. D102 has `0x06B6` throughout
`capture-list-files.txt`. So a file server has one port for all its clients, not one for each conversation. A node that took a new port
for each got `NO ANSWER FROM REMOTE SYSTEM`.

## 3. Bodies, as the machines send them

An `OpenFile` of a client, from `readback-10-blocks.pcapng`:

```
92 0005  92 0002  F2 0002  BD "BIGPSH3:TXT'."  F2 00FF
```

The answer of a server to `ReserveFileEntry`, from `capture-list-files.txt` at 02:20:05.663:

```
07F0 0002 8000 90BB  92 0002  92 0001  F2 00FF  00
```

Word 3 (`90BB` here) is not fixed. Clients were seen with `D761`, `D77E` and `D79B`, servers with `9081` and `90BB`, each the same through a
session. [COS-FA-SERV-E04-Analysis.md](COSMOS-RE/Analysis/COS-FA-SERV-E04-Analysis.md) finds no place where the server writes it.

Word 2 counts messages. In a listing a server's answer carries the same number as the request (request `07F0 0008 8100 D761`, answer
`07F0 0002 8100 90BB`), which looks like an echo. It is the server's own count: in `capture-read.txt` a request has `86` and its answer `8A`,
because data messages took the numbers in between.

## 4. The error messages

A client that gives up prints a SINTRAN error:

| Octal | Decimal | Message |
|---|---|---|
| 264 | 180 | NO ANSWER FROM REMOTE SYSTEM; FILE-ACCESS CONNECTION ABORTED |
| 265 | 181 | FILE-ACCESS INITIALIZATION FAILED |
| 266 | 182 | UNKNOWN REMOTE SYSTEM NAME |
| 267 | 183 | FILE-ACCESS PROTOCOL ERROR; CONNECTION ABORTED |
| 270 | 184 | FILE-ACCESS INTERNAL ERROR; CALL NOT VALID IN CURRENT STATE |

264 means that it got no answer in time; 267 that it read an answer and did not accept it. The numbers are in
`Reference-Manuals/ND-60.128.5 EN SINTRAN III Reference Manual.md` and `Reference-Manuals/ND-860228-2-EN SINTRAN III Monitor Calls.md`; the
manual says of 267 only "Internal error in remote file access." `Operations/SINTRAN/ND-30.003.007 EN SINTRAN III System Supervisor.md` has it
as serious event number 26.

No COSMOS program holds the text. It is in SINTRAN's own segment `014-S3ERRP` (version K), from file offset `0x2456`, as ND ASCII with the
parity bit set and `'` at the end of each message. The five above stand one after the other in the order of their numbers. The segment has
other texts too, and the distance between a message's place and its number is not the same everywhere (120 at errors 62 and 69, 112 at 180 to
183), so the place does not give the number.

**Which code raises 267 has not been found.** The value `0x00B7` is not in the segment of FSART, the program that COSMOS starts for file
access, nor in `022-S3RFAC` (S3 Remote File ACcess) of version K. Segment `033-S3XMSGP` has `000267` at 132236, but that is an
instruction:

```
132233  050272  LDT -106
132234  142060  SKP IF 0 UEQ ST
132235  124003  JMP 3          ; -> 132240
132236  000267  STZ -111       ; reached when the skip IS taken
132237  124004  JMP 4          ; -> 132243
```

On the ND-100 a small number is often also the code of an instruction, so a search for a value finds many places that are not constants.

## 5. Where FSART is

`COS-FSART-E02.MODE` loads the program into a segment of its own:

```
NEW-SEGMENT FSASG,,DM,,,,,
READ-BINARY (COSMOS-BASIC)COS-FSART-E02 FSASG,,,
DECLARE-PROGRAM FSART,,,
CHANGE-RT-DESCRIPTION FSART 40 FSASG 0 0,,,,
```

`LIST-SEGMENT FSASG` on D100:

```
FIRST PAGE:       100B    LENGTH:      41B
SEGMENT FILE:       0B    MASS. ADR: 15674B
WPM RPM FPM
DEMAND OK
```

- The first page, 100 octal, gives load address `(64 * 1024) & 0xFFFF` = 0.
- The length, 41 octal = 33 pages, is 67584 bytes; the file `COS-FSART-E02.BPUN` has 66074.
- It is on `SEGFIL0:DATA`, page 15674 octal = 7100: bytes 14540800 to 14608384 of that file on this system.

`LIST-PORTS` on D100 shows FSART with ports 3, 9 and 14, and `FS-ADMINISTRATOR` says "No of FACs attached: 30". `COS-FSART-E02.BPUN` is in
`SINTRAN/XMSG/`; it begins with a loader of 38 words in octal text, with parity, and then the binary part (`aa02 aa01 340a` ...).

## 6. Inside the file server

`COS-FA-SERV-E04.PROG` is described in [COS-FA-SERV-E04-Analysis.md](COSMOS-RE/Analysis/COS-FA-SERV-E04-Analysis.md). Two remarks:

- Around `0x8c5d`-`0x93xx` are routines of the same shape (`0x8c5d`, `0x8c99`, `0x8cd4`, `0x8d26`, `0x8d74`, `0x8da7`), each of which builds
  a word of options, calls one XMSG function and translates the status. `0x8c5d` is the one for `XFRCV`, with bit 15 (`XFWTF`, wait). Whether
  `0x8c99` is one of them or the routine that handles requests is not settled.
- The translation has its own numbers: `0x4225` and `0x423F` mean that there is nothing to read, `0x4209` becomes `0x436B`, `0x4243`
  `0x4338`, `0x4244` `0x436C`, and everything else `0x433F`. These are statuses inside the program. What goes to the client are SINTRAN error
  numbers (0, 46, 48, 97, 129, 197, 211).

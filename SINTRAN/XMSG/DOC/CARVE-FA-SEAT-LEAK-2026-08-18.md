# How an FA client must end a conversation, or the file server loses a seat

`*FA-SERVER` gives each conversation one of its connection seats. An FA client (a program that reads or writes files on another
ND-100) gets the seat given back only if it ends the conversation with a `Release`, `0782`. A client that ends in another way, or not
at all, costs the server a seat for every transfer. After thirty transfers the server answers new connect letters with silence. The
link comes up, the letter goes out, and nothing comes back, which looks like a network fault.

## The two frames at the end

From [captures/ND-TO-ND-WRITE-2026-08-10/](captures/ND-TO-ND-WRITE-2026-08-10/) (`nd-to-nd-write.pcapng`), D102 writing a file to
D100:

```
client, Release   sub 2100 8284 0064 05b9 0066 03f9 000a   body 0782 0043 0004 8000 0000
server, Close     sub 2100 8284 0066 03f9 0064 05b9 0008   body 07c0 0004 0043 0000
```

- The body of both is type, **the sender's own conversation number**, then the other side's. So the two numbers are the other way
  round in the answer.
- The client's own number is the one it picked and stamps on every request. The server's number is the one the server stamps on its
  replies.
- The last word of the sub-header is the length of the FA body: `000a` for the ten-byte Release, `0008` for the eight-byte Close.
- `frameFlags` is `0x82` and `role` is `0x84`, here and in every other FA message of that capture, from both machines:

```
FA kind   frameFlags  role   count
0x0782      0x82      0x84     2      Release
0x07a2      0x82      0x84    30      ShortAck
0x07c0      0x82      0x84     2      Close
0x07d2      0x82      0x84     1      ConnectConfirm
0x07f0      0x82      0x84    30      Request/Reply
```

What `8000` in the Release means is not known.

A second ND client, D100's own `COPY-FILE` against a file server on Windows, ends in the same way: it sends
`0782 0082 000E 8000 0000` and accepts the answer `07C0 000E 0082 0000`.

## What was measured with a wrong end

`X-C` -> `LIST-NAMES` shows the count "Free SPs" for every named server. With a client that ended with the server's own message, `07C0`, with
the two numbers swapped and with `frameFlags 0x96` / `role 0x00`:

| event | Free SPs |
|---|---|
| straight after `FS-ADMINISTRATOR` / `START-SERVER` | **30** |
| one refused create, then one successful overwrite | **28** |
| one more successful push | **27** |

One seat per transfer, whether the transfer succeeded or was refused, and none came back while it was watched (minutes, not a night).
What the client sent instead, and what it did to D100:

| Last frame of the client | Result |
|---|---|
| `07C0`, numbers swapped, flags `96`/`00` | transfer works, one seat lost |
| `07C0`, numbers swapped, flags `82`/`84` | transfer works, one seat lost |
| `0782`, numbers swapped, flags `96`/`00` | free seats went from 26 to 0, and `*FA-FSA` was gone from `LIST-NAMES` |
| `0782`, numbers swapped, flags `82`/`84` | `*FA-SERVER` and `*FA-FSA` both gone from `LIST-NAMES` |
| `0782`, own number first, flags `82`/`84` | the server answers `07C0` and the seat comes back: three pushes and two pulls, 29 free before and after |

**A Release that names the wrong conversation takes down the file server.** A Close with the same mistake does no visible harm.

## A refused transfer must also end with a Release

The seat belongs to the conversation, not to the transfer. A client that stops when the server refuses a file has still to send the
Release, and wait until it is out. Measured with a client that does so, against a server with 27 seats free:

| what | count | seats after |
|---|---|---|
| refused create (`PRST:TXT` already exists) | 3 | 27 |
| refused pull (`NOSUCH:LIST`) | 2 | 27 |
| successful pull, 108561 bytes | 1 | 27 |

## Who gives the seat back

The COSMOS Programmer Guide (ND-60.164.3) says how a seat is taken:

> XROUT will look at the free connection counter for portName and if this is greater than zero,
> **XROUT will decrement the counter** and forward the whole message to portName.

and how the owner of a port changes the count itself:

> After opening a connection port using XMPOPCN, **a task can later increment** (when the
> connections become available) or decrement ... the free connection counter associated with that
> port.

That call is `XMPINFC`, service `XSNSP` = 0o121 = 81 (`SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT`, which holds the
numbers in octal). A room server written in PLANC gives its seats back with it: `xmpinfc(0, myPort, 1, 0)`. The file server does not
use it for that: when it closes the port of the conversation, the XMSG kernel tells XROUT. See
[COSMOS-RE/CARVE-ANSWER-FA-SEAT-RETURN-2026-08-18.md](COSMOS-RE/CARVE-ANSWER-FA-SEAT-RETURN-2026-08-18.md), section 7.

None of this is seen on the link. In the whole `nd-to-nd-write.pcapng` no frame carries `XSNSP`, and one frame is addressed to XROUT:
the client's opening connect letter. A client cannot give a seat back; it can only end the conversation.

An ND client shows as `*FA-USER` in `LIST-NAMES` while it transfers, and is gone afterwards.

## Looking at the seats, and getting them back

```
@X-COMM
X-C: LIST-NAMES        -> read the Free SPs column against *FA-SERVER
```

To get the seats back:

```
@FS-ADMINISTRATOR
FSA: SELECT-FSA,,,,
FSA(own system): START-SERVER 1,,,,     -> "No of FACs attached: 30"
FSA(own system): EXIT
```

If `*FA-FSA` is gone, `FS-ADMINISTRATOR` answers "Remote FSA is not running". Then `ABORT FSART` and `RT FSART` come first.

`START-SERVER` makes a new server each time (1, then 2). The old one stays registered, so `LIST-NAMES` can show two `*FA-SERVER`
entries, one with 0 free and one with 30. `ABORT FSART` and `RT FSART` cleared the old entries.

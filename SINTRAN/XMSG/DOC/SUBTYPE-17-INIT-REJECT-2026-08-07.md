# Subtype 0x17: INNAK, the refusal of a network initialisation

When an XMSG node announces itself on a new link (subtype `0x19`), a SINTRAN machine normally answers with `0x13`. It can also answer with
subtype **`0x17`**. SINTRAN's own name for that frame is **INNAK**. It did not stop the two systems from reaching each other.

## The frame

Header only, 14 bytes, no body. From two machines, in answer to node 19999
([captures/XROUT-SERVICES-2026-08-07/d103-asks-us.pcapng](captures/XROUT-SERVICES-2026-08-07/)):

```
from D100:  21 FE 00 17 4E 1F 00 64 FF FF FF FD 8F 69
from D103:  21 FE 00 17 4E 1F 00 67 FF FF FF FD 8F 66
```

| Word | Bytes | Meaning |
|---|---|---|
| 0 | `21 FE` | marker 1 = `0x21` as always; marker 2 = `0xFE`, where other frames have `0x13`, or `0x12` when relayed. What it means is not known |
| 1 | `00 17` | subtype `0x17` = 23 |
| 2 | `4E 1F` | destination 19999 |
| 3 | `00 64` / `00 67` | source 100 / 103 |
| 4 | `FF FF` | Flags 1: no sequence number, as in the announcement |
| 5 | `FF FD` | Flags 2 = `0xFFFD` = -3 |
| 6 | `8F 69` / `8F 66` | header checksum |

## Its name

`LIST-FRAMES` on D100 prints a **`Nettype`** column with SINTRAN's name for every frame in its tables:

```
 Addr.  Link   HAC Status   To  From  Refno Nettype Cnt1   Buff1 Cnt2   Buff2
163214      0 410I     0 19999   100  65535  INNAK     0 1201061    0 1247221
164600 152164 400I     0   100 19999  65535   INIT     0 1231654    0 1231654
164512 152164 400I     0   100   101  65535   INIT     4 1230472    0 1230472
163247      0 476I     0   103   100     21    ACK     0 1201040    0 1246001
163335      0 477I     0   103   100     23  * <->    14 1201061    8 1246001
```

`To 100, From 19999` is the announcement: SINTRAN calls it **`INIT`**. `To 19999, From 100` is the `0x17` frame: **`INNAK`**. `Refno 65535` is
`0xFFFF`, the Flags 1 of both. `ACK` is an acknowledgement and `* <->` a conversation that is up.

Flags 2 is -3, and ND's include file has `XENIR` = -3, *"Network layer initialization reject (purely internal)"*
(`XENIR=177775` octal in `XMSG-SYMBOL-L03.SYMB`). That the one is the other is concluded from the value and the name. Neither the XMSG
kernel (`XMSG-KERNEL-L03.BPUN`) nor XROUT (`XMSG-XROUT-L03.BPUN`) holds the word `177775`, `SAA -3`, `0x21FE` or `0x0017`, so the code
that makes the frame has not been found. The HDLC driver (`MP-P2-HDLC-DRIV.NPL`) was not searched for it.

A place in the kernel that could refuse an initialisation is `XHINI` (142203), which bails out on either of two tests:

```
142213  LDA -64
142214  JAZ 3           -> 142217
142215  LDA -74
142216  SKP IF DA EQL 0
142217  JMP 2           -> 142221    continue initialising
142220  JMP I -57       -> 142141    bail out
```

What the two words hold is not known.

## Why it is sent is not known

What it does not depend on:

- **The announcement.** An accepted one and a refused one differ only in the node number and the checksum:

```
accepted  2113 0019 dst=0066 src=0064 f1=FFFF f2=0001 ck=DE08   -> answered with 0x13
refused   2113 0019 dst=0064 src=4E1F f1=FFFF f2=0001 ck=904F   -> answered with 0x17
```

- **The node number.** Node 101 instead of 19999 got the same answer:

```
103->101   21FE 0017 0065 0067 FFFF FFFD DD20
100->101   21FE 0017 0065 0064 FFFF FFFD DD23
```

- **The LAPB layer.** In both cases the announcement is `I N(S)=0 N(R)=0`, and the answer `I N(S)=0 N(R)=1`.

Two accepted ones, in [device-online-100-102-103.pcapng](captures/ARCHIVE-2026-07/device-online-100-102-103.pcapng):

```
frame 2997   19 (INIT)   100 -> 102   F1=FFFF F2=0001     LAPB  I  N(S)=0 N(R)=0   "ROUTING"
frame 2999   13 (reply)  102 -> 100   F1=FFFF F2=0001     LAPB  I  N(S)=0 N(R)=1
frame 3030   19 (INIT)   100 -> 103   F1=FFFF F2=0001
frame 3037   13 (reply)  103 -> 100   F1=FFFF F2=0001
```

Both were sent by D100 to systems it already had links to. Whether a system that the other side does not know in some way is always refused
has not been tested.

## It is not fatal

With D103 - 19999 - D100 in a row, and names and routes defined on both SINTRAN machines, D103 could reach 19999, and then D100 through it,
although both sent INNAK to every announcement and got no answer to it:

```
  19999  L: *->19999
         T: *->19999
         A: *->19999
```

See [captures/TRANSIT-PROVEN-2026-08-08/SESSION-NOTES.md](captures/TRANSIT-PROVEN-2026-08-08/SESSION-NOTES.md). What the right answer to an
INNAK is, if there is one, has not been seen.

## What a system needs before others can reach it

`Operations/Cosmos/ND-30.025.02 COSMOS Operator Guide.md`, section 2.5.4:

> "When defining the route to remote systems, it is **not necessary to define the route to the
> adjacent system(s)**. By adjacent system we mean the system to which the local system has a direct
> link. In other words, the system that is physically connected to the local system with an HDLC or
> Megalink cable."

Section 2.5 gives the whole start-up:

```
SET-PRIVILEGED
DEFINE-LOCAL-SYSTEM,999                 <- optional; XMSG does it at init in this version
DEFINE-REMOTE-NAME,,MAIN,999            <- a NAME for every system, adjacent or not
DEFINE-REMOTE-NAME,,FORMAT,998
DEFINE-REMOTE-NAME,,BATCH,997
DEFINE-REMOTE-NAME,,TEST,996
DEFINE-SYSTEM-ROUTE,,BATCH,FORMAT       <- ONLY for the NON-adjacent ones
DEFINE-SYSTEM-ROUTE,,TEST,FORMAT
START-LINK,1360,,,-1,,
```

FORMAT is the adjacent machine and gets **no route**. BATCH and TEST are behind it and get one. The COSMOS guides have no command that
defines a link; `START-LINK` starts the line.

With a route the wrong way round (on D100, 19999 by way of D103, which itself lies behind 19999) `LIST-ROUTING-INFO` shows:

```
19999  L: *->19999
       T: *, but no access to system 19999
       A: *, but no route to system 19999
```

A node in the middle that tells D100 it reaches 103 "via 100" gives a loop:

```
    103  L: *->19999->103
         T: *->19999->100->19999->100->19999->100->... *Loop suspected*
         A: *->19999->100->19999->100->19999->100->... *Loop suspected*
```

`L:` is the local table, `T:` and `A:` come from what the other nodes answer.

Section 2.5.5 says that `LIST-ROUTING`, answered with all CRs, **initialises the network**.

## Names, and a link to itself

- **The name table and the kernel tables are separate.** After a restart of the whole machine the XROUT names were still there, while the
  system and link tables were empty. `STOP-XMSG` / `START-XMSG` clears the names, also the machine's own.
- **A link can be connected to itself.** An emulated HDLC line that dials a TCP port on its own PC can reach itself when nobody listens
  there. `LIST-LINKS` then shows `State Run`, with the machine's own number as `Sysid`:

```
No  Addr. State Sysid Rcv Xmit  Lun Timeout  Soft-stat-hard TXData/Retry/RXBad
 1 152164  Run   103 40RR 40RR 1360  10/Off       0       0          0/0/0
```

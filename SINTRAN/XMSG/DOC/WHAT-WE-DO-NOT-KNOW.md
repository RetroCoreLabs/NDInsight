# What we do not know

The open questions about XMSG, COSMOS and TAD: what is known about each, and what would settle it. After them come
facts that were settled on the way and that are easy to get wrong.

Unless said otherwise the measurements were made on emulated ND-100s (RetroCore) running the real SINTRAN III and
XMSG release L: D100 (system 100) and D102 (system 102). System 19999 is a program on a PC that speaks XMSG over HDLC.

---

## 1. Open questions

### XROUT reports 413B.5B (XXSTA) and 413B.10B (XXLUP) at start

Seen on the console at every SINTRAN M start, once XMSG is started from the boot files:

```
ERROR   * 413B.5B * <date> * XROUT.22141B
          Product unknown
          Error code unknown
          Parameter list is dumped:
             0B 117B  60B  60B

ERROR   * 413B.10B * <date> * XROUT.22141B * D210.210
          Product unknown
          Error code unknown
          Parameter list is dumped:
             2B 360B
```

What is known:

- The first number is the reporting product, the second its event code (ERS watchdog manual,
  `Installation/Installation-Description/ND-895230-1A-EN.md`, "Central Concepts"). Product 413B
  is not in the watchdog's list of known reporters (same file), which is why it prints
  "Product unknown". The watchdog lacks the TEXT; XROUT really reports these events.
- In `SINTRAN/NPL-SOURCE/SYMBOLS/M06/XMSG-SYMBOL-LIST.SYMB.TXT` the full values have names:
  041305B = `XXSTA`, 041310B = `XXLUP` (base `XCXXX` = 041300B).
- They are NOT the XMSG crash codes in `xmsg-constants.json` (a different numbering).
- XMSG and TCP/IP start and work after both.

Not known: what either event means, or what the parameters (`0 117 60 60`, and `2 360` with `D210.210`) are. The names
suggest "XMSG started" and "link up to system 210"; that is a guess. The XROUT code that makes the reports would tell.

### What in a file transfer makes XMSG stop with code 27?

Code 27 is octal, 23 decimal: `XXHER`, *Error in HDLC Driver or interface to it* (`nd-files/XMSG-VALUES-M.SYMB` line 352). It is raised
in `ZLKIL`, where XMSG takes a link down. Full description in
[captures/XMSG-CRASH-2026-08-22/](captures/XMSG-CRASH-2026-08-22/README.md). Measured:

 - Every death prints `XMSG ERROR CODE: 27` at
   `PHYSICAL ADDRESS 141204`. Identical every time back to 2026-08-04, so the fault is
   **deterministic**, not a timer on uptime and not "the machine being unstable".
 - **6 for 6, every death follows an FA file transfer** - push OR pull.
 - **The gap has no period**: during-transfer, ~30 s, 4 min 38 s, 4 min 48 s, ~3-6 min, 8 min 39 s.

 - Not a lost connection seat: `X-C LIST-CONNECTIONS` for the other system showed both tables empty minutes after a
   finished transfer.
 - Not lack of space: kernel free space read 4273 words in every sample, also minutes before a stop.
 - Not a link restart: four STOP-LINK/START-LINK cycles gave no stop.

One more case: a program that served three terminal sessions was killed while the sessions were open, and the ND-100's XMSG
stopped in the same way:

```
ERROR 46 IN DUMMY AT 34360; XMSG FATAL ERROR - INTERNAL ERROR OR INCONSISTENCY
XMSG ERROR CODE:      27; PHYSICAL ADDRESS:  141204
ERROR 53 IN XROUT AT  21661; USER ERROR
SUBER
```

After such a stop every network command answers *"XMSG is either not generated, not loaded or not started"* while local
commands still work. That is the quickest way to tell a dead XMSG from a dead link.

XROUT writes `XMSGDUMP-A` (segments 33/34), `-T` (tables) and `-B` (buffers) at every stop. Two tables of the
table dump (38912 bytes), the message table and the receive frame table, have been found; the rest has not been decoded.

### What does XRMFL (34) mean in practice?

`XRMFL` is "Remote system message table space full". A connect letter to D100's file server was refused with a control
datagram with bad status (`XDTYP` 0x0007 = CO+UT+BA) and the reason in header word 5, `XDSCR`, as a negative number:
`0xFFDE` = -34. In the same way `0x0017` with `0xFFFD` = -3 is an InitializationNak with `XRDDF`, "Another port already has
this name".

- It is not D100's own message table: `LIST-UTILIZATION` showed `Message table: limit 256, max used 34, in use 4` at the same
  time.
- It can go away by itself: the same transfer went through a few minutes later with nothing changed. In another case it
  stayed through a link cycle, `REMOVE-SYSTEM`, and restarts of XMSG and COSMOS.
- It is not in the frame: a letter that was accepted and one that was refused differed only in `Flags1` and the checksum.

Not known: what it counts, what uses it up and what gives it back. The code in XROUT that gives the error has not been
found.

### Why do file transfers sometimes stop half-way?

A push stopped after 21, 19, 10 and 8 blocks, without an error at either end. Part of the cause is known: a lost
connection seat for each transfer ([CARVE-FA-SEAT-LEAK-2026-08-18.md](CARVE-FA-SEAT-LEAK-2026-08-18.md)). Starting the file
server again gives 30 new seats. A half-sent file stays OPEN, and SINTRAN sets the new length at CLOSE, so the name still
holds the OLD contents: check the byte count with `FILE-STATISTICS`.

### "No access" although the friend entry is there

`LIST-ROUTING-INFO` can say `no access to system 19999` while `LIST-FRIEND-SYSTEMS`, `LIST-SYSTEMS` (Access `*----F`) and
`LIST-UTILIZATION` all show the friend entry. Connect letters are then refused. What the check reads is not known. The entry
for a system in the kernel (section 3) has both the friend bit and "Link to use (or 0 if not accessible)". See
[FRIEND-SYSTEMS.md](FRIEND-SYSTEMS.md).

### What does RXBad count?

`LIST-LINKS` prints `TXData/Retry/RXBad`. RXBad was seen to go up by exactly one for each refused connect letter (48 -> 52 for
four letters, 11 -> 14 for three), and by 4 to 7 when the other end restarted its link, with a single data frame sent. There
is no such counter in the HDLC driver source ([HDLC-ALL.md](../../Devices/HDLC/HDLC-ALL.md)), so it is counted above it;
duplicates are one explanation. The code that counts has not been found.

### How high may a system number be?

`9800-9999` are virtual systems (POF tables `XSVSL=9800`, `XSVSH=9999`). 9999 was refused for an ordinary system and 19999
accepted. Nothing found in the manuals explains the rule.

### File access

| Question | What is known |
|---|---|
| Where the code `A2 4104` comes from | The server sends it for an operation that needs an open file when none is open. It is no error number found in the manuals, and the code that makes it has not been found. See [CARVE-FA-READ-REFUSAL-2026-08-18.md](CARVE-FA-READ-REFUSAL-2026-08-18.md) |
| QFORM classes 4, 5 and 6 | Seen in captures, never decoded |
| The bit in the read ladder | Only *when* it is set is known, not what it means (`protocols/fa-qform.json`) |
| Who owns the connection number in a listing? | D100 went on naming `0x0042` while the other end gave a new number in each confirm. A capture of a listing between two NDs would settle it |

### TAD

 - **Does a release L machine still send REJE (0xFE), EDRS (0x29) or TREP (0x2A)?** All three are in the L07 and M06 symbol
   tables and the J driver uses all three, but none has been captured.
 - **What the SYCN values 0x0002 / 0x0003 / 0x0006 / 0x000A mean.** The J driver shows the channel and the one-word
   payload and nothing else.

 - **The FBSI (0x15) payload `01 08`.** The driver's buffers are `NOBUFF` buffers of `FBSIZ` bytes,
   so the pair could be that, or `FBSIZ = 0x0108 = 264`, or neither. TADADM builds the trailer and
   TADADM is on segment SG36, which is not in this source. Speculation only.
 - **The names of the raw setup opcodes 0x06 / 0x07, and of the 0xFD notify.** `7CORQ=000006`,
   `7CORS=000007` and `7POLL=000375` sit at exactly those values in the J symbol table - but the
   `7`-prefix symbol space carries several unrelated families with overlapping small values, so this
   is a VALUE MATCH ONLY. They stay raw in the code until captured semantics confirm them.

 - **The last two parameters of the accept.** Real machines send `01 02 0000 / 02 02 000A` and also `0001 / 0009`. Sessions in
   use and free, adding to ten, is refuted: two connects to the same server in one capture keep the same pair. It is the
   same through a capture and differs between captures. D100 accepted both. (B3)
 - **How the server chooses the 7LUN value** (0x04 in one capture, 0x02 in another). The terminal's logical unit number is
   768 + this value, seen live: value 2 gave `TAD LOGICAL UNIT NO: 770`.

The last two are set by TADADM on segment SG36, which is not in the J source. See
[XMSG-NPL-SOURCE-AUDIT.md](XMSG-NPL-SOURCE-AUDIT.md).

### PLANC programs

| Question | What is known |
|---|---|
| Does an XMSG arrival wake a BACKGROUND program that is passive in `WaitForRestart`? | Not known |
| Does `InByte` in no-wait mode return error code 3? | From the `NoWaitSwitch` entry, which says so for no-wait calls in general |

---

## 2. Wire fields that are only partly understood

The same statements, field by field, are in `protocols/sintran-wire.json`.

| # | Question | Status |
|---|---|---|
| W1 | The ND link **connection-confirm** byte `0x1F` | D100 answered it by going on to data, so it is accepted. The low nibble is inferred from "every control frame ends in F" |
| W2 | The **low nibble** of the disconnect-request family (`0x6F`) | Unverified. Only the by-network-service variant has been seen |
| W3 | Every field of a connection confirm except the sender link id | Unverified: no confirm from a real ND has been captured |
| W4 | Is echoing the session token **required**, or only observed? | Unverified through `0x01FF` |
| W5 | Subtype `0x17` as an init reject | See [SUBTYPE-17-INIT-REJECT-2026-08-07.md](SUBTYPE-17-INIT-REJECT-2026-08-07.md) |
| W7 | The start value of XROUT's random number generator | Its memory cell is known, its contents are not |
| W8 | The rules for the single bits of the frame flags | Not all known: copy whole combinations from captures, do not build them bit by bit |

---

## 3. Settled: the protocol

**Magic number** = `system << 16 | port << 7 | random`, checked against `LIST-PORTS`:

| magic | hex | system | low 16 bits | port | random |
| --- | --- | --- | --- | --- | --- |
| 6554960 | `0x640550` | 100 | 1360 | **10** | 80 |
| 6555305 | `0x6406A9` | 100 | 1705 | **13** | 41 |

**Header word 6 is a checksum**, not a channel and a counter. Different headers give different checksums; swapping source and
destination does not change it. Example: `~(0x2113+0x000E+0x0064+0x4E1F+0x0000+0x0400) = 0x8C5B`. An old "link seed" is
the part of this sum that does not vary: `0x0010 + 0x9029` and `0x0415 + 0x8C24` are both `0x9039`.

**Flags1 goes up by one for each new datagram and a repeat keeps its number.** An answer carries the sender's own next
number, not the number of what it answers. From `conn-to-d102-from-100.pcapng`, a real ND as server:

```
client 100:   connect 00f8    session-setup 00f9    reply 00fa
server 102:   accept  012f    port-assign   0130    DUMM  0131
```

**Do not start again at 0.** The other system keeps the number it expects next, and frames behind it are dropped without
an answer. The machine shows the number: `X-C` -> `LIST-SYSTEMS` -> XROUT system `100` -> system `19999`:

```
                                       Sequence no.   Timeout             Hops
Address  Sysno  State    Link Subaddr  Send-receive  Send-recv  Access  WAN/LAN
1211535  19999      4  152164       0    64      65   200  150  *----P    0/1
```

The columns are decimal. `receive 65` is the next Flags1 that D100 expects.

**A new connect letter gets its answer as the same buffer with the service byte replaced**: `1B41` (serial 0x1B, XSLET) comes back
as `1B02` = status 2, `XRUNN`, "Unknown name (of server or system)". XROUT service numbers start at 64, so a small number in
that byte is a status.

**A server uses one port for the whole time it runs.** In captures D100's file server answers from `0x05AD` in nine
captures and from `0x05AE` in two later ones. The port number itself has no meaning.

**The system number in the TAD port assignment is two bytes**: `07 05 00 00 66 04 C2` is tag, length 5, zero, system 0x0066,
port 0x04C2.

**TAD opcodes are in the symbol tables**: `SINTRAN/NPL-SOURCE/SYMBOLS/K03/*.SYMB.TXT`, octal (`7DUMM=000030` is 0x18). K03 to L07
only adds symbols (`78MOD=000054`, 0x2C, 8-bit mode, and `7UMOD=000053`, 0x2B); L07 to M06 changes none of the opcodes. The same
number is used in more than one group: `0x08` is both `7ESCA` and `7CUTY`, `0x0C` both `7TMOD` and `7SATY`. For XMSG symbols use
`SYMBOLS/*/XMSG-SYMBOL-LIST.SYMB.TXT`; names are used again there too (`XSCMG` is 2 in one block, while the service number is
octal 110, ND Communication Guide section 4.4.2.11).

**Padding in TAD data**: an element is `[optional pad 0x00] [type] [count] [data...]`, and the pad is there when the write position
is ODD (`WRMHEAD` in the NPL source, `IF TDBTPT BIT 0 THEN`). Follow the position; do not guess from the byte.

**Ethernet between two NDs is lock-step**: in `ethernet-conn-to-D100-from-102-WORKING-2026-08-01.pcapng` each data frame is
acknowledged before the next is sent.

### The kernel's entry for a remote system

From `SINTRAN/XMSG/nd-files/XMSG-POFTABS-L03.SYMB`, one block for each known system:

```
DISP XS5LN=0
  INTEGER XSCHN    % Chain word thru active or free blocks
  INTEGER XSSID    % System id (0 if free)
  INTEGER XSLNK    % Link to use (or 0 if NOT ACCESSIBLE)
  INTEGER XSSAD    % Secondary address (if via gateway)
  INTEGER XSSSQ    % Send sequence number
  INTEGER XSSCN    % Send control and counter (0-dead, <0 init, >0 run)
  INTEGER XSRSQ    % Receive sequence number
  INTEGER XSSTA    % System status word
  INTEGER XSHOP    % No of hops to this guy

% Bits in XSSTA
% Bits 0-7 are reserved for 'Option-Version-Protocol' (ie. remote X5VRS).
SYMBOL 5SFRI=10  % Indicates that this system is defined as friend
SYMBOL 5SLEC=11  % Checksum on datagrams enabled in local system
SYMBOL 5SREC=12  % Checksum on datagrams enabled in remote system
                 % If both 5SLEC and 5SREC are set, a checksum is provided
                 % (and checked) on the transport layer header and data.
SYMBOL 5SDCE=13  % Set if checksum error detected on datagram
```

- The friend flag is a BIT in this word, not only an entry in a friend table.
- A checksum is used only when `5SLEC` and `5SREC` are both set, so `DISABLE-CHECKSUM` at one end is enough to turn it off.
- Bits 0-7 hold the OTHER system's protocol version. No `LIST-` command shows it.

### The Access column of LIST-SYSTEMS

Read from the X-C program (`XMSG-COMMAND-L03.PROG`, file offset `0x29AA`, with the texts at `0x8ADA`):

```
"  *", 5SREC,$B0,"--","<=" ;  5SLEC,$B0,"--","=>" ;
      (XSSID=T3,"O",<>), (XSSID><T3,FXSEX4,<>)
      5SFRI,$B0,"P","F" ;
```

So `*<=--P` means: `5SREC` set (`<=`, checksum enabled in the remote system), `5SLEC` clear (`--`, not enabled in the local
system), and not a friend (`P`; a friend shows `F`). `O` is the machine's own system. It is not a list of access rights.

---

## 4. Settled: working with X-C

**`HELP` lists every command**; it asks `Commands?`, and RETURN gives all. `?` lists only what is new in the release.

**The prompts keep the last answer.** A bare CR at `XROUT system?` does not mean "local"; it takes the value typed last. Always
type the system number.

**The first parameter is often the XROUT to ask, not the system you mean.** `REMOVE-SYSTEM 19999` asks XROUT on 19999, which may
be the one that cannot be reached. Answer the prompts instead: `XROUT system? 100`, `System? 19999`. `DEFINE-FRIEND-SYSTEM 19999`
does take the system first. More in [FRIEND-SYSTEMS.md](FRIEND-SYSTEMS.md).

**`REMOVE-SYSTEM` works only with the link stopped**; otherwise it answers `Illegal system number parameter`. It does not
remove the NAME: `DEF-REMOTE` afterwards answers "Another port already has this name". No command removes a remote name;
the call `XMPCLNM` does.

**A neighbour needs no route.** `ND-30.025.02 COSMOS Operator Guide` section 2.5.4: "it is not necessary to define the route to
the adjacent system(s)". `T: *, but no route to system 19999` for a system on the other end of the machine's own HDLC cable is
correct, and `DEFINE-SYSTEM-ROUTE` refuses a system as its own via. The line to look at is `A: *->19999`.

**`LIST-LINKS`**: `Run` is a working link; `Call` means that it still sends SABM, for example because nothing is at the other
end.

**`LIST-PORTS`** (RETURN at "Record address?") prints the port table with the task that owns each port:

```
 No  Address  Owner-task     Qhead  Qlen  Chain WAK IOW CURMES
  1  160014 152554 XROUT        0    0      0    0   1       0
  6  160057 153026 FSART        0    0      0    0   0       0
  8  160075 152616 BAK03        0    0      0    0   1  161636
  9  160104 153026 FSART        0    0      6    0   0       0
 11  160122 153174 BAK12        0    0      0    0   0       0
 12  160131 153026 FSART        0    0      9    0   0       0
```

`BAK03` is background job 3, so the job number of a background program can be found here. `IOW 1` probably means that the
owner waits on the port [inferred].

**`LIST-NAMES <system>`** lists names with port and **free session points** (seats). Look there before blaming a transfer: a
server with no seats left does not answer. `LIST-MESSAGES` lists messages with From-port, To-port and owner.
`LIST-UTILIZATION` prints every table with limit, highest use and present use. 5 receive frames in use on an idle machine is
normal. `LIST-CONNECTIONS` does not show file access conversations.

**More commands**: `SET-ADVANCED-MODE` (prompt `X-C(Adv):`) and `DEBUG-MODE-ON` give `Debugprint-On/Off`, `Systemmode-On/Off`,
`Monitorcall-On/Off`, `XMSG-Call`, `Get-Link-State`, `Define-Alternative-Link`, `Lock-POF` and `Dump-XMSG`. `DEBUGPRINT-ON` prints
each XMSG call the X-C program itself makes. End with `DEBUGPRINT-OFF` and `CLEAR-ADVANCED-MODE`.

**After a restart of XMSG** the link table is empty and the remote names and friend entries are gone: define the names, start
the links, and grant the friends last ([BRINGUP-ORDER-AND-TRAPS-2026-08-18.md](BRINGUP-ORDER-AND-TRAPS-2026-08-18.md)). The boot
files start COSMOS, which takes a few minutes; `*FA-SERVER` in `LIST-NAMES` shows when it is ready.

---

## 5. Settled: SINTRAN commands and programs

**Names of files on another system**: put the quotes around the FILE NAME only, and only to create a file.

```
    D19999(SYSTEM)."NEWFILE:TXT"        correct
   "D19999(SYSTEM).NEWFILE:TXT"         UNKNOWN REMOTE SYSTEM NAME
```

**Batch**: a job starts with `@ENTER <user>,<password>,<project>,<max time>`, with two commas when there is no password, and
ends with two ESC bytes (octal 33). Batch processors are numbered from 1, so `LIST-BATCH-QUEUE 0` answers `NO SUCH BATCH` on
every machine; `LIST-BATCH-PROCESS` lists them (`IDLE` = running, `PASSIVE` = stopped). `APPEND-BATCH` does not create the
output file: without it the job ends with `BATCH OUTPUT ERROR`, `FILE ERROR NO.: 56`, `NO SUCH FILE NAME`. Batch output has the
high bit set in every character. An empty queue just after an append means that the processor has taken the job.

**Receiving in PLANC**: a successful `XMPFRCV` returns **XMOK (0)** as status; the message type comes in the `msgType`
parameter. (Appendix G of `ND-60.164.3 EN COSMOS Programmer Guide` tests `IF RETURNSTATUS >< XMOK` first.)

**A letter to a named port arrives with its XROUT header in front.** Twenty-five bytes, decimal:

```
123  65   0  12  255  10 | 67 72 65 84 45 76 79 66 66 89 | 1  5  79 78 78 89  0  0  0
```

Split:

| Offset | Bytes | Meaning |
| --- | --- | --- |
| 0 | `123` | the SERIAL NUMBER the sender passed to `XMPBLET` - ours is literally 123 |
| 1 | `65` | service code (`XSLET`, send letter) |
| 2-3 | `0 12` | 12 - length of the rest of the letter |
| 4 | `255` | parameter type: string |
| 5 | `10` | parameter length: 10 characters |
| 6-15 | `67 72 65 84 45 76 79 66 66 89` | `CHAT-LOBBY`, the destination port name |
| 16.. | `1 5 79 78 78 89 ...` | OUR payload: kind 1 = kJoin, name length 5, then the name |

The payload starts at 6 + the length of the port name. A server with a connection port must give the seat back itself with
`XMPINFC(0, myPort, 1, 0)` when it is done.

**Addresses in PLANC**: `ADDR` of a `BYTES` parameter is the address of the caller's own array, and may be given to `XMPFREA` or
`XMPFWRI`. An address is 16 bits: `XMP-B02:IMPT` declares `TYPE XMUSERADDRESS = INTEGER`. The line above it, `modify XMUSERADDRESS =
INTEGER4`, is a comment for the MC68000. Forcing an address to 32 bits gives a wrong number, with only a warning from the
compiler: `*** WARNING - ILLEGAL DATA-ELEMENT TO BE CONVERTED`.

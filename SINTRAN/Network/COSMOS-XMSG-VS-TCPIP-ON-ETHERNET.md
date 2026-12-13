# Networking on SINTRAN III: COSMOS/XMSG, your own TCP/IP program, and the built-in TCP/IP services

A programmer's comparison of three ways a SINTRAN III machine uses an ND Ethernet II
controller (ND-110063, PCB 3094):

- **A** - COSMOS / XMSG over Ethernet (ND product 210580, the ENCOS firmware);
- **B** - writing your own TCP or UDP program with the socket library SLIB (ND-211566);
- **C** - the services that come with the COSMOS TCP/IP Gateway (ND-211185): telnet and FTP servers.

**Rules used here.** Every fact names its source (path, then page or section). A claim with no
source found is marked **NOT VALIDATED**. Text marked **INFERENCE** is a reading of sourced
facts, not a sourced fact. Paths are relative to the repository root.

---

## 0. The one thing to understand first

The Ethernet II card is a computer of its own: an MC68000 with 512 KB of RAM and no EPROM. The
ND-100 downloads the card's whole program into it at start-up, as four 128 KB banks
(`*-B0..B3:BPUN`). Which network the card speaks depends on **which program is downloaded**:

| Downloaded program | Product | Speaks | XMSG name of the card |
|---|---|---|---|
| `ENCOS-SER-B0..B3-B<rev>:BPUN` | COSMOS Ethernet Option 210580 | COSMOS (802.3 + LLC) | network server `ENNS<n>` |
| `TCP-SER-B0..B3-D02:BPUN` | COSMOS TCP/IP Gateway 211185 D02 | TCP/IP (DIX 2.0, ARP, IP, TCP, UDP) | `*TCP` / `*TCPn` |

Sources:
- 68000, 512 KB, no EPROM, downloaded; two firmwares for one board, `ENCOS` (`*XM-ENNS0`) and `*TCP`: `Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` section 1.
- ENCOS file list: `Installation/Installation-Description/ND-210580-02-EN.md` page 2.
- TCP-SER banks are 68000 memory images, not ND-100 code: `Installation/Communication/TCP/README.md` section 7.
- COSMOS framing is LLC1/MAC (802.3), ARPA stack is LLC1/DIX: `Reference-Manuals/Devices/ND-12.055.1 EN Ethernet II Controller.md` Appendix C, as quoted in `SINTRAN/XMSG/DOC/COSMOS-RE/HOW-ND-SHIPPED-TCPIP-PRODUCT-EVIDENCE-2026-07-26.md` section 4. (I read the quote, not the manual page itself.)
- `*TCP` / `*TCPn` naming, patched in place by interface number: `Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` section 8, question 7.

In **both** cases the ND-100 side reaches the card the same way: through XMSG messages carried by
SINTRAN's PIOC driver. The ND-100 never sees a raw Ethernet frame.

- SINTRAN's PIOC driver source carries an "N100-XMSG box" with an "XMSG FUNC REQUESTED" bit set
  by the PIOC, rings `ND100TOPIOC` / `PIOCTOND100`, and a "PIOC-MTAD kick":
  `SINTRAN/NPL-SOURCE/NPL/MP-P2-PIOC-DRIV.NPL` lines 10-60.
- The card firmware's single door to SINTRAN is `trap #2`, `D0 = 0x19`, which writes a doorbell
  that interrupts the ND-100 on level 12: `Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` section 2.
- "The ND-100 never sees a raw MAC frame in any shipped ND product. Every path crosses to the
  controller as XMSG / PIOCOS port messages." - `SINTRAN/XMSG/DOC/COSMOS-RE/HOW-ND-SHIPPED-TCPIP-PRODUCT-EVIDENCE-2026-07-26.md` section 8 (a project conclusion, marked there partly as inference).

### What "Ethernet Basic Software" is, and is not

The brief named "Ethernet Basic Software" as the layer that talks to the card for COSMOS. What the
sources show:

- ND-60.197.01 *ETHERNET Basic Software Programmer Guide* (product 210582A, about 1985) describes a
  **media user service**: a server process in the card, which a user program attaches to with PLANC
  routines such as `ENMPattach` (Attach to Server) and `ENMPSENDDATAGRAM` (Send Datagram).
  "The function establishes contact with the server running in PIOC ... The function increases the
  program's maximum XMSG space." Datagrams are at most 1502 bytes, "the maximum XMSG message size,
  minus 18 bytes used for communication between the server in PIOC and the interface on the ND-100."
  Source: `Reference-Manuals/ND-60.197.01 EN Ethernet Basic Software Programmer Guide.md`,
  chapter 4.1 (document page 19) and chapter 5.1, 5.4 (pages 23, 27).
- That manual is for the **two-board Ethernet I** interface, not the one-board ND-110063 (the import
  note at the top of the same file, quoting document page 3).
- The ENCOS file list for product 210580 contains no file named as Ethernet Basic Software
  (`Installation/Installation-Description/ND-210580-02-EN.md` page 2).

So: Ethernet Basic Software is a **separate programming interface for user-written link-level
protocols**, itself built on XMSG. **NOT VALIDATED:** that COSMOS (ENCOS) or the TCP/IP gateway is
built on Ethernet Basic Software on the ND-110063. No source read here says so.

---

## A. COSMOS / XMSG over Ethernet

### A.1 Layers, program down to wire

```
user program (PLANC / FORTRAN / MAC)
   |  XMP library routines (XMPFOPN, XMPFSND, XMPFRCV, ...)   or MON 200B directly
SINTRAN XMSG kernel (MON 200B)  - routing tables, ports, names
   |  PIOC driver in SINTRAN (MP-P2-PIOC-DRIV), message rings, level 12 interrupt
ENNS<n> network server  = ENCOS firmware on the Ethernet II card (68000)
   |  802.3 MAC + LLC1
Ethernet cable
```

Sources:
- MON 200B XMSGFunction: "Performs various data communication functions ... The programs may be in
  different computers in a network ... operates by sending and receiving messages. The COSMOS
  Programmer Guide (ND-860164) describes XMSGFunction." - `Developer/MON/calls/200B_XMSGFunction.yaml`
  (from ND-860228.2 EN pages 570-571).
- The XMP routine table (`XMPFOPN` open port, `XMPFGET` get message buffer, `XMPFRCV` receive,
  `XMPFREA` read, `XMPFCLS` close, and the rest): `Reference-Manuals/ND-60.164.3 EN COSMOS Programmer Guide.md`
  page 25 (file lines 825-845). The low-level form is section 3.1.1 "Open a Port (XFOPN)" and on,
  same file; `XFSND` page 272, `XFRCV` page 275 (table of contents).
- ENNS naming and the server being on the card: `Installation/Installation-Description/ND-210580-02-EN.md`
  page 4 ("ENNS1 ==> EtherNet Network Server 1. Where 1 is the same number as the thumbwheel
  setting"); page 5 `LIST-VERSION` shows `ENNS0 B01 210580 / COSMOS Ethernet I - IOC Server`, and
  the table shows ND-110063 identifying itself as "Ethernet II - XMSG Server" or "IOC Server".
- 802.3 + LLC for COSMOS: see section 0.

### A.2 What the programmer calls

A COSMOS program never names Ethernet. It opens an XMSG port, gets a message buffer, writes it, and
sends it to a port on a named system; XMSG routes it over whichever link (HDLC, X.21, X.25,
Ethernet) the operator defined. Calls: `XMPFOPN`, `XMPFGET`, `XMPFWRI`, `XMPFSND`, `XMPFRCV`,
`XMPFREA`, `XMPFREL`, `XMPFCLS` (or the MON 200B function codes `XFOPN`, `XFSND`, `XFRCV`, ...).

- Routine names: COSMOS Programmer Guide page 25, as above. `XMPFWRI`, `XMPFSND`, `XMPFREL` are
  not in the lines I read (825-845 cover XMPFALM..XMPFREA); they are named as used by the card
  firmware in `Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` section 6. **NOT VALIDATED**
  against the Programmer Guide table for those three.
- "Routing is chosen by the operator's link definitions, not by the program": **INFERENCE** from
  A.3 below; not quoted from a manual.

### A.3 Setting up a COSMOS connection over Ethernet

From the 210580 program description, page 6 (the warm-start example), run after XMSG is started:

```
@ABORT ENNS0
@RT ENNS0
@HOLD 0,0
@HOLD 5,2
@(UTILITY)XMSG-COMMAND
SET-PRIVILEGED
START-NETWORK-SERVER ENNS0,,,N
DEF-NETWORK-CONN OLE ENNS0,,0,0,0,0
...
LIST-NETWORK-SERVERS,,
LIST-VERSIONS
EXIT
```

- `START-NETWORK-SERVER` asks: server name (`ENNS0`), server system name (blank = local), window
  size (number of receive buffers, default 5), Wide Area Network Y/N (`N` = LAN) - page 4.
- `DEFINE-NETWORK-CONNECTION` asks: remote system (a name defined earlier with
  `DEFINE-REMOTE-NAME` in the XMSG start-up file), server name, server system name, remote DTE
  address ("Meaningless" on a LAN), and three cost fields - page 5 and page 6.
- `STOP-NETWORK-SERVER`, `LIST-ROUTES`, `LIST-NETWORK-SERVERS`, `LIST-VERSION` - page 5.
- One-time install: `@(210580: FLOPPY-USER)ENCOS-INJ`, which generates `(UTILITY)ENCOS-LOAD-D-B01:MODE`
  for the cold-start (HENT) file - pages 2-4.
- Monitor program `@(utility)encos-mon` for trace and statistics - pages 8-9.
- Seen on an emulated ND-100 on 2026-08-04, in one of eleven restarts: `START-NETWORK-SERVER ENNS0`
  answered `XMSG error code: -45` (XMSG not started), and every command after it, `START-LINK`
  included, failed the same way. The cause was not found. A system reached only over HDLC does not
  need `ENNS0`.

### A.4 Inside SINTRAN versus separate RT programs

| Piece | Where it runs | Source |
|---|---|---|
| XMSG kernel (MON 200B) | inside SINTRAN | `Developer/MON/calls/200B_XMSGFunction.yaml` |
| PIOC driver (message rings, level 12) | inside SINTRAN | `SINTRAN/NPL-SOURCE/NPL/MP-P2-PIOC-DRIV.NPL` lines 1-60 |
| `ENNS0` RT program (supervisor on the ND-100 side, started with `@RT ENNS0`) | RT program | `Installation/Installation-Description/ND-210580-02-EN.md` page 6; "Max/Min number of RT-descriptions: 2" page 1 |
| `POPWR` powerfail handler | RT program | same file, page 9 |
| the network server proper (COSMOS protocol) | on the card (ENCOS) | same file, page 2 ("Server for 110063, bank 0..3") |

The ND-100 `ENNS0` RT program is built from `ENCOS-ERR-II-B<rev>:BRF`, "Supervisor for 110063":
**INFERENCE** from the file list on page 2 and the RT start on page 6; the link between that file
and the RT name is not stated.

---

## B. Your own TCP/IP program: SLIB

### B.1 Layers, program down to wire

```
your program (PLANC; MAC through a PLANC shim; FORTRAN: see B.6)
   |  SLIB routines: SLinit, SLsocket, SLbind, SLlisten, SLaccept, SLrecv, SLsend, SLclose ...
SLIB library, linked into your program (SLIB-NRE-1B-B01 + SLIB-REE-1B-B01)
   |  messages to the TCP/IP software  (XMSG, MON 200B, read from SLIB's code - see B.4)
TCPP RT program on the ND-100  (holds the Ethernet card, logical unit 2240B)
   |  XMSG / PIOC driver
TCP-SER firmware on the Ethernet II card: TCP, UDP, IP, ICMP, ARP, LANCE driver
   |  DIX 2.0
Ethernet cable
```

Sources:
- SLIB as Application / SLIB / TCP-UDP / IP layers: `Reference-Manuals/ND-860372-1-EN.md` (SINTRAN
  SLIB Programmers Guide) page 15, section 1.3.
- TCPP holds logical unit 2240B: `Installation/Communication/TCP/RUNNING-TCPIP-ON-RETROCORE.md` section 4.1.
- "A program stopped with ESC leaves its listener behind. The TCP connection belongs to TCPP, not to
  the program" - same file, section 9.3.
- The firmware holds the BSD-style stack (protosw for raw/UDP/TCP, the TCP state machine, IP, ARP):
  `Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` sections 3-5.

**Conflict between sources, stated plainly.** ND's client user guide says "The TCP software is
implemented in ND-100 and the IP software is implemented in a separate controller" (ND-860284-1
section 1.3, as quoted in `SINTRAN/XMSG/DOC/COSMOS-RE/HOW-ND-SHIPPED-TCPIP-PRODUCT-EVIDENCE-2026-07-26.md`
section 3). The reverse engineering of the D02 firmware finds TCP, UDP and the full TCP state
machine **in the card** (`Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` sections 3-5). The
quote may describe an older version; which division applies to D02 at run time is what the
firmware shows. Why the guide says otherwise: **NOT VALIDATED**.

### B.2 The calls, in order - TCP echo server

From `Developer/Case-Studies/TCP-Echo-Server/ECHOPL.PLNC`:

| Step | Line | Code |
|---|---|---|
| include SLIB definitions | 38-39 | `$INCLUDE SLIBF00:DEFS` / `$INCLUDE (TCP-IP)SLIB:IMPT` |
| set sizes, choose card | 80-88 | `SLMaxPorts =: maxval.max_nports` ... `SLDominoPioc =: maxval.max_tcpdev` |
| start SLIB | 89 | `SLinit ( ADDR SocketHeap, maxval, NIL, SLMainTaskStackSize, NIL ) =: rstat` |
| open | 104 | `SLsocket ( af_inet, sock_stream, 0, sock ) =: rstat` |
| bind port 7, any address | 110-114 | `echoPort =: myaddr.sin_port` / `0 =: myaddr.sin_addr.in_l1` / `SLbind ( sock, myaddr ) =: rstat` |
| listen | 121 | `SLlisten ( sock, 1 ) =: rstat` |
| accept | 186 | `SLaccept ( lsock, csock, peer ) =: rstat` |
| blocking mode | 142 | `SLioctl ( csock, SLiocNBIO, ADDR ioArg, SIZE ( ioArg ) ) =: rstat` |
| read | 145 | `SLrecv ( csock, ADDR ( buf ( 0 ) ), bufSize, 0, got ) =: rstat` |
| write | 152 | `SLsend ( csock, ADDR ( buf ( off ) ), got - off, 0, sent ) =: rstat` |
| close | 163 | `SLclose ( csock )` |

`SLinit` "defines a work area in the caller's data space ... It also makes contact with protocol
servers" - `Reference-Manuals/ND-860372-1-EN.md` page 25, section 3.1. `max_tcpdev` picks the card:
`SLDominoPioc` (-1) tries Ethernet III (DOMINO) first, then Ethernet II (PIOC); 0..3 picks one card -
same manual section 4.1.2 (file lines 1008-1036), and `ECHOPL.PLNC` lines 76-77.

### B.3 The calls, in order - Finger server, a second worked example

From `Developer/Case-Studies/Finger-Server/FINGER.PLNC`:

| Step | Line | Code |
|---|---|---|
| read settings first | 943 | `readCfg` (opens `FINGER:CONF` with `MON50`, line 403; reads with `MON1`, line 414; closes with `MON43`, line 433) |
| start SLIB, retry for 10 minutes | 950-961 | `initSlib =: rstat` ... `MN104 ( 10, 2 )` - at boot SLinit gave 20229 SLEconstart "no contact with the packet level" until TCP/IP was ready (comment, lines 945-949) |
| SLinit itself | 932 | `SLinit ( ADDR SocketHeap, maxval, NIL, SLMainTaskStackSize, NIL ) =: rstat` |
| open | 963 | `SLsocket ( af_inet, sock_stream, 0, lsock ) =: rstat` |
| bind port 79 | 969-971 | `fingerPort =: myaddr.sin_port` / `SLbind ( lsock, myaddr ) =: rstat` |
| listen | 976 | `SLlisten ( lsock, 1 ) =: rstat` |
| accept | 984 | `SLaccept ( lsock, csock, peer ) =: rstat` |
| socket options | 746, 748 | `SLioctl ( csock, SLiocSNOACT, ... )`, `SLioctl ( csock, SLiocNBIO, ... )` |
| read the query | 752 | `SLrecv ( csock, ADDR ( rbuf ( 0 ) ), 128, 0, got ) =: rstat` |
| who is logged in | 167 | `MONITOR_CALL ( 330B, ldn, tbuf )` (TerminalStatus) |
| user details | 304 | `MON44 ( uname ( 0 : qUserLen ), uentry )` |
| write the answer | 877 | `SLsend ( csock, ADDR ( obuf ( off ) ), olen - off, 0, sent ) =: rstat` |
| close | 917 | `SLclose ( csock )` |

**Configuration.** `Developer/Case-Studies/Finger-Server/FINGER.CONF`: three settings,
`LIST ALL`, `LIST NONE`, `HIDE <USER>`; the shipped file holds `LIST ALL`. It is the program's own
file, read with ordinary file monitor calls - not a TCP/IP configuration.

**Is it registered with a TCP/IP service dispatcher?** No. The program listens on port 79 itself
(`FINGER.PLNC` lines 963-981). No source read here shows an inetd-like dispatcher in the ND TCP/IP
product; `AIP-SERVICES:SYMB` is a name-to-port table (`Installation/Communication/TCP/RUNNING-TCPIP-ON-RETROCORE.md`
section 6). **NOT VALIDATED:** that no such dispatcher exists - I only found none.

**Build and start.** `FINGER.MODE` compiles with `@PLANC-100-F00` and links with `@BRF-LINKER-C01`
(see B.5). It runs from a terminal (`@FINGER`) or as a batch job: `FINGERB.BATC` is
`@ENTER SYSTEM,,,32000` then `@FINGER` (the 4th field is maximum CPU minutes) and is started with
`@BATCH 2` / `@APPEND-BATCH 2 FINGERB:BATC FINGERB-LOG:SYMB` (`Developer/Case-Studies/Finger-Server/README.md`).
It **cannot** be an RT program: the first TerminalStatus (330B) call aborts it with `ERROR 15B`,
and the manual says that call is background-only (`Developer/Case-Studies/Finger-Server.md`
section 7; `Developer/MON/calls/330B_TerminalStatus.yaml`).

### B.4 Does SLIB go through XMSG, Ethernet Basic Software, or straight to the card?

What the sources show:

- Not straight to the card: the program needs TCPP running and holding the card
  (`Developer/Languages/Application/PLANC-TCP-UDP-SOCKETS.md` line 20; `ECHOPL.PLNC` lines 8-9), and
  its connections belong to TCPP (`RUNNING-TCPIP-ON-RETROCORE.md` section 9.3).
- SLIB reserves "small allocated messages ... for internal messages between Socket Library and TCP"
  and "large allocated messages" of 1024 bytes, and calls them "system resource-dependent" -
  `Reference-Manuals/ND-860372-1-EN.md` page 39, section 4.1.2.
- ND's own 2-bank link example for an SLIB server loads `xmp-100-2:brf`, the XMSG library, next to
  `SLIB-2B:BRF` - `Reference-Manuals/ND-860372-1-EN.md` page 117 (file lines 3782-3794).
- The ND-100 side of TCP/IP "registers as a system server and talks to SINTRAN through XMSG" -
  `Installation/Communication/TCP/README.md` section 2.

**READ FROM THE CODE (2026-12-06): SLIB talks to the TCP/IP software with XMSG, MON 200B.** The
symbol tables of `SLIB-NRE-1B-B01.BRF` and `SLIB-REE-1B-B01.BRF` (in
`Installation/Communication/TCP/x/D02-gateway-and-clients/TCP-IP/`, decoded with
`scripts/nd100_brf.py --json`) give four layers, each calling only the one below:

```
your program      SLinit, SLsocket, SLbind, SLlisten, SLaccept, SLrecv, SLsend, SLclose ...
   |              (SLIB-NRE: 35 units, contains NO monitor call)
   v
SLI... / SKP...   SLIB-NRE's internal SLI* routines call the SKP* "socket port" layer in SLIB-REE:
   |              SKPINIT, SKPOPEN, SKPCONN, SKPSEND, SKPWRIT, SKPREAD, SKPRECE, SKPRELE,
   |              SKPGETM, SKPWAIT, SKPHOME, SKPREMO ...
   v
XMP... + NK...    SKP* call the XMSG library XMP* (XMPFOPN, XMPFCLS, XMPFGET, XMPFREL, XMPFREA,
   |              XMPFWRI, XMPFSND, XMPFRCV, XMPFMST, XMPOPNM ...) and the NUCLEUS library NK*
   |              (NKCREPO, NKCRENA, NKOPENP, NKOPENR, NKCREME, NKSEND, NKRECEI, NKMOVE, NKCLOSE)
   v
monitor calls     every XMPF* routine = one MON 200B; XMPMN26 = MON 267B; the NK* unit = MON 347B
```

So the XMP library IS inside SLIB-REE (that is why the 1-bank D02 builds load no separate XMP
library), and the NUCLEUS routines are inside it too (which matches the `ECHOPL.MODE` comment that
loading `NK-100-1BANK` only prints Redefinition lines).

Checked by disassembly, not only by symbol: XMPFOPN (program addresses 014406-014432 in the
materialised SLIB-REE) disassembles with `nd100-dis` as a PLANC routine that does `SAA 12`, stores
the function code, then `MON 200 ; XMSGFunction`, i.e. XMSG function 12B. The other XMPF* routines
have the same shape (one `153200` word each, found by scanning the materialised image).

What each SKP routine calls (REF entries of its program unit in SLIB-REE, read 2026-12-06):

| SKP routine | Calls |
|---|---|
| SKPINIT | XMPCONF, XMPFPRV, XMPFDMM |
| SKPOPEN | XMPFOPN, XMPOPNM, XMPFCLS, NKCREPO, NKCRENA, NKCLOSE, SKUNUCL |
| SKPCONN | XMPFOPN, XMPBLET, XMPFMST, XMPFRCV, XMPFREA, XMPFREL, XMPFCLS, NKOPENP, SKUXMSG |
| SKPHOME | XMPFMST, NKGETIN, NKOPENR |
| SKPGETM | XMPFGET, NKCREME |
| SKPSEND | XMSGWRI, XMSGSEN, XMSGREA, NKMOVE, NKSEND |
| SKPREAD / SKPWRIT | XMSGREA / XMSGWRI, NKMOVE |
| SKPRECE | SKURECE (XMPFRCV, XMPFREA, XMPFREL, XMPFMST, NKRECEI) |
| SKPRELE | XMPFREL, XMPFCLS, NKCLOSE |
| SKPWAIT | XMPFRRE, XMPFPST, XMPFGSM, XMPFREL, SKUPROC (XMPFSND, XMPFWRI), SKUCLOC/SKUSETA (MON11) |
| SKPREMO | XMPFM2P, NKSEND |

SKPCONN is the only routine that builds a routing letter (XMPBLET: a letter addressed to a
system and server name, see the XMSG notes in `SINTRAN/XMSG/DOC/`), so connecting a socket
is the step that names the TCP/IP side. Where the later sends go: not traced.
SKPCONN's code (entry 003544 in SLIB-REE, disassembled with `nd100-dis`) takes the name as a
string parameter, scans it byte by byte for `.` (`LBYT`, compare with 056), and splits it there
into two parts, each refused if longer than 32 bytes (compare with 040). Then it builds two
fields from the parts: one from the bytes before the dot and one from the bytes after it. With no
dot, it builds a single field from the whole name. So SKPCONN takes names of the form
`SYSTEM.SERVER`, and the SLIB string `*TCPGATE.*TCP` has exactly that form (system part
`*TCPGATE`, server part `*TCP`), while `*TCP` / `*TCPn` has no dot. **NOT VALIDATED:** which
string the caller passes in which case (the callers in SLIB-NRE were not traced).

ND's own source text for the SKP layer is in the same folder: `SKP-C00.INTL`, `SKP-C00.DEFS`,
`SKP-C00.IMPT` (user TCP-IP). `SKP-C00.INTL` calls it the "SUPERKERNEL" and defines its protocol
units (lines 106-128): a header of version byte, type byte, two check words (123321B, 135575B,
"ensure this came from another superkernel") and a header length; types 0 = connect request,
1 = connect confirm, 2 = disconnect; and "identifier used in XROUT header on connect request"
= 111. Its record of open ports keeps XMSG ports and NUCLEUS ports apart, and the last-error
source is one of `XM`, `NK`, `PO`, `PI`, `SK`, `UX` (lines 92-103).

**TCPP-D02.PROG, the RT program on the ND-100 side** (read 2026-12-06 from its texts and its
install files; its code was NOT disassembled):
- `TCP-START-D02.MODE` starts it as `@RT TCPP` under the heading "TELNET+TCP/IP", "anytime
  after X-MESSAGE and TADADM are running", then starts `FTPRT`. `DEFINE-TCPP-D02.MODE`
  patches SINTRAN to make TCPP system server number 7B, named `TCPP`.
- It names itself "COSMOS TCP/IP Gateway for Ethernet II ND-211185D02" and prints "TELNET and
  TCP/IP in Ethernet II started".
- It holds the card's firmware bank names `TCPS0B0` ... `TCPS3B3`, the texts of the PIOC
  driver's errors ("No answer from interface", "Mailbox is not empty", "Check if RTCOMMON is in
  interface memory"), `(SYSTEM)AIP-CONFIG:SYMB` and `(SYSTEM)AIP-HOSTS:SYMB`, and the XMSG
  name `*TCPDSERVER` - the name the card's TCPD client uses (`Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md`
  section 3).
- It is itself an SLIB user: texts `SLinit`, `SLsocket`, `SLbind`, `SLioctl/dev/sio1`,
  `SLsendTo`, `SLrecvFrom`, `SLsense`, `SLclose`, and it holds `*TCPGATE.*TCP`.
- It has texts for receiving superkernel messages: "ProcessSK: error from SKPreceive",
  "invalid message type (SKMTviaXROUT) from SuperKernel", "unknown message type from
  SuperKernel", "msg on unknown socket", "Lost SK message", and the BSD socket request names
  ATTACH, DETACH, LISTEN, CONNECT, ACCEPT, DISCONNECT, SHUTDOWN, RCVD, ABORT, CONTROL, RcvOob,
  SendOob, SOCKADDR, PEERADDR, FastTimo, SlowTimo - the same request set as the card's
  `TCP_UsrReq` (`TELNET-XMSG-SIN.md` section 5).

These texts show TCPP has code for superkernel messages arriving on its sockets.
**NOT VALIDATED:** that the SLIB programs' messages are the ones it receives, and what it does
with them (the code that uses these texts was not traced).

XMSG names: SLIB-NRE contains the strings `*TCP` and `*TCPGATE.*TCP`. **NOT VALIDATED:** which of
them each call uses, and whether the receiver is the card's XMSG port or the TCPP RT program
(the strings were found, the code that uses them was not traced). Nothing shows Ethernet Basic
Software in this path.

### B.5 Every library the two worked examples link or include

| File (as written in the MODE file) | SINTRAN user | Quoted line | What it provides | What it sits on |
|---|---|---|---|---|
| `SLIBF00:DEFS` | the building user (SYSTEM; must be on the pack) | `$INCLUDE SLIBF00:DEFS` (`ECHOPL.PLNC` line 38) | types, constants, `SLSzWorkArea`; ND's `SLIB:DEFS` with `UNSIGNED` removed for PLANC-100-F00 (`TCP-Echo-Server/README.md`; `SLIBF00.DEFS` line 12) | source text only |
| `SLIB:IMPT` | `TCP-IP` | `$INCLUDE (TCP-IP)SLIB:IMPT` (`ECHOPL.PLNC` line 39) | IMPORT declarations of the SL* routines | source text only |
| `SLIB-NRE-1B-B01` | `TCP-IP` | `LOAD (TCP-IP)SLIB-NRE-1B-B01` (`ECHOPL.MODE`, `ECHOMA.MODE`, `FINGER.MODE`) | the socket library, 1-bank: SLinit, SLsocket, SLbind, SLlisten, SLaccept, SLconnect, SLrecv, SLsend, SLioctl, SLclose ... (ND-860372 chapter 7) | SLIB-REE (B.4). Contains no monitor call itself (scanned); its SLSTATI/SLDYNAM/SLINITS unit references `5MON_P`, the PLANC MONITOR_CALL entry, which is why MON-CALL-1B-A00 is needed (FINGER.MODE comment: without it "the link leaves 5MON_P undefined - measured") |
| `SLIB-REE-1B-B01` | `TCP-IP` | `LOAD (TCP-IP)SLIB-REE-1B-B01` (same three files) | READ FROM THE SYMBOL TABLE: the lower half - the SKP* socket-port layer, the whole XMP* XMSG library, the NK* NUCLEUS library and UTCALL/UTDETAC/UTCOINI (86 units). SLIB-NRE holds the SL* user routines, the host/network/protocol/service file readers (SLGETHE ... SLGSBYP) and the string helpers (35 units). Whether "NRE"/"REE" mean non-reentrant/reentrant: still a guess | MON 200B (XMPF*), MON 267B (XMPMN26), MON 347B (NK*), MON 11B through the PLANC `MON11` routine (SKUCLOC/SKUSETA), MONITOR_CALL (SKPWAIT, SKPCONN, SKUNUCL reference `5MON_P`) |
| `MON-CALL-1B-A00` | not stated in the MODE file (no user prefix; found by SINTRAN's normal file search). Which user holds it: **NOT VALIDATED** | `LOAD MON-CALL-1B-A00` | `MONITOR_CALL` by number, needed for TerminalStatus 330B and by SLIB (FINGER.MODE comment) | SINTRAN monitor calls |
| `PLANC-1BANK-F00` | not stated; **NOT VALIDATED** | `LOAD PLANC-1BANK-F00` | PLANC run-time, including the `MONn` routines (MON0, MON1, MON43, MON44, MON50, MN104) | SINTRAN monitor calls |

Not loaded, on purpose, with the reason given in the MODE files (`ECHOPL.MODE`, `FINGER.MODE`
header comments): `NK-100-1BANK` ("SLIB already contains the NK routines, and loading it only prints
Redefinition lines") and `PLANC-UTILLIB-1B` ("no copy of it is known to exist, and the link resolves
every entry without it"). ND's manual lists all five for a 1-bank program
(`Reference-Manuals/ND-860372-1-EN.md` pages 16-17, section 1.4). `FINGERB.BATC` links nothing;
it only runs `@FINGER`.

The MAC server links the same four libraries plus its PLANC shim `ECHOSH` (`ECHOMA.MODE`:
`LOAD ECHOMA` / `LOAD ECHOSH` / `LIBRARY-MODE ON` / the same four `LOAD` lines).

### B.6 Every monitor call seen in the TCP/IP examples

| Call | Name | Where | What it does here | Contract source |
|---|---|---|---|---|
| 0B | ExitFromProgram (LEAVE) | `MON0`, `ECHOPL.PLNC` lines 42, 176; `FINGER.PLNC` line 83, 957 | stop on a fatal SLIB error | `Developer/MON/calls/0B_ExitFromProgram.yaml` |
| 1B | InByte | `MON1`, `FINGER.PLNC` lines 87, 414 | read FINGER:CONF a byte at a time | `Developer/MON/calls/1B_InByte.yaml` |
| 43B | CloseFile | `MON43`, `FINGER.PLNC` lines 88, 433 | close FINGER:CONF | `Developer/MON/calls/43B_CloseFile.yaml` |
| 44B | GetUserEntry | `MON44`, `FINGER.PLNC` lines 85, 304 | user details for the reply | `Developer/MON/calls/44B_GetUserEntry.yaml` |
| 50B | OpenFile | `MON50`, `FINGER.PLNC` lines 86, 403 | open FINGER:CONF | `Developer/MON/calls/50B_OpenFile.yaml` |
| 104B | SuspendProgram (HOLD) | `MN104`, `ECHOPL.PLNC` lines 43, 203, 206; `FINGER.PLNC` lines 960, 989 | wait between SLIB retries | `Developer/MON/calls/104B_SuspendProgram.yaml` |
| 330B | TerminalStatus | `MONITOR_CALL ( 330B, ldn, tbuf )`, `FINGER.PLNC` line 167 | list logged-in users; background only, aborts an RT program | `Developer/MON/calls/330B_TerminalStatus.yaml` |
| 200B | XMSGFunction | inside SLIB-REE: one in every XMPF* routine and in SKUXMSG/XMSGWRI/XMSGREA/XMSGSEN (39 sites) | the message transport to the TCP/IP software | read from the code, B.4; `Developer/MON/calls/200B_XMSGFunction.yaml` |
| 267B | TimeOut | inside SLIB-REE, routine XMPMN26 (address 021065) | used by the XMSG library (what for: not traced) | read from the code; `Developer/MON/calls/267B_TimeOut.yaml` |
| 347B | NucleusFunction | inside SLIB-REE, the NK* NUCLEUS unit (5 sites, 021667-026434) | NUCLEUS port/message calls | read from the code; `Developer/MON/calls/347B_NucleusFunction.yaml` |
| 11B | GetBasicTime | SLIB-REE routines SKUCLOC/SKUSETA call the PLANC `MON11` routine | clock for socket timeouts (INFERENCE from the names) | symbol table; `Developer/MON/calls/11B_GetBasicTime.yaml` |

None of 0B, 1B, 43B, 44B, 50B, 104B or 330B is TCP/IP itself: every socket operation is an SLIB
routine call. Inside SLIB, the monitor calls are the four above (200B, 267B, 347B, 11B) plus
MONITOR_CALL by number from SKPWAIT, SKPCONN, SKUNUCL and SLSTATI. SKPCONN's one MONITOR_CALL (SLIB-REE address 003341) is
read from the code: number from the constant word at 003465 = 267B, then the parameters 36B
(= 30), 2 and an output word, i.e. TimeOut(30, seconds, restart reason) - a 30-second wait
inside connect. The others, read the same way (the number is the
first parameter, loaded from a constant word):
- SKPWAIT, two calls (constants at 000547 and 001530): both 267B TimeOut; the second with
  (0, 1 = basic time units, output) - a zero wait. The first's time and unit come from
  variables (not traced).
- SKUNUCL (constant at 011170): 312B CheckMonCall with parameter 347B (constant at 011171) -
  SLIB asks SINTRAN whether MON 347B (NUCLEUS) exists before using it.
- SLSTATI in SLIB-NRE (constant at 103374): 262B GetSystemInfo (what it asks for: not traced).

So the full set of monitor calls inside SLIB is 200B, 267B, 347B, 11B, 312B and 262B. Method: every word 153000-153377 in the
materialised SLIB images was listed and mapped to its program unit; SLIB-NRE has none.

FORTRAN: SLIB is documented as a PLANC interface ("This manual documents the PLANC interface",
`Reference-Manuals/ND-860372-1-EN.md` page 9, Preface). A FORTRAN program using it: **NOT VALIDATED**.
MAC uses it through a PLANC shim of six STANDARD routines (`TCP-Echo-Server/README.md`, `ECHOSH.PLNC`).

---

## C. The built-in services: telnet and FTP

### C.1 Which programs answer

D02 kit (the one on the reference machine):

| Port | Service | Answered by | Source |
|---|---|---|---|
| 23 | telnet server | `TCPP` RT program ("TELNET + TCP/IP"), with the telnet code in card firmware bank 0 (`TELNET_Main` @0x1C10E) | `RUNNING-TCPIP-ON-RETROCORE.md` sections 1, 3.5, 4.3; `Installation/Communication/TCP/README.md` section 7 |
| 21 | FTP server | `FTPRT` RT program (`FTP-SERVER ND-211185C07`) | `RUNNING-TCPIP-ON-RETROCORE.md` sections 1, 3.1, 4.3 |

D02 has **no** ND-100 telnet server program; B05 does: `TELNET-SERV-B05:PROG` loaded as RT program
`TNSERV`, priority 16, on a 2-bank segment `TNSEG` (`Installation/Communication/TCP/README.md`
sections 1, 5, 7).

Clients (telnet, FTP, rsh) are ordinary reentrant user programs, not servers:
`@DUMP-PROGRAM-REENTRANT TELNET-CLIEN-D (TCP-IP)TELNET-CLIEN-D01:PROG` etc. (`RUNNING-TCPIP-ON-RETROCORE.md`
section 13.5). They find the stack by XMSG name `*TCP` (local) or `*TCPGATE` (remote) (ND0106.PDF
pages 6-7, as quoted in `HOW-ND-SHIPPED-TCPIP-PRODUCT-EVIDENCE-2026-07-26.md` section 7; I did not
open the PDF).

### C.2 How a telnet connection becomes a SINTRAN terminal

Through a **TAD** (Terminal Access Device) handed out by **TADADM** - not a physical terminal line.

- "TADADM hands out the TADs that FTP and TELNET sessions run in. Start TCPP/FTPRT first and they
  come up PASSIVE holding no device, and every login dies with `TADADM has not been started.`" -
  `RUNNING-TCPIP-ON-RETROCORE.md` section 3.4.
- `@TAD` lists ten TADs 768-777; TAD 768 is held by `FTP-Server-C07` - same file, section 4.2.
- An unpatched SINTRAN "never completes a telnet login, because its MTAD connect-request code is the
  1988 version" - same file, section 13.1. The PIOC driver has a "PIOC-MTAD kick" -
  `SINTRAN/NPL-SOURCE/NPL/MP-P2-PIOC-DRIV.NPL` lines 33, 60.
- The card's telnet code reaches SINTRAN by XMSG request/reply (XMPFOPN, XMPFGET, XMPFWRI,
  XMPFSND, XMPFRCV ...) for **session setup** - `Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md`
  section 6.

**NOT VALIDATED:** how each keystroke travels between the card and the TAD. The reverse engineering
leaves this open ("Does either XMSG user carry per-keystroke terminal data? [UNKNOWN]", and "Is any
payload TAD? [UNKNOWN]") - `TELNET-XMSG-SIN.md` section 8, questions 1-2.

### C.3 How the servers are started and configured

| When | Command | What it does | Source |
|---|---|---|---|
| once (HENT, cold start) | `@MODE (TCP-IP)TCP-IP-LO-D02:MODE,,` | RT-loads `TCPP` (segment TCPPS, priority 30), the four firmware banks into segments `TCPS0B0..B3`, `FTPRT` (segment FTPS0, priority 30), `POPWR`; patches TCPP into the system-server table at index 7B and FTPRT at 10B | `Installation/Communication/TCP/README.md` section 4a; `RUNNING-TCPIP-ON-RETROCORE.md` section 13 |
| every boot | `@START-XMSG`, `@HOLD 3 2`, `@START-TADADM`, `@MODE (TCP-IP)TCP-START-D02:MODE,,` | TCP-START does `@ABORT ftprt`, `@ABORT tcpp`, `@(TCP-IP)PO-STOP-D02 0` (stop and unload card 0), `@RT TCPP`, `@RT FTPRT` | `RUNNING-TCPIP-ON-RETROCORE.md` sections 3.1, 3.5 |
| stop | `@MODE (TCP-IP)TCP-STOP-D02:MODE,,` | aborts servers, unloads the card | same file, section 10 |
| choose card | `@LOOK-AT SEGMENT FTPS0` / `24/177774` (commented out by default) | 0..3, or -4 = lowest active Ethernet II | `Installation/Communication/TCP/README.md` section 4a |

Configuration files on user SYSTEM: `AIP-CONFIG:SYMB` (one line per card: TCP number, E-II number,
IP address, gateway, subnet bits), `AIP-HOSTS`, `AIP-NETWORKS`, `AIP-PROTOCOL`, `AIP-SERVICES` -
`RUNNING-TCPIP-ON-RETROCORE.md` section 6; `Installation/Communication/TCP/README.md` section 6.
Order matters: XMSG, then TADADM, then the servers - `RUNNING-TCPIP-ON-RETROCORE.md` section 3.4.

---

## D. Sharing one Ethernet card between COSMOS and TCP/IP

**Not shown to be possible.** Each product downloads its own program into the card (section 0),
and only one program can be in the card's 512 KB at a time - **INFERENCE** from both products
loading all four banks.

- "Whether one Ethernet II card can carry COSMOS and TCP/IP at the same time is nowhere stated.
  [OPEN] Everything that touches the question points at one protocol per card." -
  `SINTRAN/XMSG/DOC/COSMOS-RE/HOW-ND-SHIPPED-TCPIP-PRODUCT-EVIDENCE-2026-07-26.md` TL;DR item 5 and section 6.
- ND's own statement is about the **cable**: "COSMOS and TCP/IP protocols on the same physical
  Ethernet" (`ND-211154-A1-EN.md`, as quoted in the same file, section 6).
- The requirement lists say "One ND 110063 Ethernet II Controller **for TCP/IP**" (same quote set).
- Card 0 is logical unit 2240B, card 1 is 2241B; up to four cards (thumbwheel 0-3) - 
  `RUNNING-TCPIP-ON-RETROCORE.md` section 8.1. TCP-START's `PO-STOP-D02 0` stops and unloads card 0
  before TCPP takes it (section 3.5), which would end an ENNS0 server on the same card -
  **INFERENCE**.
- The Ethernet I basic software had a four-address scheme "to make it possible to support multiple
  link level protocols simultaneously, using the same hardware" - `Reference-Manuals/ND-60.197.01 EN Ethernet Basic Software Programmer Guide.md`
  section 2.4 (import note). Whether the Ethernet II card keeps it is unresolved (same note).

**Practical answer:** COSMOS and TCP/IP at once means two Ethernet II cards on the same cable,
e.g. card 0 for ENNS0 and card 1 for TCP/IP. **NOT VALIDATED** as a documented ND configuration.

---

## E. Comparison

| | A. COSMOS / XMSG over Ethernet | B. Your own TCP/IP program (SLIB) | C. Built-in telnet / FTP |
|---|---|---|---|
| ND product | 210580 COSMOS Ethernet Option (+ XMSG 210373, COSMOS Basic 210374) | 211566 SLIB on top of 211185 TCP/IP Gateway | 211185 TCP/IP Gateway |
| What you call | XMP routines (`XMPFOPN`, `XMPFSND`, `XMPFRCV` ...) or MON 200B | `SLinit`, `SLsocket`, `SLbind`, `SLlisten`, `SLaccept`, `SLrecv`, `SLsend`, `SLclose` | nothing - you connect from outside with telnet/FTP |
| Addressing | system name + port / XMSG name | IP address + TCP/UDP port | IP address, port 23 / 21 |
| Library linked | XMP library | `SLIB-NRE-1B-B01`, `SLIB-REE-1B-B01` (user TCP-IP) + `MON-CALL-1B-A00` + `PLANC-1BANK-F00` | n/a |
| Inside SINTRAN | XMSG kernel, PIOC driver | XMSG kernel, PIOC driver (SLIB's transport is XMSG, MON 200B - B.4) | XMSG, PIOC driver, TAD/MTAD code |
| RT programs | `ENNS0`, `POPWR` | `TCPP` (must run); your program is a background/batch program or RT | `TCPP` (telnet in D02), `FTPRT`, `TADADM`, `POPWR`; B05 adds `TNSERV` |
| On the card | ENCOS firmware (COSMOS network server) | TCP-SER firmware: TCP, UDP, IP, ARP | TCP-SER firmware, incl. telnet code (D02 bank 0) |
| Wire framing | 802.3 + LLC1 | DIX 2.0 | DIX 2.0 |
| Set-up commands | `XMSG-COMMAND`: `START-NETWORK-SERVER ENNS0,,,N`, `DEF-NETWORK-CONN <sys> ENNS0,,0,0,0,0` | none beyond TCP/IP running; `AIP-*:SYMB` for names | `TCP-IP-LO-D02:MODE` once, `TCP-START-D02:MODE` each boot, `AIP-CONFIG:SYMB` |
| Remote session becomes | n/a (TAD over XMSG is a COSMOS feature, not covered here) | n/a | a TAD from TADADM |
| Shares the card with the other? | no (one firmware per card - inference, not documented) | same card as C | same card as B |

---

## F. Claims marked NOT VALIDATED (collected)

1. COSMOS (ENCOS) or the TCP/IP gateway being built on "Ethernet Basic Software" on the ND-110063.
2. `XMPFWRI`, `XMPFSND`, `XMPFREL` checked against the COSMOS Programmer Guide routine table (only seen in the firmware RE).
3. Why ND-860284-1 says TCP runs on the ND-100 when the D02 firmware holds TCP.
4. Which receiver SLIB's XMSG messages go to: the card's `*TCP` port or the TCPP RT program (SLIB holds the strings `*TCP` and `*TCPGATE.*TCP`; the code using them was not traced). The card firmware uses exactly the same literals: one name `*TCP`, patched in place to `*TCPn` for interface n, plus `*TCPGATE.*TCP` (`Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` section 8, question 7). So both ends use the same name; which side registers it with XMSG and which side opens it is still not shown. SETTLED 2026-12-06: SLIB does issue MON 200B, through its own copy of the XMP library (B.4).
5. SETTLED 2026-12-06 (B.6): the monitor calls inside SLIB are 200B, 267B, 347B, 11B, 312B and 262B. Still open: what SLSTATI asks 262B GetSystemInfo for.
6. SETTLED 2026-12-06 (B.5): SLIB-NRE = the SL* user routines and file readers, no monitor call; SLIB-REE = SKP* socket-port layer, XMP* XMSG library, NK* NUCLEUS library. Only the meaning of the letters NRE/REE is still a guess.
7. Which SINTRAN user holds `MON-CALL-1B-A00` and `PLANC-1BANK-F00`.
8. That the ND TCP/IP product has no inetd-like service dispatcher (none found).
9. A FORTRAN program using SLIB.
10. How telnet keystrokes travel between the card and the TAD. The firmware reverse engineering leaves this open too: of the card's two XMSG users, the telnet session layer only sets sessions up, and the TCPD client moves fixed 80-byte-in / 79-byte-out messages that look like command/status, not a character stream; no TAD opcodes were found (`Installation/Communication/TCP/RE/TELNET-XMSG-SIN.md` sections 6 and 8, questions 1-2). MEASURED 2026-12-06 on the RetroCore TCP/IP test machine (SINTRAN VSX/500 M, COSMOS TCP/IP
D02): a telnet login (from the Windows host to 192.168.199.40 port 23, and also from the ND's
own `TELNET-CLIEN-D01` to its own address) lands on terminal **1029** in `@WHO-IS-ON`. It is
NOT one of TADADM's TADs: `@TAD` during the session still listed TAD 768 (the FTP server) and
769-777 all `Discon`. So telnet does not use the TADADM TADs that FTP uses. ND's
SINTRAN M release information ties telnet to SINTRAN's MTAD terminals: it
adds MON 336B (IOMTY) function 26B, "get protocol ID and MTAD ID from the MTAD data field",
input a logical device number, and "Protocol ID = 1 (Telnet)" gives the peer's IP address in
MTAD IDs 1-2 and its port in MTAD ID 4 (`SINTRAN/Release-Documentation/ND-860230-7A-EN SINTRAN III - Release Information - M-Version.md`,
section 3.1.8, page 27). **MEASURED 2026-12-07: terminal 1029 IS an MTAD terminal.** Logged in
over telnet (on 1029 per `@WHO-IS-ON`), `@SINTRAN-SERVICE-PROGRAM` then `*DUMP-DATAFIELD 2005,I,`
(2005B = 1029) printed the MTAD layout - fields `MTDFLI`, `MTRTP`, `MTDFTYP` (000011),
`MTFLAG` (000020), `MTMID`, and no `PORTNO`/`NOBUFF`/`FBSIZ`. For comparison
`*DUMP-DATAFIELD 1400,I,` (768, a TADADM TAD) printed the TAD layout - `TADTYP` 000377,
`NOBUFF` 3, `FBSIZ` 410B, `PORTNO` 5, `OSVTPN`, `BUFFID`. So telnet sessions use SINTRAN's MTAD
terminals, not TADADM's TADs. **OPEN:** the message path from the card to the MTAD, and the
values MON 336B function 26B returns for it. `@LIST-DEVICE 1029` answered only `NOT RESERVED`.
    **READ 2026-12-07 in the SINTRAN source (`SINTRAN/NPL-SOURCE/NPL/MP-P2-PIOC-DRIV.NPL` lines 33-140,
    `MP-P2-TERM-DRIV.NPL` lines 2025-3300): telnet characters do NOT travel by XMSG.** The card and
    SINTRAN share memory. The card puts entries into its "PIOC to ND-100" ring; each entry has a
    level field: 5 = an XMSG kick, 20 (octal) = start an RT program, anything else = a **"PIOC-MTAD
    kick"**. For an MTAD kick SINTRAN finds a kick list in the card's memory (through the port directory,
    offset MTKIC), and its routine MTDMFUNC walks that list: each element names an **MTAD mailbox** in
    the card's memory. PIOMMTAD then reads the mailbox: a request word (MBREQ) of 5MTCN = connect
    (SINTRAN takes a free MTAD datafield from the MTDFLI chain, marks it **MTAD type 11** and
    initialises the mailbox) or 5MTDC = disconnect; otherwise it compares the mailbox input pointers
    (MBINP) and runs the MTAD input driver (MTIND) when characters are waiting, and always runs the
    output driver (MTOUD). The answer goes back in the mailbox and SINTRAN kicks the card (MTKPIOC).
    This matches the measurement above: terminal 1029's datafield has `MTDFTYP` = 000011 = type 11.
    No free datafield answers 9MTNF; a request for a line that is not connected answers 316.
    **The MTAD mailbox, READ 2026-12-07** (word offsets in octal; names and values from
    `SINTRAN/NPL-SOURCE/s3vs-4.symb`, use from MTMBINI at `MP-P2-TERM-DRIV.NPL` line 2067 and PIOMMTAD):

    | Offset | Name | Set up by SINTRAN to / used as |
    |---|---|---|
    | 0 | MBIDF | the input datafield address (0 = no MTAD connected) |
    | 1 | MBODF | the output datafield address |
    | 2 | MBREQ | request from the card: 1 = 5MTCN connect, 2 = 5MTDC disconnect, 0 = none |
    | 3 | MBRES | the answer word; written together with MBREQ when SINTRAN answers (which word gets the code: NOT VALIDATED) |
    | 5 | MBIBU | input buffer start (MTIBSTA) |
    | 6 / 7 | MBINR / MBINW | input read / write pointer, both 0 at start; MBINP = 6 is the pair SINTRAN compares |
    | 10 | MBINM | input buffer size (MTIMAX) |
    | 11 | MBOBU | output buffer start (MTOBSTA) |
    | 12 / 13 | MBOUR / MBOUW | output read / write pointer, 0 at start |
    | 14 | MBOUM | output buffer size (MTOMAX) |
    | 15 | MBSID | cleared at connect, with offsets 25, 35, 45, 55 (meaning: OPEN) |
    | 21 | MBTNO | the logical device number of the terminal SINTRAN gave |

    **The buffers, READ 2026-12-07** (MTG00 / MTP00, `MP-P2-TERM-DRIV.NPL` lines 2694-2760): both are
    byte ring buffers. The read and write pointers are BYTE indices (the driver uses the byte instructions
    LBYT / SBYT on buffer start + index) and wrap to 0 at the size word; read = write means empty. The
    buffer start and size are SINTRAN variables (MTIBSTA, MTIMAX, MTOBSTA, MTOMAX) copied into the mailbox
    at connect; their values are set at run time, not in the source. Each output character is ANDed with
    MTMASK: 177 when the terminal's TINFO has 58BIT set and 5UMOD clear, otherwise 377 (lines 2102-2111,
    as written there).
    **MEASURED 2026-12-07 on the TCP/IP machine (SINTRAN VSX/500 M), a live telnet session on terminal
    1029.** The machine's AIP-CONFIG already uses the loopback address 192.168.199.40 (the physical
    ND-100's 192.168.1.201 is commented out since 2026-12-06), and port 23 answered from Windows.
    `*DUMP-DATAFIELD 2005,O,` gave `MTMBPH` 002141 (physical page of the mailbox) and `MTMBLG` 102000.
    Page 2141 octal = bank 21, offset 102000, so `@LOOK-AT PHYSICAL` then `4302000/` reads the mailbox
    (no debugger):

    | Word (octal) | Value | Means |
    |---|---|---|
    | 0 MBIDF | 062267 | = the input datafield (the input dump's `TDRADDR` 062267) - proves the address |
    | 1 MBODF | 062302 | = the output datafield |
    | 2 / 3 MBREQ / MBRES | 0 / 0 | no request open |
    | 4 MBFLG | 000005 | client flags (bit numbers from the symbol tables): bit 0 = 58BIO 8-bit line (MTDFINI sets 58BIT), bit 1 = 5CLRS "client wants kick" (RSTTEST, off here), bit 2 = 5REMC remote connection (MTDFINI sets 5MTRC), bit 3 = 5PCHK "client is able to check parity" (off here). Corrected 2026-12-07: earlier text put 5CLRS at bit 0 |
    | 5 MBIBU | 000040 | input buffer starts at mailbox word 40 |
    | 6 / 7 MBINR / MBINW | 12 / 12 | input empty; 10 bytes have passed |
    | 10 MBINM | 100 | input buffer 64 bytes (32 words, ends at word 100) |
    | 11 MBOBU | 100 | output buffer starts at mailbox word 100 |
    | 12 / 13 MBOUR / MBOUW | 361 / 361 | output empty; 241 bytes have passed |
    | 14 MBOUM | 600 | output buffer 384 bytes (192 words, ends at word 400) |
    | 15..20 | 0 | |
    | 21 MBTNO | 002005 | = 1029, the terminal |

    The input buffer (words 40..44) held `1B1B 5359 5354 454D 0D0D` = ESC ESC SYSTEM CR CR - exactly
    what was typed over telnet, 10 bytes, matching MBINR = 12 octal. So the pointers are byte indices
    and the bytes are packed high byte first. So for this machine the buffer start and size, OPEN above,
    are: input at word 40, 64 bytes; output at word 100, 384 bytes; mailbox 400 octal words long.
    **Second reading, MEASURED 2026-12-07 18:13, two telnet sessions at once (terminals 1028 and 1029).**
    Both mailboxes are in physical page 2141, 400 octal words apart: 1028 at offset 102400 (`4302400/`),
    1029 at 102000. Both have the SAME buffer layout and sizes (input word 40, 64 bytes; output word 100,
    384 bytes) and MBFLG = 5. Words 15..20 are 0 in both. Words 22..37 (octal):

    | Word | 1028 | 1029 |
    |---|---|---|
    | 22 | 0 | 0 |
    | 23 | 000005 | 000005 |
    | 24 | 000002 | 000002 |
    | 25 | 0 | 0 |
    | 26 MBPFL | 0 | 0 |
    | 27 | 000001 | 000001 |
    | 30 | 140250 | 140250 |
    | 31 | 143401 | 143401 |
    | 32 | 0 | 0 |
    | 33 | 150354 | 122711 |
    | 34..37 | 0 | 0 |

    **Decoded, MEASURED 2026-12-07 20:52:** words 30-31 = 140250 143401 octal = C0A8 C701 =
    **192.168.199.1, the telnet client's IP address** (the Windows host). Word 33 = **the client's TCP
    port**: a third session went out from Windows port 4039 (`Get-NetTCPConnection`) and word 33 held
    007707 octal = 4039. Word 32 was 0 each time. Words 23-25 are MBPID / MBEVE (see U4 in the plan); word 27 (= 1) is OPEN.
    **What the card writes, READ 2026-12-07 in its own program** (68000 code, `TCP-SER-B0-D02.BIN` in
    Ghidra): on a new telnet client, TELNET_sock_1B7F0 builds a record and TELNET_sub_1C87C (0x1c87c)
    writes it into the mailbox - word 2 (request) = 1 = connect, word 4 (MBFLG) = the constant 5, word 27
    = 1, words 30-31 = client address, words 32-33 = client port as one 32-bit value (so word 32 is 0) -
    [READ 2026-12-08: the record is built by the only caller, 0x1b938: the 5 (0x1b908) and the 1 for
    word 27 (0x1b8ca) are constants there, and the port is a 16-bit word zero-extended with andi 0xffff,
    so word 32 is always 0]
    then puts an entry in its kick ring to SINTRAN (ring at 0x7bc08, 512 entries). So MBFLG = 5 is the
    card's fixed value. Not written there: words 23 and 24 (5 and 2). (MBFLG bit 2 is 5REMC, see the table above.) No card code tests bit 2 of MBFLG
    with a bit-test instruction (byte search); its meaning stays OPEN.
    The card also lays out the shared memory itself (TELNET_sub_1C6E2, 0x1c6e2): a 0x800-byte kick-ring
    area, then 48 mailboxes of 0x200 bytes = 400 octal words each (matching the measured spacing). Its
    "TELNET_TearDownConnection" (0x1b454, a name given earlier, wrong) actually finds a free mailbox (error
    0x4F85 when none). SINTRAN's MTMBINI (MP-P2-TERM-DRIV.NPL 2067-2101) does not write words 23/24
    either. Next lead: MTSTART, a "monitor call to activate MTAD driver" taking a mailbox address.
    Word 33 is the only one that differs between the two sessions. No source read names words 22..25,
    27..37 for this mailbox (the symbol table has MB* names at 22, 23, 27 but they may belong to other
    structures - NOT VALIDATED). Words 45 and 55, which MTMBINI also clears, lie inside the input
    buffer (words 40..77). Meanings: OPEN; the card's own program is the place to look.
    Answer codes seen in PIOMMTAD: 0 = done, 9MTNF (1) = no free MTAD datafield, 316 (octal) = the line is
    not connected. **OPEN:** whether other machines use the same buffer sizes, and which
    SINTRAN version this source is (s3vs-4); the K03 symbol table does not list MBREQ/MBINP. In RetroIO: `RetroIO.Protocols.Xmsg.Node/src/Tad/MtadMailbox.cs` (with an octal test).
11. Two Ethernet II cards (one COSMOS, one TCP/IP) as a documented ND configuration; one card carrying both.

Not covered: the C# implementation in `SINTRAN/XMSG/SRC/Xmsg.Ethernet/` (an emulation of the COSMOS
link layer, not ND's software) and `Operations/Cosmos/` were not read for this document.

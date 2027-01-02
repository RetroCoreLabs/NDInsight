# encos-err-ii-b01.brf: what is in the ENNS0 program, the card's statistics, and the XMSG kernel's network server tables

The ND-100 side of the COSMOS Ethernet II Option, read from the distributed object file: the module map, the
real symbol names, the order of the counters in the card's statistics, the MON 255B calls, and the tables in the
XMSG kernel that belong to network servers. Marks: **[V]** read in the binary or seen running, **[I]** inferred.

Binary: `Installation/Communication/Ethernet/x/encos-err-ii-b01.brf` (61,005 bytes, COSMOS Ethernet II Option
distribution 210580 rev B01). It is the **ND-100-side supervisor, RT program ENNS0, segment ENCOSE0**
(`Installation/Communication/Ethernet/x/README.md`). The load transcript `SINTRAN/XMSG/nd-files/ENCOS-LOAD-0-B01.LIST`
shows ENNS0 loaded on **segment 101** and the four SER firmware banks on segments 102-105. There is no source for
ENCOS in this repository, and an installed system has no symbols for it in the RT loader (WRITE-SYMBOLS prints
nothing).

## 1. Module map [V, from strings + disassembly]

| Word addr | Contents |
|---|---|
| 0x1985+ | ID: `UE-ERMSG-EN-B`, `COSMOS Ethernet I/II Option : B01 - 1987-02-27`, `ENNS0-POSU...` |
| 0x19bd–0x1aca | **MON PIOC error-text table**: "Undefined MON PIOC error / No answer from interface / Insufficient priviledge / Interface not started / Illegal function code / Slot alr... / Mailbox is not empty / Mailbox is empty / Illegal LDN. Order new SINTRAN with PIOC/Ethernet / Interface not initiated / ... / Device already reserved. PIOC-MONITOR in use?" |
| 0x1e0e+ | Dump writer: file name `ENCOS-DUMP:DATA`, banner "DUMP FROM COSMOS ETHERNET OPTION B01" |
| 0x2204–0x22fa | **Trace-entry decoder** labels: entry classes ` MESG` / ` XROUT` / ` MONTR` with per-class fields — MESG: "init virtual address / send to ND / length / receive stop / receive from ND / status OK FAILED TRANSMIT to ND"; XROUT: "subfunction getMagic"; MONTR: "stats for MA / for system ND / trace enable disable read" |
| 0x2489+ | NPDU decoder (" DT nrI4 length / I5 AK nrI4 credit / DR by user reason..."), FATAL/non-fatal |
| 0x26c8+ | Trace report printer ("ETHERNET COSMOS SERVER TRACE FOR LOCAL SYSTEM", version check) |
| 0x2af5–0x2d40 | **MA statistics report labels** — see §2, this is the counter record order |
| 0x36bb–0x37f5 | **MON 255B (PIOC) wrapper family** — see §3 |
| 0x51c8–0x51f0 | Debug keyword tables: register-pair codes `W ,R ,WX,RX,RW,WA,WC,RC,D ,DC` (indices 0–9) and keywords `SYMB READ WRITE RXS WXS` |
| 0x51f1+ | A command/keyword PARSER (LBYT/SBYT byte walk, lowercase→uppercase fold `SAT 0x60 / AAA -0x20`, dispatch via `EXR ST`), then the PLANC runtime's byte input and output (`5UTBY`/`5INBO`) |

(Addresses in this table are hexadecimal word addresses from module base 0, from the Ghidra BRF loader. Above about
0x3600 they drift from the linked image of section 5.)

## 2. The MA statistics record — label order = record order [V bytes; live-verified output]

Label block at word 0x2af5 (file bytes 0x55ea+). Print order, i.e. the order the counters sit in
the statistics record the interface returns (`I14` = 14-wide integer, `I5` = the version word):

```
version (I5, checked: "INCOMPATIBLE STATISTICS - VERSION")
frames transmitted successfully
  including after one collision
   and after multiple collisions
frames aborted(excess collisions)
frames received and given to user
       received and dropped            <-- the firmware no-pool-node discard (0x5ECA path)
       missed                          <-- LANCE MISS
CRC errors
alignment errors
FIFO overflows
buffer overflows
bad MA length field
loss of carrier during transmit
tranmsit underflow                     (sic - typo in the ROM string)
late collision
bad length received
bad address received
missing transceiver heart beat
jabber detected
memory error
hung transmit state
restarts
```

That "received and dropped" is the firmware's count of frames dropped for lack of a buffer, and "missed" the LANCE
MISS count, is [I]: from the counters in
[COSMOS-ETHERNET-LINK-CONTROL-FRAMES-2026-08-03.md](../COSMOS-ETHERNET-LINK-CONTROL-FRAMES-2026-08-03.md) section 6b.

**How to read it on a machine** (seen on the RetroCore emulator, SINTRAN K):
`@(UTILITY)ENCOS-MON-II-B01` -> `stat` -> server `0` -> system name EMPTY -> source `0` -> physical copy `N` prints
exactly this table. For one connection give source = the system number and leave the system name EMPTY: "ETHERNET
SERVER STATISTICS to ND-102". Filling in BOTH the system name and the number gives `BAD RESPONSE STATUS 43e`. The
monitor has exactly four commands (`stat trac help exit`, 4 letters, no abbreviation). After 8.5 hours of healthy
traffic: 10336 sent, 10082 received, 0 dropped, 0 missed, all error rows 0. So a lack of receive buffers can be
seen from SINTRAN alone: read "received and dropped".

## 3. The module's only interface gateway: a MON 255B wrapper family [V]

`MON 0xAD` (= MON 255B, the PIOC monitor call) appears exactly 10 times in the whole module, all
in one run of small wrappers at words 0x36c8–0x3772. Shape of each wrapper: marshal params into
a local block, `SAT -1` (or a function value), `LDX <paramblock>`, `MON 0xAD`, `STT <status>`,
map status through the error-text table. These wrappers are the ONLY way this module touches
the interface — consistent with the kernel side (PDRIV/PISTA in `RP-P2-PIOC.NPL` /
`MP-P2-PIOC-DRIV.NPL`) owning the actual IOX register access.

## 4. Symbols [V]

`ENNS0-Startup-RE-2026-07-23/tools/brf_link.py` decodes the symbol names of the BRF: 215 symbols, `main = ENNS0`.
They are in `encos-err-ii-b01-symbols.txt` (this folder, octal word addresses), with the linked image
`encos-err-ii-b01.linked.bin` (30335 words, big-endian, base 0). 124 of the 215 symbols land exactly on the
NPL/PLANC prologue `146547 RADD SL,DX`; most of the rest are the `146147` variant or data cells (`UEERF*` error
constants).

**The module structure by symbol [V]:** `POSUERR` @0o1756 (the bulk: error/dump task support),
`ENNS0` main @0o31734, the PIOC interface layer @0o32762-0o33227, the `UE*` error task
@0o33227+, `MONITOR`/`5MON_*` @0o43435+, the PLANC runtime `5*` @0o50000+, per-MON wrappers
`MON0..MN312` @0o70647+.

**The MON 255B (PIOC) service map, byte-read from the wrappers @0o32762-0o33230 [V]:**

| Routine | Octal addr | MON 255B T | Params seen |
|---|---|---|---|
| `READPIO` | 032762 | T=-1 (twice, two-part read) | X=param block; the "physical copy" reader |
| `INT2GET` | 033062 | (no MON itself) | |
| `RES_SLO` | 033102 | **T=0** reserve slot | X |
| `REL_SLO` | 033114 | T=5 | X, A |
| `SEND_KI` | 033126 | **T=7** send kick (doorbell) | X, A, D (A copied to D first) |
| `REC_KIC` | 033142 | **T=3** receive kick | X, A; returns A (D copied out) |
| `SEGLOAD` | 033156 | T=4 | X, A, D |
| `UNLOAD`  | 033172 | T=5 | X only |
| `START_P` | 033203 | **T=6** START PIOC | X, A — matches PISTA in `RP-P2-PIOC.NPL` exactly |
| `STOP_PI` | 033216 | T=7 | X only |

(REL_SLO/UNLOAD sharing T=5 and SEND_KI/STOP_PI sharing T=7 with different register profiles is
as-read; the kernel presumably disambiguates on the params. [I] until the kernel dispatch for
MON 255 is carved.)
Why REL_SLO and SEND_KI use these numbers is discussed in
[ENNS0-PIOCM-START-FINDINGS.md](ENNS0-Startup-RE-2026-07-23/ENNS0-PIOCM-START-FINDINGS-2026-07-23.md).

**Who calls them [V, from the BRF REF chains]:** calls between units go through chains that the loader patches, so
the callers are found from the REF records (the `refs` table of brf_link), not by searching for address words.
All interface-routine callers sit in ONE region, 0o30233-0o31600 (below `ENNS0` main @0o31734):

```
INT2GET @030233 | RES_SLO @030422 | SEGLOAD @030633 | START_P @030710   <- bring-up, in order
STOP_PI @031101 | UNLOAD @031116                                        <- teardown
REC_KIC @031056 031305 031571 | SEND_KI @031064 031374                  <- the runtime kick pump
READPIO @015752                                                          <- inside POSUERR (dump/stats read)
```
A REF address is the word the loader patches; the `JPL I` itself is a few words before it (the SEND_KI call at
0o31047 is `JPL I 15 -> 031064`, with parameters built at 0o31042-0o31046: X+6 := a value, X+7 := saved A). The stop
path 0o31101-0o31133 ends in `MON 0`, LEAVE.

0o31136-0o31454 collects the dump and the statistics. It puts its PIOC calls between `MON 124` PRSRV and `MON 125`
PRLRS (force reserve and release of the device) and passes block lengths 50, 24 and 4 (SAA) that match the copies; the
text "physical stats copy FAILED" is just before it. `5MON_P/F/X` (0o46252 and up) is the print layer: field widths
1..5, a computed print jump at 0o46455 (`JMP ,X ,B`), ending in `MON 22` / `MON 24`.

**Nothing in this module touches the card's data path.** It starts and stops the card, collects dumps and
statistics, and holds the monitor and the PLANC runtime.

## 6. Who gives the card its receive buffers: not known

The card's firmware takes receive buffers by host command 0x12; it reads the command code as
`(cmd.byte[0xa] >> 2) & 0x3f`, so the host stores it shifted left by 2 (0x48)
([ENNS0-RXPOOL-PRODUCER-RE-2026-07-24.md](ENNS0-RXPOOL-PRODUCER-RE-2026-07-24.md), dispatcher at 0x6aca). The code that
sends it is not in this module. It should be in the XMSG kernel's network server code [I]; the exact place has not been
found. What is known there is in section 7.

Two warnings for anyone who searches:

- The command ring head on the card has the mark `0xAAAF`. That is octal `125257`, which is the instruction
  `JMP I -121`, so it cannot be searched for in ND-100 code. The mark comes with the card's data segment
  (`encos-ser-i-b01.dseg` has it 8 times); the ND-100 never writes it.
- In the same way the addresses of the XQ cells (`1204xx`) read as `MPY ,B nn`.

## 7. The XMSG kernel L03: network server tables [V, values read from the kernel image]

The kernel image is `SINTRAN/XMSG/nd-files/XMSG-KERNEL-L03.BPUN`, words 0o120000-0o175777. All 2096 symbols are in
`xmsg-kernel-l03-symbols-decoded.txt` (this folder; the .SYMB file has the parity bit set, strip bit 7). `bpun2raw.py`
writes the image with the LOW byte first; the carved segment `.bin` files have the high byte first. Checked at
ZCRMG, 0o131055.

**The way in.** PDRIV (`MP-P2-PIOC-DRIV.NPL` at 077557-077675) walks the superkick ring (`RPTON`/`RTAIL`/`DEMPT`) and
looks at `DLEVL` for each entry: level 5 does `JPL I (KXMSG`, "KICK XMSG", with the link index and the physical ring
buffer address; RT levels go to `XRTEN`. In the kernel the kick routines are `KICAR` 122427 (kick arrival), `XHKIC`
122455 (the kick itself: IOF, append to the list, ION) and `XAPKI` 122467 (append kick).

**The XQ block**, 0o120377-0o120434, three words per entry, holds pointers to the routines of a network server:

| Entry | Points to | |
|---|---|---|
| XQSTO (= XQTBS) | 120731 | |
| XQKER | 122274 | |
| XQKIC | 122455 | XHKIC, kick |
| XQBUF | 122742 | XHBUF, buffer |
| XQNTT | 133423 | transmit [I] |
| XQNTR | 134073 | receive [I] |
| XQNRR | 134250 | receive ready [I] |
| XQIOR | 144771 | |
| XQLNK | 140566 | |
| XQTI0 | 120711 | |

The routine at 134073 (XQNTR) does `ION`, saves X, looks at the node's words 1, 2, 25, 26 and 27 and its flag bits, and
calls `ZQDCH` 122150 (take from queue), `ZDREL` 140167 (release), `ZXLRT` 140230 (link to RT), `ZCRAS` 132165 (fatal
error) and `XLEV5` 122105 (level 5 entry); one path adds to a counter (`,B 161`) when node flag 0o20 is set. The
routine at 134250 (XQNRR) changes B to the node's own data field (`RADD CLD SX DB`) and has two limit tests:

1. 134336-134350: two counts packed in node word `,X 31` are added and compared with cell 0o120510 = `X5MXH`. That
   is the **maximum number of hops** of a routed datagram.
2. 134411-134421: `,B 147`, a limit in the block of the link, against node word 31, before the calls at 134442 and
   134443.

**The X5 parameter table** is at 0o120473-0o120521: X5ROU, X5COM, X5FRM/X5FSZ, X5ACK, X5LTO, X5MXH, X5NAM, X5NBF (0o120512),
X5TMS, X5RPM, X5MMX, X5TRA.

`X-C: List-Generation-Variables` prints the values (empty answer to "XROUT system?" for the local machine). On an
emulated machine with SINTRAN K and XMSG release L:

| Variable | Value | Meaning |
|---|---|---|
| **X4NBF** | 5 | default number of receive frames per link |
| X4TMS | 2 | transmit buffers per network server |
| X4ACK | 15 | max network acknowledge frames |
| **X4RPM** | 5 | max repeats before the link is stopped |
| X4IRM | 10 | max SABMs at link start |
| X4LTO | 10 XTU | default HDLC time-out |
| X5TO1 / X5TO2 | 150 / 200 XTU | datagram receive / transmit time-outs |
| X4FSZ / X4FSO | 312 words | frame size |
| X4MXH | 20 | max hops |
| X5TRB | 2 | trace buffers |

These are generation variables: changing them needs a new XMSG generation. The code that reads X4NBF has not been
found; no address word in the kernel holds 0o120512.

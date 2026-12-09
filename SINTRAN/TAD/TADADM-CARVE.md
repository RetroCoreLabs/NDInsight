# TADADM - the TAD administrator, carved

Goal: understand TADADM well enough to plug telnet (TCP/IP) and XMSG `CONNECT-TO` into
sintranx. Started 2026-12-06. Every line below is tagged: **READ** = read from the file's
bytes, **DOC** = quoted from an ND document, **OPEN** = not known yet.

## 0. Summary so far (2026-12-06)

READ from the M image unless marked:

1. TADADM is a built-in RT program of SINTRAN (RT description in the J generation source),
   loaded at 110000B, entry 113554B.
2. Start-up: request privilege, open one XMSG port (kept in variable 110561), get its magic
   number, then build, send and receive one letter to/from XROUT.
3. Main loop: XFRCV with wake-up on that port; per message XFMST, then
   - status 2: count free and busy TADs (`PORTNO` zero or not) and send a 14B-byte answer;
   - otherwise: XFREA into a buffer in TADADM, test a type word (22B), take a terminal
     number from the message, TAD index = number - 768, require that TAD free, set its
     `PORTNO`, clear its `DERROR`s and one `DFLAG` bit, then XFP2M on the port.
4. TADADM reads and writes TAD datafields in SINTRAN memory directly through two privileged
   helpers (alternative page table), at field offsets that all match the M release
   information's datafield table (section 3a).
5. SINTRAN's TAD driver (source in J and L) carries the characters once TADADM has bound the
   TAD (section 5a).

For sintranx: a remote terminal needs both halves - a TADADM-like server on an XMSG port that
binds terminal numbers 768 upward to remote ports, and the TAD driver's message protocol on
each bound port. Open points are listed in each section.

## 1. The files

| File | Version | Where | Size |
|---|---|---|---|
| `(SYSTEM)COS-TADADM:BPUN` | K, revision 01 (READ: banner text) | this repository, `SINTRAN/XMSG/COS-TADADM.BPUN` | 8035 bytes |
| `(SYSTEM)COS-TADADM:BPUN` | M, revision 00 (READ: banner text) | the RetroCore TCP/IP test pack (`WD0-TCP.IMG`, SINTRAN VSX/500 M) | 7453 bytes |
| `COS-TADADM:BPUN` | J | the version J distribution floppies (`SINTRAN/NPL-SOURCE-2/README.md`) | not copied |

SINTRAN's own half of TAD is NPL source in version J: `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/06-COS-TAD-RES-CODE.NPL`
and `20-COS-TAD-POF-CODE.NPL` (the M pack also holds `(NPL)06-COS-TAD-RES-C:NPL` and
`(NPL)20-COS-TAD-POF-C:NPL`). TADADM's own source is not in the repository.

## 2. The M file's layout (READ)

`:BPUN` absolute binary: the text `125001` CR `110000` CR, then `!`, then load address
110000B, word count 7204B (3716 words), the words, and a 16-bit sum. The sum checks
(3162B both), so the image is intact. Load at 110000B. The entry is NOT 125001B (that value
is outside the image); see section 3a.

To disassemble: unpack the words and run `nd100-dis -a -b 0110000` on them (little-endian
words).

## 3. Monitor calls in the M image (READ, by scanning the disassembly)

| Call | Count |
|---|---|
| 200B XMSGFunction | 11 |
| 123B ReleaseResource | 3 |
| 122B ReserveResource | 2 |
| 124B ForceReserve | 1 |
| 100B StartRTProgram, 104B SuspendProgram, 105B StopRTProgram | 1 each |
| 152B GetRTName | 1 |
| 64B WarningMessage, 2B OutByte | 1 each |

The XMSG functions it uses, from its own error texts (READ): request privilege, open port,
get message space, write to message, send message, receive and read header, inspect letter
from XROUT, release message space, dummy function (XFDUM). Its XMSG port name is `*TADADM`.

## 2a. TADADM is a built-in RT program of SINTRAN (READ, version J source and M06 symbols)

SINTRAN's own generation source defines its RT description: `TADAD, 0;1040;0;0;0;0;110000;5BADM`
(`SINTRAN/NPL-SOURCE-2/NPL-CLEAN/03-SIN3-GEN.NPL` line 273) - start address 110000B, the same
address the `:BPUN` loads at and whose first word jumps to the entry. Its segment is set up in
`04-SIN4-GEN.NPL` line 460 (`SG36, ... % TADADM SEGMENT`). In M06, `TADAD` = 014440B
(`SINTRAN/NPL-SOURCE/SYMBOLS/M06/SYMBOL-2-LIST.SYMB.TXT` line 382).

The M06 addresses of the driver entries TADADM calls: `INIBD` = 076300B, `INISN` = 076370B,
`BDRIN` = 076460B, `STOTA` = 077565B, `BDDSC` = 077721B (same file). None of these values
appears as a word in the M TADADM image (READ: scanned all 3716 words), so TADADM does not
hold them as constants. How it finds them: **OPEN** (the "Sintran link address" check is the
first place to look).

## 3a. Entry and the XMSG start-up chain (READ, M image)

Word 110000 is `JMP I 2` through word 110002 = 113554B, the real entry (the text header's
`125001` is not inside the image, so it is not the entry; what it is: **OPEN**). The words
110006-110071 are two small privileged helpers (READ): with interrupts off they set the
SSPTM status bit (alternative page table), take an address from the word list after the call
(`LDT ,B 0` / `LDX ,B -3`), and do `LDATX` (110023, read a word) or `STATX` (110056, write a
word) - a "read SINTRAN memory" and a "write SINTRAN memory" routine.

Callers (READ): their addresses 110006 / 110037 sit as words in 15 routine descriptors
(114175, 114340, 114345, 114527, ...). Three call sites read so far (114047, 114232, 114253)
share one shape: a loop with `SAT 137` and `SKP IF DT GRE SX` (X runs 0..137B), `LDA I ,X`
from a table, the entry copied to B, `JPL I` to the routine, and a small negative word after
the call (`177775` = -3, `177766` = -10B). This matches the `CLEAN` fragment in section 4
(`FOR X:=0 TO 137` over `BADTBL`): TADADM walks a table of up to 140B TAD datafield addresses
and reads or writes fields of each datafield in SINTRAN memory, the trailing word being the
field offset.

The TAD input datafield layout is printed in the M release information (DOC:
`SINTRAN/Release-Documentation/ND-860230-7A-EN SINTRAN III - Release Information - M-Version.md`,
pages 87-88, around line 3940): offset -3 = `PORTNO` (port number of open port), -10B =
`BRKTAB`, -14B `NOBUFF`, -13B `FBSIZ`, -21B `TADTYP`, 0 `TDRADDR`, 1 `XDFOPP`, 5 `OSVTPN`
(SINTRAN version and TAD protocol number of partner), 12B `DFOPP`, 13B `DERROR`, 42B `FLAGB`.
All 28 call sites of the two helpers (READ, word after each `JPL I`), against that table:

| Word after call | Offset | Field (M release info) | Call sites |
|---|---|---|---|
| 177775 | -3 | `PORTNO` port number of open port | 10 |
| 177766 | -12B | `DFLAG` device flag bits | 5 |
| 177757 | -21B | `TADTYP` TAD type | 3 |
| 000042 | 42B | `FLAGB` background flags | 3 |
| 000013 | 13B | `DERROR` error code | 2 |
| 177765 | -13B | `FBSIZ` size of XMSG buffers | 1 |
| 177770 | -10B | `BRKTAB` pointer to break table | 1 |
| 177777 | -1 | `DRIVER` saved L-register of input driver | 1 |
| 000000 | 0 | `TDRADDR` address of datafield in resident | 1 |
| 177733 | -45B | not in the printed table (it starts lower down the page) | 1 |

Every value but one lands on a named datafield field, so the trailing word IS the field
offset (READ, settled). (Earlier text here read `177766` as -10B; it is -12B, `DFLAG`.)
TADADM reads and writes TAD datafields in SINTRAN memory directly: the port, the flags,
the TAD type, the error code, the buffer size. **OPEN:** field -45B.

Read or write (READ): the disassembler's `; -> nnnnnn` after `JPL I n` is the address of the
pointer word (P + n), not the target; the target is the word stored there. Pointer words
holding 110037 (write helper): 114345, 114527, 115360. Holding 110006 (read helper): the
rest. So the WRITES into SINTRAN are 10 sites:

| Site | Field written |
|---|---|
| 114371, 115271 | `PORTNO` |
| 114374, 114377 | `DERROR` |
| 114256, 114404 | `DFLAG` (114256 follows a read of `DFLAG` at 114253: read-change-write) |
| 114456 | `TADTYP` |
| 115266 | `DRIVER` |
| 115276 | `FLAGB` |
| 114407 | field -45B |

The block 114365-114407 writes `PORTNO`, `DERROR` twice, `DFLAG` and field -45B one after
another. Read instruction by instruction (READ, 114364-114420):

1. 114370-114371: A from a local variable, written to `PORTNO`.
2. 114373-114374: A cleared, written to `DERROR` (B = the datafield).
3. 114376-114377: B := X (a second datafield address), A still 0, written to `DERROR` of
   that one too - the two are likely the input and output datafields of one TAD (**OPEN**,
   not validated).
4. 114401-114404: `DFLAG` read, one bit cleared (`BSET ZRO 150 DA`), written back.
5. 114406-114407: A := 0, written to field -45B.
6. 114414-114416: `PORTNO` read back; if 0, jump to 114465.
7. 114417: T := 27B (23, XFP2M - port to magic number) and a call follows.

So this block stores a port into a TAD, clears its errors and one flag bit, then asks XMSG
for that port's magic number. **OPEN:** the value stored as `PORTNO` (where the local comes
from), which `DFLAG` bit is cleared.

Callers (READ): nothing points at the block; it is reached by two plain jumps, 114211 and
114261 (`JMP` to 114364). The code before them (114146-114261) is a decision on a record
addressed by B:

- 114146-114150: word B+5, shifted right 8 (its high byte), stored in a local.
- 114151-114155: word B+1 compared with 22B; equal -> 114212, else -> 114207/114211.
- 114212-114215: word B+11B compared with a stored value; different -> 114262.
- 114216-114226: word B+7 minus a stored base = an index X; X must be 0..137B; then
  `LDA I ,X` from the TAD table gives a datafield address (zero -> 114274).
- 114231-114237: that TAD's `PORTNO` is read; if not zero -> another path (114267).
- 114243-114257: with SSPTM set, word B+1 tested; word B+4 set to 1 or the TAD's `DFLAG`
  bit cleared (`BSET ZRO 50 DA`, read-change-write via 114253/114256).
- 114261: jump into the set-up block.

So: a record with a field at B+7 that selects a TAD by number (minus a base), a free TAD is
required (its `PORTNO` must be 0), and then the TAD gets its port set. That is the shape of
"connect request -> pick the TAD -> bind it".

Settled (READ):
- **The base is 1400B = 768**, the first TAD number: the word subtracted at 114217 (`SUB 116`
  -> word 114335) holds 001400. So word B+7 is a TAD (terminal) number, and the TAD index is
  that number minus 768.
- **B points at a buffer inside TADADM, filled from a received message**: at 114100-114105
  T := 6 (XFREA, read from message to user buffer) and a call through 114163; at
  114110-114111 B := word 114201 = 111662B, an address inside the TADADM image. The same
  call pointer 114163 is used with T = 14B (XFSND) at 114073/114142 and T = 7 (XFWRI) at
  114134, so 114163 is TADADM's XMSG-call routine.

So the 22B test and the TAD number at B+7 are fields of a MESSAGE TADADM received.
**OPEN:** the message layout (B+1 = 22B, B+2, B+5 high byte, B+11B).
Checked 2026-12-07 and NOT settled by reading: 22B (18) matches no XMSG function, option or
XROUT service code that fits (`xmsg-constants.json` has 18 only as XFABR, the XROUT error XRNXD and
a crash code), and no captured wire frame has 0x0012 as its second word. The XFREA at 114100 may
read from a displacement, so B+1 need not be the frame's second word. What settles it: a live
measurement - a breakpoint at 114151 in TADADM while a `CONNECT-TO` arrives, reading the buffer
at 111662B (DAP on the receiving machine).

Compared with the wire (DOC, `TAD-Message-Formats.md` lines 1376-1404): the frames that cross
the wire for a connect are CONNECT (`*TADADM` + target name), ACCEPT, SESSION-SETUP
(`06 00 1B 00 1C 01 00 FF 00`) and PORT-ASSIGN, whose `00 0B 02 03 XX` element carries the TAD
index with LU = 768 + XX. TADADM's "terminal number minus 768" is the same numbering. None of
the wire frames has a word 22B at its second word, so the message TADADM tests at 114151 is
not obviously one of them; it may be a SINTRAN-internal message (for example from XROUT or
from SINTRAN's TAD side).

What comes before (READ, 114017-114100), the top of TADADM's message dispatch:

1. 114017-114024: a value compared with 4; equal -> error path (A := -1, routine 114167).
2. 114025-114031: T := 11B (9, XFMST - get message status) through the XMSG-call routine
   114163; the result is stored.
3. 114032-114035: a status word compared with 2; not 2 -> 114077 (the read-and-dispatch
   path above, which reads the message with XFREA and tests word B+1 for 22B).
4. If it IS 2 (114036-114056): two counters are cleared, then X runs 0..137B over the TAD
   table; for every TAD that exists, its `PORTNO` is read; `PORTNO` zero -> one counter +1,
   non-zero -> the other +1. So it counts free and busy TADs.
5. 114057-114073: A := 14B, an XFWRI (T = 7, with bit 140 set) writes 14B bytes, and an
   XFSND (T = 14B) sends the answer back.

So TADADM answers one kind of message (status 2) with a count of free and busy TADs - which
fits the "how many TADs are free" answer a list-systems style request would need - and
every other message goes to the connect path. **OPEN:** what the status word compared with
2 is (a message type from XFMST, or a field of the letter), and the 14B-byte answer layout.

The main receive loop (READ, 113777-114016): A := the port (a local), T := 15B (13, XFRCV -
receive a message on a port) with `BSET ONE 160 DT` (bit 14, XFWAK - wake the task on a
status change) through the XMSG-call routine 114163. If the result is nothing, it loops back
to 113777 (via a check at 114001 that jumps to 113744 when a flag is zero). When a message
is there, the registers are saved and the dispatch above (114017) runs.

The routine at 113744-113766 calls XFDUM (T = 0) and compares the X it gets back with a stored
value; a different X gives error 2 - this is how TADADM notices "X-message has been
restarted" (the XMSG incarnation changed). **NOT VALIDATED:** that the stored value is the
incarnation; the error texts fit.

The port is the same one (READ): the XFOPN result is stored at 113572 by `STA I 131`, through
the pointer word 113723 = 110561; the receive loop loads its port at 114002 by `LDA I 157`,
through the pointer word 114161 = 110561. Both use variable 110561. **OPEN:** where the name
`*TADADM` is given to that port (the XFP2M call right after XFOPN and the send with option bit
10 to XROUT are the candidates).

From 113554B it runs a chain of XMSG calls (function code in T, decimal names from
`SINTRAN/XMSG/xmsg-constants.json`). On a failure it loads an error number into A and jumps
to 113717B. The numbers match the order of its error texts:

| Address | MON 200B with T = | Error no. | Error text |
|---|---|---|---|
| 113557 | 36B = 30 XFPRV, A = -1 | 0 | Request privilege. |
| 113565 | 12B = 10 XFOPN | 1 | Open port. |
| 113575 | 27B = 23 XFP2M | (stored, no error number) | - |
| 113623 | 2 XFGET | 2 | Get message space. |
| 113636 | 7 XFWRI | 3 | Write to message. |
| 113650 | 14B = 12 XFSND, with option bit 10 set | 4 | Send message. |
| 113660 | 40B = 32 XFRRH, with bit 15 XFWTF (wait) | 5 | Receive & read header. |
| 113671 | (X not zero after the receive) | 6 | Inspect letter from Xrout. |
| 113675 | 3 XFREL | 7 | Release message space. |
| 113703 | 0 XFDUM | 10B = 8 | Dummy function (XFDUM). |

Option bit 10 on XFSND is `XFROU`, "message to be sent to XROUT" (`xmsg-constants.json`
option bits; an earlier note here missed it). The letter it sends is in the image at
110607-110615 (READ, big-endian words):

| Word | Value | Meaning |
|---|---|---|
| 110607 | 000102B = 66 | `XSNAM` - "give name to this port" (XROUT service code, `xmsg-constants.json`) |
| 110610 | 000010B = 8 | length (OPEN: of the rest, 8 bytes = FF 07 + 6 of the name? not checked) |
| 110611 | `FF 07` | the same `FF` + length 7 that precedes the name in the captured CONNECT letter |
| 110612-110615 | `*TADADM'` | the name, 7 characters, `'` end mark |

So the start-up chain is: XFPRV, XFOPN, XFP2M, XFGET, XFWRI this XSNAM letter, XFSND to XROUT,
wait for XROUT's answer (XFRRH), check it ("Inspect letter from Xrout"), XFREL. That is how the
port gets the name `*TADADM` (READ, settled). For sintranx: a TADADM-like server opens a port
and names it `*TADADM` with an XSNAM letter to XROUT.

## 3b. Where the other monitor calls sit (READ, M image)

All 11 MON 200B sites: the nine of the start-up chain above (113557-113703), one at 113344
and one at 113752 (T = 0, XFDUM). The rest: 122B/123B/124B (reserve, release, force reserve)
and 100B (start RT program) between 113213 and 113260, 105B (stop RT program) at 113334, 64B
(warning message) at 114517, 104B (suspend) at 114747, 152B (get RT name) at 116047.

So TADADM itself makes very few XMSG calls. **OPEN:** whether the start-up chain is also
the per-connection code (it is entered with `JPL`, so it may be a routine called more than
once), and where the TAD traffic itself is handled. SINTRAN's own TAD driver is NPL source in
version J: `06-COS-TAD-RES-CODE.NPL` (766 lines, "TAD RESIDENT PART": per-TAD stacks in
physical memory, `TSBANK`/`TSSIZE`/`TSTADD`) and `20-COS-TAD-POF-CODE.NPL` (2216 lines).

## 4. Texts that say what it does (READ)

- "TADADM requires version L of SINTRAN or a later version." / "Sintran link addr..." /
  "Please consult your Sintran listing." - so it uses SINTRAN addresses that depend on the
  SINTRAN version. **OPEN:** which addresses.
- "X-message is not running! - I am now stopping." / "X-message has been restarted! - I am
  now stopping."
- The `@TAD` listing header: `TAD/TYP RESERV ESCAP PORTNO - PORTNO TERMNO USER SYSTEM`, and
  the states `No`, `Enab`, `Disab`, `Discon`.
- Connection results: "Connection lost!", "User unknown.", "Not received!".

The K file also carries leftover pieces of TADADM's NPL source in its slack (READ), among them:
- `T:=XFWHD; CALL BXMSG` (build message), `T:=XFSND BONE XFWTF` (send and wait);
- `X:=BDPORT` (its port), `IF A=XEIMA OR A=XERNA`;
- a routine `CLEAN`, "called when XMSG is stopped to stop and reset ports of all TADs active
  at the time", which loops `FOR X:=0 TO 137` over a table `BADTBL` (so up to 140B = 96 TADs).
These are fragments, not the program's code; the code itself is to be read from the
disassembly.

## 5. Measured on the TCP/IP test machine (2026-12-06)

- `@TAD` lists TADs 768-777; 768 is held by `FTP-Server-C07`, the rest `Discon`.
- A telnet login is on terminal 1029, not on any of these TADs (see
  `SINTRAN/Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md`). **OPEN:** whether 1029 is
  one of SINTRAN's MTAD terminals, and whether `CONNECT-TO` uses TADADM's TADs (not
  measured here).
- MEASURED 2026-12-07: 1029 IS an MTAD terminal. `*DUMP-DATAFIELD 2005,I,` in
  `@SINTRAN-SERVICE-PROGRAM` prints the MTAD layout (`MTDFLI`, `MTRTP`, `MTDFTYP` 11B, `MTFLAG`,
  `MTMID`); `*DUMP-DATAFIELD 1400,I,` (TAD 768) prints the TAD layout (`TADTYP` 377B, `NOBUFF` 3,
  `FBSIZ` 410B, `PORTNO` 5, `BUFFID`) - the same field names as the release information table used
  in section 3a. So telnet does not go through TADADM at all.

## 5a. How TADADM and SINTRAN's TAD driver split the work (READ, version J NPL source)

From `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/20-COS-TAD-POF-CODE.NPL` lines 1125-1206 (version J,
1985; the M behaviour is not yet compared):

- The TAD driver lives in SINTRAN. Its entry points (comment at line 1129): `INIBDR` "initial
  start, called from TADADM in connection-phase"; `INISND` "initial send, called from TADADM
  to send start-buffer"; `BDRINP` the input driver, "activated first time from INIBDR else
  activated by XMSG when receiving a buffer"; `BERESP` escape response; `STOTAD` stop a TAD
  ("the port is disconnected if open"); `BDDSCN` disconnect without logging out; `BDROUT` the
  output driver, "activated from output calls".
- `INIBDR` (level 10, "programmed from TADADM with B = TAD input-datafield"): opens an XMSG
  port if the datafield's `PORTNO` is 0, reserves `NOBUFF` buffers of `FBSIZ` bytes with XFGET
  into the output datafield's free pool, stores the port in `PORTNO`, returns to TADADM.
- `INISND`: takes a buffer from the pool, `XFSCM` (set current), writes a dummy-message
  header (`XFWHD` with `DMMES` = `7DUMM`), sends it with `XFSND` to `DFOPP.PARTNER` (the remote
  port, in the output datafield), then `XFWDF` with `BDRINP` - XMSG wakes the input driver
  when a buffer arrives - sets the line-OK bit, resets the stacks and enters receive mode.
- Message types named in the driver (lines 1145-1161): DUMM (dummy / empty buffer), ESCA
  (escape), RLOC (remote local, rubout NORD-NET), DCON (disconnect), CERS (CESC response),
  RECO (reset confirm), NWRE (nowait restart), ISRS (ISIZE response), ERRS (error response),
  TREP (TREPP status), RFI, ESRS / EDRS (escape response, escape enabled / disabled).
- The driver reads and writes the TAD messages directly in XMSG buffers (`DRXACC`, `CREMES`,
  `GETMES`, `BYTPUT`, `BYTGET`, ...), and serves the terminal monitor calls for a TAD
  (`BB4INW` MON 63, `BB8INP` MON 310, `PISIZ` ISIZE, `BOSIZ` OSIZE).

Version L has the same driver with the same entry points: `SINTRAN/NPL-SOURCE/NPL/MP-P2-TAD.NPL`
(`@DEV (S-S-L)MP-P2-TAD:NPL`, 988 lines, with addresses), comment at line 307, `INIBDR` at
075130B and `INISND` at 075220B (lines 382, 398); L adds `TDRINP` to the entry list (line 363).

What the wire already shows (earlier captures, `SINTRAN/TAD/TAD-Message-Formats.md` around
lines 1379-1406 and 1582): `CONNECT-TO` sends an XROUT letter addressed to `*TADADM` with the
target system name (`*TADADM` `00` `FE 04` `"D102"`), and `*TADADM` is the only name seen on
the wire in XROUT letters; list-systems is also a `*TADADM` letter.

So the split in J is: TADADM accepts the connection and picks the TAD (datafield, partner
port); SINTRAN's driver then carries every character over XMSG. For sintranx this means a
remote session needs the driver half (TAD messages on an XMSG port, woken per buffer) plus the
TADADM half (who may connect, which TAD, `PARTNER`). **OPEN:** that M works the same way; how
TADADM receives the connect request (its XMSG name `*TADADM`) and calls `INIBDR`/`INISND`.

## 5a2. Value 22B - what reading the source settled, and what it did not (2026-12-07)

- **The SINTRAN source does not send it.** In the J and L NPL sources TADADM appears only as the CALLER
  of the TAD driver (`INIBDR`, `INISND`, `20-COS-TAD-POF-CODE.NPL` line 1130, `MP-P2-TAD.NPL` line 307).
  No NPL routine builds a message for TADADM.
- **What TADADM receives is a letter forwarded by XROUT, header included** (READ: `ND-60.164.3 EN COSMOS
  Programmer Guide`, appendix B section 3.4: for a port named with XSNAM "the whole message is forwarded").
  The layout of such a message (appendix B section 2): byte 0 serial number, byte 1 service number (XSLET =
  65 = 0x41), bytes 2-3 length of the rest in bytes, then parameter blocks `type, length, data` on even
  boundaries (strings have negative type).
- **The captured letter to `*TADADM`** (`SINTRAN/Devices/HDLC/HDLC-ALL.md`, "Line 16"):
  `00 41 0014 | FF 07 "*TADADM" 00 | FE 04 "D102" | 04 02 0001` = serial 0, XSLET, length 20,
  parameter 1 port name, parameter 2 system name, parameter 4 "local area only" = 1.
  Its length word is 0x14 = 24B, NOT 22B, so "word B+1 = the XROUT length word" does not fit this letter
  as captured - unless the far XROUT changes the letter before forwarding (for example drops the system
  name). **NOT VALIDATED either way.**
- **Live measurement failed (2026-12-07, D102, DAP 4102):** a breakpoint at TADADM's K address 114177
  (`LDA ,B 1` before `SAT 22`) is hit at once by OTHER programs at the same virtual address (the word
  there was not 044401). A virtual-address breakpoint cannot single out one RT program. The K TADADM
  (D100/D102, md5 513c5cd1..., 3736 words at 110000B) is NOT the M one (TCP-M): the 22B test is at
  114200 in K, 114151 in M.
- **READ in the K disassembly (2026-12-07): the read call and B.** 114126-114133: `SAT 6` (T = 6 =
  XFREA, `xmsg-constants.json`), `LDA I 65` -> word 110612 (byte count) then `COPY SA DD` (D = count),
  `LDA 76` -> word 114227 = 111671 (A = buffer), `COPY 0 DX` (X = displacement 0), then `JPL I 56` ->
  113372 = a bare `MON 200`. Register use per `SINTRAN/XMSG/DOC/XMSG-API.md` (XFREA: D = NBYTES,
  A = UADD, X = DISP). Then 114136-114137 `LDA 71` -> the same word 114227, `COPY SA DB`: **B = 111671
  = the start of the buffer the message was read into from byte 0.** So word B+1 is message bytes 2-3,
  B+5 high byte is byte 10, B+7 is bytes 14-15 (the TAD number), B+11B is bytes 18-19.
  If the message is in XROUT format (appendix B), bytes 2-3 are the length of the rest, and 22B means
  "the rest is 18 bytes, 22 bytes in all". **That last step is NOT VALIDATED**: the captured XSLET letter
  has length 20, so the message TADADM tests is not that letter unchanged.
- **Ghidra (2026-12-07, Ronny loaded `COS-TADADM.BPUN` with the BPUN loader; addresses in hex word
  addresses).** Confirms the read above: 0x9855 XFREA from displacement 0 into 0x93B9, 0x985E B := 0x93B9.
  NEW: before the 22B test there is a second test. 0x9860-0x9864: X := 0x95BA, word B+2 (message bytes
  4-5) compared with word X+2 = 0x95BC (= 0x0600 in the image); only if EQUAL does it go on to 0x987C,
  where B+5's high byte is saved and B+1 is compared with 0x12 (22B). Equal -> 0x98A0: word B+9 compared
  with the word at 0x910C, then TAD index = B+7 minus a base, must be 0..0x5F and free.
  The words at 0x95BA are `0000 0000 0600 1B00 1C01 0000 0B02 0000 1102 0000 FF00`: TAD elements
  (`0B 02` is the logical-unit element 7LUN that RetroIO's TadServer sends as `0B 02 03 02`; `FF 00`
  ends a chain). A second block at 0x95C7 starts `0018 0007 0500 0000 0000 1F03 ...` (`1F` = OPSV).
  So the message TADADM checks is compared against TAD-message data it holds itself. Which message it
  is, and what 22B means, is still **OPEN**. Comments with these findings are set in the Ghidra
  program at 0x9855, 0x985E, 0x9861 and 0x987F.
- **Function names set in Ghidra (2026-12-07, K version, hex word addresses).** Every name rests on the
  code read; the Ghidra function comments give the evidence and mark what is NOT VALIDATED.

  | Address | Name | What it does |
  |---|---|---|
  | 0x9006 / 0x901F | ReadSintranWord / WriteSintranWord | datafield field at an inline offset, LDATX/STATX when bit 11 of B+3 |
  | 0x903B / 0x9054 | ReadSintranDouble / WriteSintranDouble | same, double word (LDDTX/STDTX) |
  | 0x9070 | ReadSintranWordToX | one field into X (LDXTX) |
  | 0x9088 / 0x90A0 | PcrEnterSaved / PcrLeaveRestore | around every XMSG call: page control register 0x4B8E/0x4C8E (purpose NOT VALIDATED) |
  | 0x90B3 | StartLevel10Routine | IRW into level-10 registers + MST: runs a TAD driver routine on level 10 |
  | 0x96EC | AbortTadadm | MON 105 on itself |
  | 0x96FA | XmsgCall | MON 200, error return first |
  | 0x970C, 0x9721, 0x9728, 0x972C, 0x9738, 0x9747 | PrintText, PrintNewline, PrintChar, DigitToChar, PrintOctal, PrintDecimal | console output (MON 2) |
  | 0x9782 | TadadmStart | entry: XFPRV, XFOPN, name the port, loop |
  | 0x9985 | FindFreeTadOfType | round-robin over 96 TADs: TADTYP equal to the wanted type (or 0xFF) and PORTNO 0 |
  | 0x99BB | TadNeedsService | field tests, names NOT VALIDATED |
  | 0x99D9 | ServiceNextTadOrHold | idle loop; HOLD when nothing to do |
  | 0x9A11 | CheckTadPeersAlive | XFM2P on each busy TAD's remote magic number; XEIMA -> close the TAD |
  | 0x9A70 | SendHeaderToTadPeer | XFGET, XFSCM, XFWHD, XFSND (secure) to the TAD's remote magic number |
  | 0x9AB6 | ReleaseMessage | XFREL |
  | 0x9ABE | ShutdownAllTadsAndAbort | frees every TAD, prints the busy ones, aborts |
  | 0x9E1A | XroutRequest | XFGET, XFWRI 10 bytes, XFSND to XROUT, XFRCV wait |

  **New fact from FindFreeTadOfType:** the high byte of message word B+5, saved at 0x987E into word
  0x95C5, is the TERMINAL TYPE the caller wants: a TAD is chosen only if its TADTYP field equals it
  (or the TAD's type is 0xFF, any). So the connect message carries a wanted terminal type.
- **CORRECTION from the Ghidra main loop (0x9816, 2026-12-07):** the branch earlier described as
  "status 2 / any other status" is on the MESSAGE TYPE that XFRCV returns in T (xmsg-constants.json):
  T = 0 no message (idle work), T = 4 XMTRE (returned undelivered, released), T = 2 XMROU (routed via
  XROUT = the CONNECT LETTER -> count free/busy TADs and answer with 12 bytes), any other type = a normal
  message straight from a remote port -> XFREA and the 0x0600 / 22B tests. **So the 22B message is NOT
  the connect letter** - it is a later direct message from the caller's port. That is why the captured
  letter's length (20) did not match. Which TAD message it is: OPEN. Candidates to check against RetroIO
  and the captures: the caller's first message on the connection after the accept.
- **22B SETTLED (2026-12-07), by matching three sources that agree field for field:**
  1. TADADM's own block at 0x95BA: `0000 0000 | 06 00 | 1B 00 | 1C 01 .. | 00 | 0B 02 .. .. | 11 02 .. .. | FF 00`
     and its second block at 0x95C7: `00 18 | 00 07 05 00 .... | 1F 03 ...` - a LENGTH word in front of the
     TAD elements (0x18 = 24 = the 24-byte port assignment RetroIO's `TadServer.cs` copies from a real capture).
  2. The opcode names in SINTRAN's symbol table `SINTRAN/NPL-SOURCE/SYMBOLS/K03/*.SYMB.TXT`:
     `7CORQ=000006`, `7KEYI=000033` (0x1B), `7BADT=000034` (0x1C), `7LUN=000013` (0x0B), `7PASS=000021` (0x11).
  3. RetroIO's caller (`TadConnectClient.cs` session-setup) sends `06 00 | 1B 00 | 1C 01 00 | FF 00`.

  So the direct message TADADM reads is the caller's **connect request (7CORQ)**: word B+1 is the length of
  its element chain and **22B = 18 bytes = the FULL form**: 7CORQ, 7KEYI, 7BADT (one byte: terminal type),
  a fill byte, 7LUN (two bytes: the TAD number asked for), 7PASS (two bytes), FF 00. Field by field:
  B+2 = `06 00` (checked first, against the block), B+5 high byte = the 7BADT value (saved to 0x95C5 =
  wanted terminal type), B+7 = the 7LUN value (TAD number, minus 768 = index 0..95), B+9 = the 7PASS value,
  compared with the word at 0x910C.
  - **Length 18:** the caller asks for ONE PARTICULAR TAD; it is given only if the 7PASS value matches and
    that TAD is free.
  - **Any other length** (the short form, 9 bytes: `06 00 1B 00 1C 01 00 FF 00`, MEASURED 2026-12-07 as the real CONNECT-TO's request on SINTRAN L - nd-lang `docs/measurements/tad-login-lane2-2026-12-07.md` step 5; TADADM's 28-byte write there is the 4-byte head `00 00 00 18` plus the 24-byte answer that matches the 0x95C7 block): 0x989D -> FindFreeTadOfType hands out any
    free TAD whose type matches the 7BADT value.
  READ, not measured. **OPEN:** where the word at 0x910C (the expected 7PASS value) comes from, the meaning
  of 7KEYI, and the 4-byte prefix before the length word (word B+0).
- **The full-form check, READ 2026-12-07 in Ghidra (0x98A0, version K):** the 7PASS value (B+9) must equal
  the word at 0x910C, else result code 6. Then TAD index = 7LUN value (B+7) - 768; outside 0..95, or no
  TAD in table 0x9115 at that index, gives code 4. Otherwise TADADM reads the TAD's datafield word -3 to
  see if it is in use. The result code is written into the LOW byte of word 0x95D7. CORRECTION (same day):
  that is NOT inside the 24-byte success block at 0x95C7 but in a SECOND block at 0x95D5: length word 4,
  then `00 | 07 01 code` - a 7CORS (0x07, connect response) element with one data byte, the result code.
  The success block is the same element with five bytes, `00 | 07 05 system port`. So 0x07 IS 7CORS by
  TADADM's own use, and a refusal is a 4-byte 7CORS carrying the code. Codes seen: 6 = wrong 7PASS,
  4 = bad or missing TAD number, 2 = no free TAD of the wanted type (short form: FindFreeTadOfType's
  plain return at 0x989E, using the usual ND rule plain return = fail, skip return = success).
  Code 5 is set when the asked-for TAD is in use and SendHeaderToTadPeer to its owner takes the skip
  return - meaning (TAD busy?) **NOT VALIDATED**. Code 3 (0x9924 -> 0x994B): on the granted path (0x990A)
  TADADM fills the TAD's datafield, starts the TAD's level-10 routine, then reads datafield word -3 again;
  if it is 0 the TAD did not stay taken and the answer is code 3. What clears it: **NOT VALIDATED**.
- **Where the expected 7PASS value comes from, READ 2026-12-07 (Ghidra, version K):** TADADM has a SECOND
  entry point. Word 0x9000 jumps to TadadmStart (0x9782); word 0x9001 is `JMP I *0x9003`, and 0x9003 holds
  0x95E2. That code is TADADM's **link-to-SINTRAN routine** - its own messages say so:
  "Sintran link addresses corrupted in array SINADD", "Please consult your Sintran listing",
  "TADADM requires version K of SINTRAN or a later version", "TADADM has not been started".
  It is entered with a pointer to SINTRAN's **SINADD** array (in T). Word 0 goes to 0x910C - the value a
  full 7CORQ's 7PASS must equal - and words 2..10 to 0x9108, 0x9109, 0x910D, 0x910E, 0x910F, 0x9110,
  0x9111, 0x910A, 0x910B (pointer table 0x9650; 0x910E..0x9111 are later passed to StartLevel10Routine).
  Words 2..7 must be non-zero, else the SINADD message. So the 7PASS value is supplied BY SINTRAN, not
  typed by an operator. **MEASURED 2026-12-07 on D102 (SINTRAN VSX/500 K):** `@LOOK-AT SEGMENT 36`,
  then `110000/` = 125002 (TADADM's first word, so the address is right) and `110414/` (0x910C) =
  **000000**. The neighbouring words the same routine fills are set (110410/ 062733, 110416/ 050271,
  110406/ 000113, 110407/ 000500), so TADADM had linked: on this machine a full 7CORQ needs 7PASS = 0.
  **The whole array, MEASURED 2026-12-07 18:11 on D102** (`@LOOK-AT SEGMENT 36`), with the K03 symbol
  table names where one value has exactly one or an obvious name (K03 is the closest table we have to
  D102's SINTRAN K - NOT VALIDATED that it is the same build):

  | SINADD word | TADADM word (octal) | Value | K03 name(s) |
  |---|---|---|---|
  | 0 | 110414 (0x910C) | 000000 | - (the 7PASS value) |
  | 2 | 110410 (0x9108) | 062733 | OFRND |
  | 3 | 110411 (0x9109) | 011577 | LOGPH |
  | 4 | 110415 (0x910D) | 027440 | SLV10 = SLV11 = SLV12 = SLV13 |
  | 5 | 110416 (0x910E) | 050271 | none |
  | 6 | 110417 (0x910F) | 050361 | none |
  | 7 | 110420 (0x9110) | 051512 | none |
  | 8 | 110421 (0x9111) | 051642 | none |
  | 9 | 110412 (0x910A) | 000001 | (a count or flag, not an address - GUESS) |
  | 10 | 110413 (0x910B) | 004010 | CURPR or 9FSSG |

  So SINADD is a list of SINTRAN entry points and variables TADADM needs (OFRND, LOGPH, the level-switch
  routine SLV1x; words 5..8 are the ones passed to StartLevel10Routine). That makes word 0 most likely a
  plain value, not an address - a GUESS, NOT VALIDATED. Words 5..8 have no K03 name; finding them in the
  source the SINTRAN K image was built from would name them.
- **Who calls the link entry 110001, READ 2026-12-09 in Ghidra:** commoncode 015770 (0x1BF8), from the
  S3COM routine at 115141 (0x9A61) behind TADADM / START-TADADM / STOP-TADADM. With X = 1 it does MON
  44B RUSER and puts word 9 of the user entry (the password hash) in SINADD word 0 (0x1BEB), then
  enters segment 36B (S3TAD) and calls 110001 with T = 0x1BEB. So SINADD word 0 = 7PASS = a user's
  password hash. Which user: OPEN (name buffer 0xB305 empty in the saved image).
- **Code-5 check 0x99bb, RE-READ 2026-12-09 in Ghidra (corrects the entry below):** helper 0x9006
  (GetField) returns A = the field at the offset in the word after the call, from the datafield in B;
  when bit 11 of word 3 of B is set it reads it from PHYSICAL memory (LDATX) at page (word -4) SHR 6,
  offset (word -3) + field offset. Helper 0x9070 (GetPartnerDatafield) returns B = word **12B** of B
  (LDX 0xa,B), or with bit 11 set the physical word at offset (word -3)+1; X = the old B. 0x99bb:
  GetPartnerDatafield, GetField -10B of the PARTNER; 0 -> pass. Else back to the own datafield (COPY
  SX DB), GetField 5 (bit 11 set) or 50B (clear) of the OWN datafield, AND 377B, pass if >= 3 (SKP IF
  DA GRE ST with T=3; GRE = signed greater-or-equal, ND-100 manual). Plain return = refuse = code 5.
  The earlier text ("field 1", "above 3", the 5/50B read on the partner) was wrong. Field names from
  the M table (12B DFOPP, -10B BRKTAB, 5 OSVTPN = partner's SINTRAN version and TAD protocol number)
  are NOT VALIDATED for K. Comments set in Ghidra at 0x9006, 0x9070, 0x99bb.
- **Refusal code 5, READ 2026-12-07 (TADADM K, Ghidra, re-read by me):** the connect code calls
  SendHeaderToTadPeer (0x9a70) at 0x98b3; its middle exit (0x98b5) jumps to 0x98cd, which writes 5 into
  the 0x95D5 refusal block. That exit is taken only when 0x99bb returns without a skip. 0x99bb calls
  0x9070, which loads B from field 1 of the TAD datafield (XDFOPP in the M table), then reads field -10B
  there. If it is 0 the check passes. Otherwise it reads field 5 (bit 11 of word 3 set) or field 50B (clear),
  keeps the low byte, and passes only when that byte is above 3. Field NAMES: NOT VALIDATED - the printed
  tables are version M, this binary is K, and in M's TAD OUTPUT table -10/5/50 are SCREEN/POOLL1/TRM2OEV,
  which do not read as a sensible check. The helper session's "owner still answers" is withdrawn.
  **OPEN:** what SINADD word 0 means (SINADD is not in our NPL sources) and which
  command enters here (the manual's START-TADADM "links to SINTRAN", ND-60.128.5 - NOT VALIDATED that it
  is this entry).
- **Second Ghidra pass, 2026-12-07 (a helper session read these; NOT re-checked by me - Ghidra was handed
  back to another session; treat as NOT VALIDATED until re-read):**
  - SendHeaderToTadPeer (0x9A70) has three exits: plain return when one of its XMSG calls fails (T = 2, 8,
    5, or the XFSND with an error other than -0x13/-0x19); one skip when the check at 0x99BB refuses or
    the XFSND succeeds; two skips when the XFSND fails with exactly -0x13 (-19) or -0x19 (-25). At 0x98B3
    the one-skip exit leads to result code 5 and the two-skip exit goes on to start the TAD. So code 5 =
    "the asked-for TAD's current owner still answers (or 0x99BB refuses)"; a TAD whose old owner is gone
    (XMSG errors -19 / -25) is taken over. Meaning of 0x99BB's test: OPEN.
  - Not-a-7CORQ answer (0x9865): XFWRI from 0x95D8 with D = 8, then XFSND. If XFWRI takes A = buffer and
    D = byte count, the 8 bytes sent are `0000 0004 00FE 01xx` (xx = low byte of the received first word).
  - Granted path (0x990A): datafield -2 (double) <- *0x918B, -3 <- *0x918D, +0xB <- 0 then X, -0x0A bit 13
    cleared, -0x25 <- 0; then StartLevel10Routine(*0x910E), re-read -3 (0 -> code 3), then an XMSG call
    with T = 0x17 and the accept reply. Field meanings: OPEN.
  - No unnamed functions are left.
- **A direct message that is not a 7CORQ** (B+2 differs from 06 00, test at 0x9863) is answered from a
  third block at 0x95D9 (words `0004 00FE 0100 0041 0008 0102 0000 0202 0000 F800`), with the low byte of
  the received first word copied into it. FE matches 7REJE by value. Which bytes go out: **OPEN**. 
- **Next (Ronny, 2026-12-07): reverse engineer TADADM** - follow its XFREA call in K to the buffer and
  displacement, so B is known, then read which field of the letter word B+1 is.

## 5b. What the C# code already has (READ, 2026-12-07)

RetroIO already answers a `CONNECT-TO` from the TADADM side, at the WIRE level:
`RetroIO.Protocols.Xmsg.Node/src/Tad/TadTerminalResponder.cs` ("answers an incoming connect-to
(SYSTEM-TAD) session", replying from the TADADM well-known port 2). Its frames are copied from the
capture `2026-04-09-0025-tad-connect-to-d102-from-d100.pcapng` (accept trailer
`01 02 0000 02 02 000A`); its own remarks mark the sequencing as INFERRED. The client side is
`TadSession.cs` / `TadAskerSession.cs` / `TadConnectClient.cs`, the TAD opcodes are in
`RetroIO.Protocols.Xmsg/src/SubProtocol/TadOpcodes.cs` and `TadOp.cs`. A copy of the older code
is in this repository under `SINTRAN/XMSG/SRC/Xmsg.Node/Tad/`.

What the C# does NOT have, and this carve adds: TADADM's inside - the start-up (XSNAM `*TADADM`
to XROUT), the free/busy count answer, the choice of TAD by terminal number - 768, and the
datafield fields it writes in SINTRAN. The value 22B is not in the C# code either (no TAD
opcode 0x12 in `TadOpcodes.cs`, no 22B in the responder), which fits 22B being a SINTRAN-internal
message rather than a wire frame - still **OPEN**.

## 6. Next

1. Find TADADM's main loop from the start address 125001B and name its routines.
2. Read how it answers a connect letter from XROUT and binds a TAD to a remote port.
3. Read which SINTRAN addresses it uses (the "link address" check).
4. Compare with SINTRAN's TAD driver source (version J NPL) for the TAD side.

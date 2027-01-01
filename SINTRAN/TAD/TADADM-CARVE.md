# TADADM - how the TAD administrator works, read from its code

TADADM is the SINTRAN program that receives a `CONNECT-TO` from another system and gives the caller a
TAD (a terminal without a line of its own). This page says how it starts, how it finds a free TAD, which
messages it takes and answers, and which SINTRAN data it changes. It is read from two builds of
`COS-TADADM:BPUN` (SINTRAN K and M).

Marks used: **READ** = read from the program's bytes or from source, **DOC** = from an ND document,
**MEASURED** = seen on a running SINTRAN (on the RetroCore emulator unless another is named), **OPEN** = not known,
**NOT VALIDATED** = a reading or a name that nothing has confirmed.

## 0. Summary

1. TADADM is a built-in RT program of SINTRAN (RT description in the J generation source), loaded at
   110000B. In the M build its start code is at 113554B, in the K build at 0x9782 (113602B).
2. Start-up: it asks XMSG for privilege, opens one XMSG port, gets the port's magic number, and sends one
   letter to XROUT that gives the port the name `*TADADM`.
3. Main loop: wait for a message on that port (XFRCV), then branch on the message type that XFRCV returns in T:
   - 2 (XMROU, routed through XROUT) is the connect letter: count free and busy TADs and send the answer;
   - 4 (XMTRE) is an own message that came back undelivered: release it;
   - 0: no message, do idle work;
   - any other type is a message straight from a remote port. TADADM reads it and tests for a connect
     request, **7CORQ**. It then picks a TAD, sets it up and answers with **7CORS**.
4. TADADM reads and writes TAD datafields in SINTRAN memory directly, through small privileged helpers
   (alternative page table). All field offsets but one match the M release information (section 3a).
5. SINTRAN's own TAD driver carries the characters once TADADM has bound the TAD (section 5a).

So a remote terminal has two halves: a TADADM on an XMSG port that binds terminal numbers 768 and up to
remote ports, and the TAD driver's message protocol on each bound port. An emulator that offers
`CONNECT-TO` without running TADADM has to supply both. Telnet over TCP/IP does not go through TADADM (section 5).

## 1. The files

| File | Version | Where | Size |
|---|---|---|---|
| `(SYSTEM)COS-TADADM:BPUN` | K, revision 01 (READ: banner text) | this repository, `SINTRAN/XMSG/COS-TADADM.BPUN` | 8035 bytes |
| `(SYSTEM)COS-TADADM:BPUN` | M, revision 00 (READ: banner text) | a SINTRAN VSX/500 M pack with TCP/IP (not in this repository) | 7453 bytes |
| `COS-TADADM:BPUN` | J | the version J distribution floppies (`SINTRAN/NPL-SOURCE-2/README.md`) | not copied |

The two builds are not the same: K has 3736 words, M has 3716, and the same test is at different addresses
(the test for the full connect request is at 114200B in K and 114151B in M).

SINTRAN's own half of TAD is NPL source in version J: `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/06-COS-TAD-RES-CODE.NPL`
and `20-COS-TAD-POF-CODE.NPL` (the M pack also holds `(NPL)06-COS-TAD-RES-C:NPL` and
`(NPL)20-COS-TAD-POF-C:NPL`). TADADM's own source is not in the repository.

## 2. The M file's layout (READ)

`:BPUN` absolute binary: the text `125001` CR `110000` CR, then `!`, then load address
110000B, word count 7204B (3716 words), the words, and a 16-bit sum. The sum checks
(3162B both), so the image is intact. Load at 110000B. The value 125001B is outside the image, so it is
not the entry; what it is: **OPEN**. The entry is in section 3a.

To disassemble: unpack the words and run `nd100-dis -a -b 0110000` on them (little-endian
words).

## 2a. TADADM is a built-in RT program of SINTRAN (READ, version J source and M06 symbols)

SINTRAN's own generation source defines its RT description: `TADAD, 0;1040;0;0;0;0;110000;5BADM`
(`SINTRAN/NPL-SOURCE-2/NPL-CLEAN/03-SIN3-GEN.NPL` line 273) - start address 110000B, the same
address the `:BPUN` loads at. Its segment is set up in
`04-SIN4-GEN.NPL` line 460 (`SG36, ... % TADADM SEGMENT`). In M06, `TADAD` = 014440B
(`SINTRAN/NPL-SOURCE/SYMBOLS/M06/SYMBOL-2-LIST.SYMB.TXT` line 382). In the generation listing `s3vs-4.symb`
line 1126 it is "TAD ADMINISTRATOR RT-DESCRIPTION", start address 110000, segment 5BADM, priority 40.

The M06 addresses of the driver entries TADADM calls: `INIBD` = 076300B, `INISN` = 076370B,
`BDRIN` = 076460B, `STOTA` = 077565B, `BDDSC` = 077721B (same file). None of these values
appears as a word in the M TADADM image (READ: all 3716 words). TADADM gets the SINTRAN addresses it needs
from SINTRAN, in the array SINADD (section 4a).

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

## 3a. Entry, helpers and the datafields it touches (READ, M image)

Word 110000 is `JMP I 2` through word 110002 = 113554B, the start code. Word 110001 is a second entry, the
one SINTRAN calls to hand over its addresses (section 4a). The words
110006-110071 are two small privileged helpers (READ): with interrupts off they set the
SSPTM status bit (alternative page table), take an address from the word list after the call
(`LDT ,B 0` / `LDX ,B -3`), and do `LDATX` (110023, read a word) or `STATX` (110056, write a
word) - a "read SINTRAN memory" and a "write SINTRAN memory" routine.

Callers (READ): their addresses 110006 / 110037 sit as words in 15 routine descriptors
(114175, 114340, 114345, 114527, ...). Three call sites (114047, 114232, 114253)
share one shape: a loop with `SAT 137` and `SKP IF DT GRE SX` (X runs 0..137B), `LDA I ,X`
from a table, the entry copied to B, `JPL I` to the routine, and a small negative word after
the call (`177775` = -3, `177766` = -12B). This matches the `CLEAN` fragment in section 4
(`FOR X:=0 TO 137` over `BADTBL`): TADADM walks a table of up to 140B (96) TAD datafield addresses
and reads or writes fields of each datafield in SINTRAN memory. The word after the call is the field offset.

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

Every value but one lands on a named datafield field. **OPEN:** field -45B.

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

### Setting up the chosen TAD (M, 114364-114420)

1. 114370-114371: A from a local variable, written to `PORTNO`.
2. 114373-114374: A cleared, written to `DERROR` (B = the datafield).
3. 114376-114377: B := X (a second datafield address), A still 0, written to `DERROR` of
   that one too - the two are likely the input and output datafields of one TAD (NOT VALIDATED).
4. 114401-114404: `DFLAG` read, one bit cleared (`BSET ZRO 150 DA`), written back.
5. 114406-114407: A := 0, written to field -45B.
6. 114414-114416: `PORTNO` read back; if 0, jump to 114465.
7. 114417: T := 27B (23, XFP2M - port to magic number) and a call follows.

So this block stores a port into a TAD, clears its errors and one flag bit, then asks XMSG
for that port's magic number. **OPEN:** where the stored port number comes from. The block is reached by two
plain jumps, 114211 and 114261 (`JMP` to 114364).

### The test of the received message (M, 114100-114261)

TADADM reads the message with XFREA (114100-114105, T := 6, through its XMSG routine 114163) into the buffer
at 111662B, from byte 0. In the code below B points at that buffer, so word B+n is bytes 2n and 2n+1 of the message.

- 114146-114150: word B+5, shifted right 8 (its high byte), stored in a local.
- 114151-114155: word B+1 compared with 22B; equal -> 114212, else -> 114207/114211.
- 114212-114215: word B+11B compared with a stored value; different -> 114262.
- 114216-114226: word B+7 minus a stored base = an index X; X must be 0..137B; then
  `LDA I ,X` from the TAD table gives a datafield address (zero -> 114274).
- 114231-114237: that TAD's `PORTNO` is read; if not zero -> another path (114267).
- 114243-114257: with SSPTM set, word B+1 tested; word B+4 set to 1 or the TAD's `DFLAG`
  bit cleared (`BSET ZRO 50 DA`, read-change-write via 114253/114256).
- 114261: jump into the set-up block.

The base is 1400B = 768, the first TAD number: the word subtracted at 114217 (`SUB 116`
-> word 114335) holds 001400. What the fields are is in section 5a2.

### The main loop (M, 113777-114142)

The receive loop (113777-114016): A := the port (a local), T := 15B (13, XFRCV -
receive a message on a port) with `BSET ONE 160 DT` (bit 14, XFWAK - wake the task on a
status change) through the XMSG routine 114163. If there is no message it loops back
to 113777 (via a check at 114001 that jumps to 113744 when a flag is zero). When a message
is there, the registers are saved and the code at 114017 branches on the message type:

1. 114017-114024: type 4 (returned undelivered) -> A := -1, routine 114167.
2. 114025-114031: T := 11B (9, XFMST - get message status) through the XMSG
   routine; the result is stored.
3. 114032-114035: type not 2 -> 114077, the read and test above.
4. Type 2 (114036-114056): two counters are cleared, then X runs 0..137B over the TAD
   table; for every TAD that exists, its `PORTNO` is read; zero -> one counter +1,
   not zero -> the other +1. So it counts free and busy TADs.
5. 114057-114073: A := 14B, an XFWRI (T = 7, with bit 140 set) writes 14B bytes (12), and an
   XFSND (T = 14B) sends the answer back. **OPEN:** the layout of those 12 bytes.

The routine at 113744-113766 calls XFDUM (T = 0) and compares the X it gets back with a stored
value; a different X gives error 2 - this is how TADADM notices "X-message has been
restarted". **NOT VALIDATED:** that the stored value is XMSG's incarnation number; the error texts fit.

The XFOPN result is stored at 113572 by `STA I 131` through the pointer word 113723 = 110561; the receive loop
loads its port at 114002 by `LDA I 157` through the pointer word 114161 = 110561. So the named port and the port
it listens on are the same.

### The XMSG start-up chain (M, from 113554B)

Function code in T, names from `SINTRAN/XMSG/xmsg-constants.json`. On a failure it loads an error number into A and
jumps to 113717B. The numbers match the order of its error texts:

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
option bits). The letter it sends is in the image at 110607-110615 (READ, big-endian words):

| Word | Value | Meaning |
|---|---|---|
| 110607 | 000102B = 66 | `XSNAM` - "give name to this port" (XROUT service code, `xmsg-constants.json`) |
| 110610 | 000010B = 8 | length (of what exactly: not checked) |
| 110611 | `FF 07` | the same `FF` + length 7 that precedes the name in the captured CONNECT letter |
| 110612-110615 | `*TADADM'` | the name, 7 characters, `'` end mark |

So the chain is: XFPRV, XFOPN, XFP2M, XFGET, XFWRI this XSNAM letter, XFSND to XROUT,
wait for XROUT's answer (XFRRH), check it, XFREL. That is how the port gets the name `*TADADM`.

## 3b. Where the other monitor calls sit (READ, M image)

All 11 MON 200B sites: the nine of the start-up chain above (113557-113703), one at 113344
and one at 113752 (T = 0, XFDUM). The rest: 122B/123B/124B (reserve, release, force reserve)
and 100B (start RT program) between 113213 and 113260, 105B (stop RT program) at 113334, 64B
(warning message) at 114517, 104B (suspend) at 114747, 152B (get RT name) at 116047.

## 4. Texts that say what it does (READ)

- "TADADM requires version L of SINTRAN or a later version." (the K build says version K) / "Sintran link addr..." /
  "Please consult your Sintran listing."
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

These are fragments, not the program's code.

## 4a. The second entry: how SINTRAN gives TADADM its addresses (K)

Word 0x9001 (110001B) is `JMP I *0x9003`, and 0x9003 holds 0x95E2 (READ). That code links TADADM to
SINTRAN; its own messages say so: "Sintran link addresses corrupted in array SINADD", "Please consult your Sintran
listing", "TADADM requires version K of SINTRAN or a later version", "TADADM has not been started".
It is entered with a pointer to SINTRAN's **SINADD** array in T. Word 0 goes to 0x910C, and words 2..10 to
0x9108, 0x9109, 0x910D, 0x910E, 0x910F, 0x9110, 0x9111, 0x910A, 0x910B (pointer table 0x9650). Words 2..7 must
be non-zero, else the SINADD message. In the M build entry 110001 jumps to 112733B, in K to 112742B (0x95E2).

**Who calls it (READ, K images):** common code routine 015770 (0x1BF8), reached from S3COM 115141 (0x9A61), the routine
behind the commands TADADM, START-TADADM and STOP-TADADM (error texts "TADADM IS NOT INCLUDED IN
THIS SYSTEM", "NO MORE XT-BLOCKS (TASK BLOCKS) AVAILABLE", "TADADM ALREADY IN USE", "TADADM NOT
LOADED"). It reserves resource 0x093C (MON 122B). When its X argument is 1 it does MON 44B GetUserEntry (RUSER)
into a buffer at 0xB24A and puts **word 9 of the user entry, the password word** (bytes 18-19,
`SINTRAN/Filesystem/on-disk-format/user-entry.md`) in 0x1BEB = SINADD word 0. Then it enters segment 36B
(S3TAD, TADADM at 110000) and calls 110001 with T = 0x1BEB. The call is `JPL I` through a pointer word
(0x1C1A in the common code), so a search for direct references does not find it.

The S3COM routine has three entries, 0x9A5C `SAA 1`, 0x9A5E `SAA 2` and 0x9A60 `SAA 3`, all going to 0x9A61. S3COM's
command table (4 words per entry: name pointer, 0, routine, flags) from 0x4D94 gives:

| Command | Routine | A | Flags |
|---|---|---|---|
| TADADM | 0x9A60 | 3 | 0 |
| START-TADADM | 0x9A5C | 1 | 2 (only user SYSTEM) |
| STOP-TADADM | 0x9A5E | 2 | 2 (only user SYSTEM) |
| SET-REMOTE-MODE | 0x9A83 (`SAA 1`, then MON 316B SetRemoteAccess) | 1 | |

MEASURED on SINTRAN K: on START-TADADM from SYSTEM's terminal the MON 44B call was reached with A = 0xB24A, X = 0xB305,
L = 0x9A6F, T = 1, and 0xB305 held the name `SYSTEM'`. From another user the command answers `PROTECTED COMMAND` and the
call is not reached. So **SINADD word 0, the value a full connect request must carry as 7PASS, is the password word of
user SYSTEM**; 0 when SYSTEM has no password. A `CONNECT-TO` from the same machine does not use entry 110001. Who writes the
name at 0xB305 is not read.

The whole array as TADADM held it on a SINTRAN VSX/500 K (MEASURED: `@LOOK-AT SEGMENT 36`, where `110000/` = 125002 is
TADADM's first word), with the K03 symbol where one value has one obvious name. That this K is the same build as the K03
symbol table is NOT VALIDATED:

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
| 9 | 110412 (0x910A) | 000001 | (a count or flag, not an address - a guess) |
| 10 | 110413 (0x910B) | 004010 | CURPR or 9FSSG |

So SINADD is a list of SINTRAN entry points and variables TADADM needs. Words 5..8 are passed to
StartLevel10Routine (section 5b). **OPEN:** their names.

## 5. What `@TAD` shows, and where telnet goes (MEASURED, SINTRAN M with TCP/IP)

- `@TAD` lists TADs 768-777; 768 is held by `FTP-Server-C07`, the rest `Discon`.
- A telnet login is on terminal 1029. That is an MTAD terminal, not a TAD: `*DUMP-DATAFIELD 2005,I,` in
  `@SINTRAN-SERVICE-PROGRAM` prints the MTAD layout (`MTDFLI`, `MTRTP`, `MTDFTYP` 11B, `MTFLAG`,
  `MTMID`), while `*DUMP-DATAFIELD 1400,I,` (TAD 768) prints the TAD layout (`TADTYP` 377B, `NOBUFF` 3,
  `FBSIZ` 410B, `PORTNO` 5, `BUFFID`) - the same field names as in section 3a. So telnet does not go through TADADM. See
  `SINTRAN/Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md`.

## 5a. How TADADM and SINTRAN's TAD driver split the work (READ, version J NPL source)

From `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/20-COS-TAD-POF-CODE.NPL` lines 1125-1206 (version J,
1985; not compared with M):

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

The resident part is `06-COS-TAD-RES-CODE.NPL` (766 lines, "TAD RESIDENT PART": per-TAD stacks in
physical memory, `TSBANK`/`TSSIZE`/`TSTADD`).

Version L has the same driver with the same entry points: `SINTRAN/NPL-SOURCE/NPL/MP-P2-TAD.NPL`
(`@DEV (S-S-L)MP-P2-TAD:NPL`, 988 lines, with addresses), comment at line 307, `INIBDR` at
075130B and `INISND` at 075220B (lines 382, 398); L adds `TDRINP` to the entry list (line 363).

On the wire (`SINTRAN/TAD/TAD-Message-Formats.md` around
lines 1379-1406 and 1582): `CONNECT-TO` sends an XROUT letter addressed to `*TADADM` with the
target system name (`*TADADM` `00` `FE 04` `"D102"`); list-systems is also a `*TADADM` letter. The frames of a connect
are CONNECT, ACCEPT, SESSION-SETUP (`06 00 1B 00 1C 01 00 FF 00`) and PORT-ASSIGN, whose `00 0B 02 03 XX` element carries
the TAD index (terminal = 768 + XX).

## 5a2. The connect request and the answers (READ in the K build)

Two messages come in, one after the other:

- **The letter.** XROUT forwards the letter to the named port, header included (DOC: `ND-60.164.3 EN COSMOS
  Programmer Guide`, appendix B section 3.4). The layout (appendix B section 2): byte 0 serial number, byte 1 service
  number (XSLET = 65 = 0x41), bytes 2-3 length of the rest in bytes, then parameter blocks `type, length, data` on even
  boundaries (strings have negative type). A captured one (`SINTRAN/Devices/HDLC/HDLC-ALL.md`, "Line 16"):
  `00 41 0014 | FF 07 "*TADADM" 00 | FE 04 "D102" | 04 02 0001` = serial 0, XSLET, length 20,
  port name, system name, "local area only" = 1. This is the message of type 2 that is answered with the TAD counts.
- **The request.** The caller's port then sends the **connect request, 7CORQ**, as a direct message. This is the one
  TADADM reads with XFREA.

Reading it (K, 114126-114133): `SAT 6` (XFREA), `LDA I 65` -> word 110612 (byte count), `COPY SA DD` (D = count),
`LDA 76` -> word 114227 = 111671 (A = buffer), `COPY 0 DX` (X = displacement 0), then `JPL I 56` ->
113372 = a bare `MON 200` (register use: `SINTRAN/XMSG/DOC/XMSG-API.md`). 114136-114137 sets B to the same
buffer. So word B+1 is message bytes 2-3, B+5 high byte is byte 10, B+7 is bytes 14-15, B+11B is bytes 18-19.

The element names are SINTRAN's own symbols (`SINTRAN/NPL-SOURCE/SYMBOLS/K03/FILSYS-SYMBOLS.SYMB.TXT`): `7CORQ=000006`,
`7CORS=000007`, `7LUN=000013` (0x0B), `7PASS=000021` (0x11), `7KEYI=000033` (0x1B), `7BADT=000034` (0x1C), `7OPSV=000037` (0x1F),
`7REJE=000376` (0xFE). TADADM's own block at 0x95BA has the same layout:
`0000 0000 | 06 00 | 1B 00 | 1C 01 .. | 00 | 0B 02 .. .. | 11 02 .. .. | FF 00`.

| Message word | Content | What TADADM does with it |
|---|---|---|
| B+0 | first 2 bytes | not tested; meaning **OPEN** |
| B+1 | length of the element chain in bytes | 22B (18) = full form, anything else = short form |
| B+2 | `06 00` = 7CORQ | compared with word 0x95BC; different -> "not a 7CORQ", below |
| B+5, high byte | the 7BADT value | saved in 0x95C5: the terminal type wanted |
| B+7 | the 7LUN value | full form only: the TAD number asked for, minus 768 = index 0..95 |
| B+11B | the 7PASS value | full form only: must equal the word at 0x910C (section 4a) |

- **Short form** (9 bytes of elements, `06 00 1B 00 1C 01 00 FF 00`): FindFreeTadOfType hands out any free TAD whose type
  fits the 7BADT value. This is what the real CONNECT-TO sends (MEASURED on SINTRAN III L on the nd100x emulator).
- **Full form** (18 bytes: 7CORQ, 7KEYI, 7BADT with one byte, a fill byte, 7LUN with two bytes, 7PASS with two bytes,
  FF 00): the caller asks for ONE PARTICULAR TAD and gets it only if 7PASS is right and the TAD can be taken.

**OPEN:** the meaning of 7KEYI.

### Answers

The answer is a **7CORS** (0x07, connect response):

- **Granted**, block at 0x95C7: `00 18 | 00 | 07 05 system port ...`, then `1F 03 ...` (7OPSV); the length word 0x18 = 24 is
  the 24-byte answer. The 28 bytes written are a 4-byte head `00 00 00 18` and those 24 bytes (MEASURED, as above).
- **Refused**, block at 0x95D5: length word 4, then `00 | 07 01 code`. The code goes into the low byte of word 0x95D7.

| Code | Meaning |
|---|---|
| 2 | short form: no free TAD of the wanted type (from the plain return at 0x989E, on the usual ND rule that plain return = no) |
| 3 | the TAD was filled in and its level-10 routine started, but its `PORTNO` read back as 0 (0x9924 -> 0x994B). What clears it: NOT VALIDATED |
| 4 | full form: the TAD number is outside 768..863, or there is no TAD in table 0x9115 at that index |
| 5 | full form: the asked-for TAD is in use, and the check at 0x99BB refuses (below) |
| 6 | full form: wrong 7PASS value |

**Code 5 in detail (READ, K).** For a TAD in use the connect code calls SendHeaderToTadPeer (0x9A70) at 0x98B3; its middle
exit (0x98B5) jumps to 0x98CD, which writes 5. The check 0x99BB works like this: helper 0x9070 gives B = word **12B** of the
TAD datafield (`LDX 0xa,B`; with bit 11 of word 3 set, the physical word at offset (word -3)+1). Field -10B of that
partner datafield is read; 0 -> pass. Otherwise field 5 (bit 11 set) or 50B (clear) of the TAD's OWN datafield is read,
`AND 377B`, and the check passes if it is 3 or more (`SKP IF DA GRE ST` with T = 3). Plain return = refuse = code 5. The M table names these
12B `DFOPP`, -10B `BRKTAB`, 5 `OSVTPN` (partner's SINTRAN version and TAD protocol number); for K the names are NOT VALIDATED.

SendHeaderToTadPeer has three exits (a single reading, NOT VALIDATED): plain return when one of its XMSG calls fails (T = 2, 8,
5, or the XFSND with an error other than -0x13/-0x19); one skip when 0x99BB refuses or the XFSND succeeds; two skips when
the XFSND fails with exactly -0x13 (-19) or -0x19 (-25), and then the TAD is started for the new caller. That would mean: a TAD whose
owner still answers is refused with 5, a TAD whose owner is gone is taken over.

**A direct message that is not a 7CORQ** (B+2 differs from `06 00`, test at 0x9863) is answered from a
third block at 0x95D9 (words `0004 00FE 0100 0041 0008 0102 0000 0202 0000 F800`), with the low byte of
the received first word copied into it. FE is the value of 7REJE. If XFWRI takes A = buffer and D = byte count here, the 8 bytes sent
are `0000 0004 00FE 01xx` (xx = low byte of the received first word) - NOT VALIDATED.

**Granted path (0x990A, a single reading, NOT VALIDATED):** datafield -2 (double) <- *0x918B, -3 <- *0x918D, +0xB <- 0 then X, -0x0A bit 13
cleared, -0x25 <- 0; then StartLevel10Routine(*0x910E), -3 read again (0 -> code 3), then an XMSG call
with T = 0x17 and the accept reply.

A breakpoint on a virtual address in TADADM also stops other programs that use the same address, so it cannot single
out TADADM by itself.

## 5b. The routines of the K build (hex word addresses)

The names are not ND's; each one says what the code does.

| Address | Name | What it does |
|---|---|---|
| 0x9006 / 0x901F | ReadSintranWord / WriteSintranWord | datafield field at the offset in the word after the call, datafield in B; with bit 11 of word B+3 set from physical memory (LDATX/STATX) at page (word -4) SHR 6, offset (word -3) + field offset |
| 0x903B / 0x9054 | ReadSintranDouble / WriteSintranDouble | same, double word (LDDTX/STDTX) |
| 0x9070 | GetPartnerDatafield | B = word 12B of the datafield in B, X = the old B |
| 0x9088 / 0x90A0 | PcrEnterSaved / PcrLeaveRestore | around every XMSG call: page control register 0x4B8E/0x4C8E (purpose NOT VALIDATED) |
| 0x90B3 | StartLevel10Routine | IRW into level-10 registers + MST: runs a TAD driver routine on level 10 |
| 0x96EC | AbortTadadm | MON 105 on itself |
| 0x96FA | XmsgCall | MON 200, error return first |
| 0x970C, 0x9721, 0x9728, 0x972C, 0x9738, 0x9747 | PrintText, PrintNewline, PrintChar, DigitToChar, PrintOctal, PrintDecimal | console output (MON 2) |
| 0x9782 | TadadmStart | entry: XFPRV, XFOPN, name the port, loop |
| 0x9816 | main loop | branch on the message type (section 0) |
| 0x9985 | FindFreeTadOfType | round-robin over 96 TADs: TADTYP equal to the wanted type (or 0xFF, any) and PORTNO 0 |
| 0x99BB | TadNeedsService | the check behind code 5 |
| 0x99D9 | ServiceNextTadOrHold | idle loop; HOLD when nothing to do |
| 0x9A11 | CheckTadPeersAlive | XFM2P on each busy TAD's remote magic number; XEIMA -> close the TAD |
| 0x9A70 | SendHeaderToTadPeer | XFGET, XFSCM, XFWHD, XFSND (secure) to the TAD's remote magic number |
| 0x9AB6 | ReleaseMessage | XFREL |
| 0x9ABE | ShutdownAllTadsAndAbort | frees every TAD, prints the busy ones, aborts |
| 0x9E1A | XroutRequest | XFGET, XFWRI 10 bytes, XFSND to XROUT, XFRCV wait |

## 6. What is not known

- The meaning of 7KEYI, of the first two bytes of the connect request, and of datafield field -45B.
- The layout of the 12-byte answer with the TAD counts.
- The names of SINADD words 5..8, and of the fields the code-5 check reads, for version K.
- What the value 125001B in the `:BPUN` header is for.
- Whether the M build checks and answers a connect request exactly as K does; only the length test, the TAD number and the
  set-up block were read in M.

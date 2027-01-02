# The TAD driver of SINTRAN III version J: what the NPL source says about the protocol

What the listing of SINTRAN III version J in `SINTRAN/NPL-SOURCE-2` (built 8 October 1985, CPU N102.2921) says about TAD and XMSG, compared with
captures from version L machines. The source has the complete TAD driver of the kernel. It does **not** have TADADM, the program that answers
a connect and gives out the session port (segment `SG36`, `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/04-SIN4-GEN.NPL:460`), nor the file server.

The meaning of each message, as it is known today, is in [TAD-Message-Formats.md](../../TAD/TAD-Message-Formats.md) and
[protocols/tad-wire.json](protocols/tad-wire.json). This page has the source lines behind it.

How sure: **PROVEN** = the NPL code, or a capture, says it. **STRONG** = holds for J, and the same names and values are in the symbol tables of
later versions. **INFERRED**, **UNKNOWN**. What is proven for J need not hold for L.

| Abbrev | File |
|---|---|
| RES | `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/06-COS-TAD-RES-CODE.NPL` (766 lines) |
| POF | `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/20-COS-TAD-POF-CODE.NPL` (2216 lines) |
| SYSTABS | `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/10-XMSG-SYSTABS.NPL` (56 lines) |
| SINA | `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/12-EX-MRES-SINA.NPL` |
| DEBUG24 | `SINTRAN/NPL-SOURCE-2/NPL-CLEAN/24-SYMBOLIC-DEBUGGER.NPL` |
| SYM-J | `SINTRAN/NPL-SOURCE/SYMBOLS/J/SYMBOL-1-LIST.SYMB.TXT` |
| SYM-K03 | `SINTRAN/NPL-SOURCE/SYMBOLS/K03/SYMBOL-1-LIST.SYMB.TXT` |
| BOUT | `SINTRAN/NPL-SOURCE-2/BOUT-6.SYMB` (per-build symbol dump, from line 2079) |
| L03SYM | `SINTRAN/XMSG/DOC/COSMOS-RE/xmsg-kernel-l03-symbols-decoded.txt` |

Addresses given as `BOUT: NAME = octal` are of this J build.

---

## 2. Five things a program on the other end must know

### C1. A message that is not understood is answered with REJE

**PROVEN (J).** The driver answers a control message it does not understand, and an illegal high-priority message, with
`[0xFE][0x01][the rejected type]`:

- POF:1596-1597 (`REJECT`): `A:=7REJE; CALL STORBYT; A:=1; CALL STORBYT` then `DFOPP.CURMES/\377; CALL STORBYT`. BOUT: `REJEC = 143105`.
- POF:1412 (`ESCDIS`): an unknown high-priority head is converted to a reject: `A:=X SHZ -10=:CURMES; GO FAR SRJE`.
- POF:1317 (`BDRINP` dispatch): unknown control message → `CALL REJECT`.
- SNDREJ (POF:834-875, BOUT: `SNDRE = 140162`) additionally appends an RFI when the rejected message was data.
- On the receiving side, a rejected input surfaces as error `TER01` (see section 8).

A program that stays silent instead leaves the other side waiting until its time-out. The constant is in the symbol tables of J, K03, L07
and M06; REJE has not been captured from an L machine. **STRONG** for L.

The J driver takes only BDAT, TMOD, TTYP, DESC and DUMM at normal priority. Clients of version L also send `OPSV`, which L machines accept,
so the list of J is not the list of L.

### C3. ISIZE goes over the link as ISRQ and ISRS

**PROVEN (J).** When a program on the side of the TAD calls ISIZE (MON 66) or IBRSIZ (MON 313) and the local input buffer is empty, SINTRAN
sends `7ISRQ` (no data) to the other side and stops the program until `7ISRS` comes, with two bytes of data, high byte first: RES:644-708
(`BISIZ`/`OISIZ`, sent at RES:678), the answer read at POF:1251-1256. Bit 15 of the remembered response tells the two callers apart
(RES:693 `7ISRS BONE 17`). It takes a program to set this off, not a login; it has not been captured. **STRONG** for L.

### C4. Escape while escape is off is answered with EDRS

**PROVEN (J).** POF:1385-1407 (`ESCDIS`): escape on, the escape is carried out and answered with `ESRS`; escape off (DFLAG bit 5IESC), the
answer is `7EDRS` (`0x29`, "ESCAPE RESPONSE ESCAPE DISABLED", POF:1161).

### C5. A buffer of the wrong size is thrown away without a word

**PROVEN (J).** `CHSIZE` (POF:1557-1570, BOUT: `CHSIZ = 143052`) compares every received buffer with `FBSIZ` of the datafield and releases it
without an answer if they differ. `CHPART` (POF:1535-1546) does the same with a buffer from another port than that of the partner. How the
size of a frame on HDLC becomes the size of a buffer is not known.

---

## 3. What source and captures agree on

| # | Fact | Source | Confidence |
|---|---|---|---|
| 1 | A message is `[opcode][count][data]`, with at most 255 bytes of data | type in the high byte, count in the low (POF:77 `A SHZ 10; CALL WRMHEAD`, WRMHEAD POF:32-51, BOUT `WRMHE=135500`); `UPDMBC` fails at `>= 400B` = 256 (POF:191-206) | PROVEN |
| 2 | Messages start on a word; a single 0x00 is a pad | CREMES pads odd to even (POF:75, WRMHEAD POF:42-46 "ODD START, CREATE PAD BYTE"); GETMES skips a zero type byte (POF:168-176) | PROVEN |
| 3 | Count 0xFF does not mean "more follows" | BYTPUT returns error 3 "MESSAGE FULL" at 255 and the caller opens the next BDAT in the same buffer (POF:236-252, BM8OUT POF:453-458) | PROVEN |
| 4 | A session takes messages only from its partner's port | `CHPART` releases everything that is not from `DFOPP.RPORT`, POF:1535-1546 | PROVEN |
| 5 | RESE is answered by RECO, and the sender waits for it | after 7RESE the driver sets `7RECO=:DFOPP.RSPNUM` and sleeps until the RESET-CONF comes (RES:435-444; POF:1345-1348) | PROVEN |
| 7 | TMOD carries a byte of flags | `BDTMOD` POF:1054-1080 and `CTMOD` RES:569-589, section 5.3 | PROVEN |
| 8 | TTYP carries one 16-bit word, high byte first | `BDTTYP` POF:1088-1096; `BSTTY` sends `DFOPP.CTTYP` (RES:527-540) | PROVEN |
| 9 | CESC: 0 = escape off, 1 = on | `BCESC` RES:600-601: `IF DFOPP.DFLAG BIT 5IESC THEN A:=0 ELSE A:=1` | PROVEN |
| 10 | DESC carries the escape character | `BSDAE` RES:620-621 sends `CESCP/\377`; `BDDESC` POF:1104-1110 stores it | PROVEN |
| 11 | A DUMM of any length is skipped by its count | `CLIDAT`/`CLODAT` (POF:700-758) turn waiting data messages into 7DUMM and keep their counts; `BDDUMM` skips them (POF:1118-1122) | PROVEN |
| 12 | ESCA is answered by ESRS | ESCDIS POF:1385-1400, head `ERESP:=(7ESRS\0,...)` POF:1160 | PROVEN |
| 13 | ESCA, DCON and others come as separate high-priority frames | messages of type `XMTHI` (=3) are handled at once, by comparing the whole 6-byte head: EBUFF/CESCR/RESCF/ISZRS/ERRSP/NWREM/TREPS/BDESC/RLOCA/BDDIS (POF:1241-1292) | PROVEN |
| 14 | An XMSG error becomes a SINTRAN error number on base 41000B | `CNVERR` POF:625-627: `A-\/XKXXX`; XKXXX = 041000 in SYM-J and SYM-K03. So XENSE (-34) becomes 41042B | PROVEN |
| 15 | XMSG gives frames to the HDLC driver by a chain of DCBs | `ZXS12`/`ZXS13` chain the DCB to the HDLC datafield and start level 12 or 13 with interrupts off, SINA:7-17. BOUT: `ZXS12 = 072711`; L03 has the pair at 132760/132761 (L03SYM:1830-1831) | PROVEN (J), STRONG (L) |

---

## 4. Messages that are easily read wrong

### 4.1 `7BMMX` (0x04): break strategy and break maximum

`BDBREA`, "ROUTINE TO SEND BREAK-MESSAGE", sends [strategy byte][BRKMAX word], and for strategy 7 a table of 16 bytes (POF:933-960; BOUT:
BDBRE = 140523). It says which characters break the input, and how many may gather before a break. It is not the size of a block. The captures
have only the short form `00 04 03 s hi lo`.

### 4.2 `7SYCN` (0x13): system control

`CTOBAD` (RES:460-505) sends it when the control code of the output IOSET is 23: one word of data, sent at once only for the values 1, 13B
and 17B. Its twin `7USCN` (0x14), "USER CONTROLL", goes with code 24 and waits for `7ERRS`. 7SYCN = 000023, 7USCN = 000024. In an L login the
values 0x0002, 0x0003, 0x0006 and 0x000A were captured; the program that writes them is not in this source.

### 4.3 `7RECO` (0x17): confirms a reset

`RESCF ... % RESET-CONF MESSAGE` (POF:1152); an incoming RECO is the awaited answer to RESE (POF:1345-1348; RES:444).

### 4.4 `7CESC` (0x0E): escape on or off

1 = on, 0 = off (BCESC RES:596-610). Which character is the escape is told by `7DESC` (0x0F). In a login the value goes from 0 to 1: the host
turns escape off while name and password are typed.

### 4.5 The echo and break tables have 16 bytes

`CBRECTA` copies 8 words (`FOR X:=0 TO 7`, then `TDBTPT+20=:TDBTPT`, where 20 is octal = 16), POF:885-896. ECKM with strategy 7 takes 21B = 17
bytes (1 + 16, POF:908), BMMX 23B = 19 bytes (1 + 2 + 16, POF:938). That the table has one bit for each of 128 characters is **INFERRED** from
its size.

### 4.6 The 0x00 in front of ECKM and BMMX

It is a pad. `CRHEOD`, "MESSAGE HEADER IS CREATED ON ODD BYTE" (POF:116-146; used at POF:917 and POF:947), puts one 0x00 on an even boundary
(POF:140), so that the two bytes of the header end on a word and the words of data behind it begin on one. **PROVEN** for ECKM and BMMX;
**STRONG** for 0x07 and 0x0B in the port-assign, which look the same but come from TADADM.

### 4.7 The 20 remote-file segments are on the asking machine

`PT3FUSER` (DEBUG24:1354-1374) gives one data segment to each background program that uses a remote file. RT programs go through the single
program RTRFA (segment "5RRUS", semaphore 1730, DEBUG24:1378-1391). The number is the generation variable NRFSG (DEBUG24:1334; BOUT:
NRFSG = 055571), 20 in this build; the table is RFSTB (055572). When none is free and none can be taken from a passive program, the caller gets ER188
(DEBUG24:1362-1372). Each segment has 4 pages (`04-SIN4-GEN.NPL:3138-3160`). This is another limit than the 30 connections of the file server.

---

## 5. Opcodes, flags and constants

### 5.1 Messages that were not seen in captures

The values are the same in SYM-J and SYM-K03:

| ND name | Octal | Hex | Role (from executable J source) | Source cite |
|---|---|---|---|---|
| 7USCN | 000024 | 0x14 | user-control word; sender then awaits 7ERRS | RES:482-492 |
| 7ISRQ | 000042 | 0x22 | ISIZE request (empty I-field) | RES:678 |
| 7ISRS | 000043 | 0x23 | ISIZE response, 2 data bytes big-endian | POF:1154, 1249-1256 |
| 7NOWT | 000044 | 0x24 | nowait status (1 status byte) | NWSTA POF:968-988 |
| 7TNOW | 000045 | 0x25 | nowait status, variant selected when entry A≠0 | NWSTA POF:973 |
| 7NWRE | 000046 | 0x26 | nowait restart (high-priority; receiver bounces it back and restarts the user) | POF:1153, 1273-1277 |
| 7RLOC | 000047 | 0x27 | "REMOTE LOCAL (RUBOUT NORD-NET)" — local-character/rubout signal, handled like ESCA | POF:1149, 1385-1394 |
| 7EDRS | 000051 | 0x29 | escape response when escape is disabled | POF:1161, 1401-1407 |
| 7TREP | 000052 | 0x2A | terminal report status; 2 data bytes; bit 2 = buffer overrun, bit 3 = parity error, bit 4 = framing error | POF:1156, 1278-1290 |
| 7CPCO | 000372 | 0xFA | completion code, 4 data bytes (two words) | SNDCP POF:998-1011 |
| 7ERRS | 000373 | 0xFB | error response, 2 data bytes; answer to USCN | POF:1155, 1357-1364 |
| 7REJE | 000376 | 0xFE | reject; 1 data byte = the rejected message type | POF:1596-1597 |

### 5.2 Names taken from the value only

**INFERRED**: the symbol with this value exists, and nothing in this source uses it. The names that begin with 7 belong to several groups with
overlapping small values.

| Byte | Symbol | Value | Note |
|---|---|---|---|
| 0xFD | `7POLL` | 000375 | seen in captures; not used in this source |
| 0x06 | `7CORQ` | 000006 | in the client's set-up chain |
| 0x07 | `7CORS` | 000007 | the port-assign "0x07 05 …" block |
| 0x05 | `7CONF` | 000005 | unobserved; sits between them |
| 0x1B | `7KEYI` | 000033 | client setup chain; meaning unknown |
| 0x1C | `7BADT` | 000034 | client setup chain; meaning unknown |
| 0x10 / 0x11 | `7USID` / `7PASS` | 000020 / 000021 | user-id / password messages, presumably TADADM login forwarding; never captured |
| 0x19 / 0x1A | `7STRQ` / `7STRS` | 000031 / 000032 | status request/response pair; never observed |

The same pad and place in the chain speak for 7CORQ and 7CORS, "connect request" and "connect response".

### 5.3 The flags of TMOD

`BDTMOD` (POF:1059-1077) and `CTMOD` (RES:574-581), the same in both directions:

| Bit | Mask | Meaning |
|---|---|---|
| 0 | 0x01 | capital letters only (5CAPITAL) |
| 1 | 0x02 | delay after CR (5CRDLY) |
| 2 | 0x04 | stop on full page (SCREEN) |
| 3 | 0x08 | log out when the carrier is lost (5LBLOG) |
| 4-7 | | not read |

The `0x08` that clients send is thus "log me out if the carrier is lost". PROVEN for J, STRONG for L.

### 5.4 Errors

| Name | Octal | Decimal | Meaning | Source |
|---|---|---|---|---|
| TER00 | 000314 | 204 | input done while delayed escape action pending | IEDCHK RES:350 |
| TER01 | 000315 | 205 | message rejected (sent with/after SNDREJ) | RES:667, POF:420 |
| TER02 | 000316 | 206 | TAD not connected (PORTNO=0) | POF:404, 497, 561 |
| XKXXX | 041000 | 16896 | base OR-ed onto negated XMSG error codes by CNVERR | POF:625-627 |

Statuses inside the driver: CREMES, BYTPUT and WORDPUT return 1 = no output buffer, 2 = buffer full, 3 = message full (255). GETMES returns 1 =
no input buffer, 2 = buffer empty, 3 = message longer than the buffer (which leads to SNDREJ). BYTGET returns 0 = message empty.

---

## 6. Layouts

### 6.1 A buffer

Every buffer begins with 4 bytes that hold 0 and the number of bytes used (`SETSIZE`, POF:1520-1528; `BUDIS = 000004`). Whether they
correspond to anything on the link is **UNKNOWN**.

### 6.2 High-priority messages

A message with a single opcode goes as type XMTHI (=3), and the receiver compares the 6-byte head with ready-made constants
(POF:1145-1161, 1245-1249) of the form `(op\count, 0, 2)`. ISRS, ERRS and TREP have their 16-bit value in bytes 6-7, high byte first
(POF:1251-1256).

### 6.3 The XT block (one for each task that uses XMSG)

J (SYSTABS:25-51) and the L03 kernel (L03SYM), offsets in octal:

```text
Off   J field  J comment                                   L03 field   Delta
---   -------  ------------------------------------------  ----------  -----
0     XTCHN    chain for free/waiting for resources        XTCHN       same
1     XTSTA    status word                                 XTSTA       same
2     XTRTA    RT-address or 0 if driver                   XTRTA       same
3     XTPRT    port chain header (first in queue)          XTPRT       same
4     XTMEM    number of bytes of memory in use            XTMEM       same
5     XTMMX    max amount of memory allowed                XTRSE       CHANGED
6     XTCMS    task current message                        XTCMS       same
7     XTSTS    bit 17: paging status; 0-4: interrupt lvl   XTSTS       same
10-17 XTPRG..XTBRG register save area                      same        same
20    XTAPR    saved ACTPRI while on level 1 (YSTL1)       XTAPR       same
21    XTTAP    ACTPRI for transfer windows                 XTTAP/XTTDF same
22    XTUBF    user buffer address                         XTUBF       same
23    XTSBK    system buffer bank; BIT 15 => user->sys     XTSBK/XTSAD same
24    XTSBF    system buffer address                       XTSBF       same
25    XTCNT    transfer count in bytes                     XTCNT       same
26    XTTCN    dynamic counter used by XTRAN               XTTCN       same
27    XTHOM    return address from XTRAN (also XDHAN)      XTHOM       same
30    XTASG    actual segments 1 and 2                     XTASG/XTDAR same
31    XTRSG    re-entrant segment                          XTUSG       RENAMED
32-35 XTBM0..3 bit map                                     XTACH/XTAMS/XTUAC/XTUMS  CHANGED
—     —        —                                           XTMMH/XTMMX/XTMML @36-37 MOVED (memory allowance triple)
—     —        —                                           XTFUN/XTCON/XTDLR/XTDSR/XTDBR/XTFRE/XTUSE/XTMAX/XTLIM  NEW in L
```

**The layout changed between J and L**: the block grew, and the memory allowance moved from offset 5 to 36-37. The J offsets 5, 31 and 32-35
do not fit an L kernel; 0-4 and 6-30 are the same.

---

## 9. How the TAD driver runs (`BDRINP`, POF:1216-1513)

1. **Connect**, driven by TADADM: `INIBDR` opens an XMSG port (XFOPN), reserves NOBUFF buffers of FBSIZ bytes (XFGET + XDINF) and makes the pool.
   `INISND` sends a DUMM to `PARTNER`, makes `BDRINP` the routine to be woken (XFWDF) and clears the line-dead bit. POF:1183-1206. So a DUMM
   on its own comes early in the set-up, as in the captures.
2. **Receive**: read the port status (`XFPST` with XFWAK). High-priority messages are served at once; others when the current input buffer
   has been used up (POF:1231-1243, 1295).
3. **Waiting for an answer**: a datafield remembers one awaited answer (RSPNUM: 7CERS, 7RECO, 7ISRS with or without bit 15, 7ERRS). When it
   comes, the program goes on. A data message does not wake a program that waits for an answer (POF:1330-1372). Bit 15 is local and not sent.
4. **Escape**: POF:1385-1407, 1421-1427; see C4.
5. **Disconnect**: DCON leads to `STOTAD`, then log-out or restart as 5TLREP says, then `BDDSCN` releases the buffer (XFREL), clears the
   datafields and calls XFDCT. POF:1409-1410, 1438-1484.
6. **Send**: output gathers in the current buffer. `SNDBUF` sends it if it is not empty (REMSIZ not equal to FBSIZ-4) by way of STDEV,
   `BDROUT`, XFSCM and XFSND, and takes a new one from the pool. POF:765-773, 1492-1502.

---

## 10. Buffers

- Each pair of TAD datafields has NOBUFF buffers of FBSIZ bytes, chained through the buffers themselves (POOLLI, PUTPOOL/GETPOOL
  POF:641-676). When the pool is empty an input buffer can become an output buffer (`MOVITO` POF:684-690), so a reject or an RFI can still
  go out.
- Comments in J for fields that L also has (SYSTABS:26-44): XTMEM = bytes of memory in use, XTMMX = the most allowed, XTUBF = user buffer
  address, XTSBK/XTSBF = bank and address of the system buffer, **bit 15 of XTSBK = from user to system**, XTCNT = bytes to transfer, XTTCN =
  counter used by XTRAN.

---

## 11. Who builds which message (J)

| Message | Builder | Layout after `[op][count]` | Notes |
|---|---|---|---|
| Bdat 0x01 | BDPUT/BM8OUT | stream of bytes, ≤255 per message | new message opened transparently at 255 |
| Rfi 0x02 | SNDRFI | empty | sent when input buffer empty; at most one outstanding (5RQI bit); driver retries via 5WRQI when out of buffers |
| Eckm 0x03 | BDECHO (CRHEOD, odd start) | [strategy]; strategy 7 → +16-byte table | table = 8 words copied by CBRECTA |
| Bmmx 0x04 | BDBREA (CRHEOD, odd start) | [strategy][BRKMAX word]; strategy 7 → +16-byte table; strategy clamped to ≤7; table source differs for strategy 11B | **break message** |
| Sycn 0x13 / Uscn 0x14 | CTOBAD | one word | system/user control; USCN awaits ERRS |
| Tmod 0x0C | BTMOD/CTMOD | one flags byte (bits in 5.3) | |
| Ttyp 0x0D | BSTTY | one word (CTTYP) big-endian | |
| Cesc 0x0E | BCESC | one byte 0/1 | |
| Desc 0x0F | BSDAE | one byte = escape char | |
| Isrq 0x22 / Isrs 0x23 | BISIZ/OISIZ | empty / 2-byte count | |
| Nowt 0x24 / Tnow 0x25 | NWSTA (CRHEEV) | one status byte | |
| Cpco 0xFA | SNDCP (CRHEEV) | two words | completion code |
| Reje 0xFE | SNDREJ/REJECT | one byte = rejected type | + RFI when data was rejected |
| high-priority singles | prebuilt heads | (see 6.2) | DUMM/ESCA/RLOC/DCON/CERS/RECO/NWRE + data-bearing ISRS/ERRS/TREP |

---

## 13. XMSG and HDLC

- `ZXS12`/`ZXS13` (SINA:7-17) put the DCB into the chain of the HDLC datafield (`ICHAIN`) and start level 12 or 13 (`ACT12`/`ACT13`) under
  `PIOF`. Which level is input and which output is not said there.
- `5XLEV = 5` (SYSTABS:19): the XMSG driver monitor runs on interrupt level 5 in J. The crash code XXMON of L, "Inconsistency in level 5 monitor
  queues", fits that.

---

## 14. J and L

| | Version J | Version L |
|---|---|---|
| XT block | XTMMX at offset 5; bit map at 32-35 | XTRSE at 5, memory allowance at 36-37, many more fields |
| TAD opcodes | full table, SYM-J | every value in the captures agrees |
| UMOD 0x2B, MOD8 0x2C | not there | in the symbol tables of L07 and M06, not in K03 |
| XMSG functions and options | octal in SYM-J (`XFSND = 000014` = 12 decimal) | the same values in all codes that were compared |
| REJE, ISRQ, EDRS | in use | in the symbol tables of L07 and M06, never captured |

---

## 17. Not known

1. What the two parameters of an accept mean
   ([TAD-ACCEPT-TRAILER-IS-NOT-CONSTANT-2026-08-17.md](TAD-ACCEPT-TRAILER-IS-NOT-CONSTANT-2026-08-17.md)), and how TADADM chooses a session
   port and a logical unit. TADADM is not in this source.
2. What the `01 08` of 0x15 says. FBSIZ = 0x0108 = 264 would fit the name; that is a guess.
3. What the values of SYCN (0x0002, 0x0003, 0x0006, 0x000A) mean.
4. Who sends and who reads 7POLL.
5. Whether L still sends REJE, EDRS and TREP.

The line numbers are those of the files in `NPL-CLEAN`. The same text with octal addresses is in `SINTRAN/NPL-SOURCE-2/NPL/`; the address of each
routine is in `BOUT-6.SYMB`, from line 2079. See also [WHAT-WE-DO-NOT-KNOW.md](WHAT-WE-DO-NOT-KNOW.md).

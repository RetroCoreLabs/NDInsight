# The superkick: how the ND Ethernet II firmware wakes an RT program on the ND-100

The ring in the card's memory through which the 68000 firmware wakes RT programs and XMSG on the
ND-100: how the firmware sets it up and fills it, and how SINTRAN's level-12 driver empties it.
**[V]** = decoded firmware bytes or read NPL source, **[I]** = inferred.

Read from `encos-ser-all-banks-68k.bin` (MC68000, big-endian, base 0x0, 512 KB),
`SINTRAN/NPL-SOURCE/NPL/MP-P2-PIOC-DRIV.NPL` (PDRIV / PISUPER / PIWKF) and
`SINTRAN/NPL-SOURCE/NPL/RP-P2-PIOC.NPL` (PIOCM / PISTA / PIKIC).

**In short:** the code that writes a superkick (0xEAA6) belongs to the message layer. It runs only when
the firmware has a message or a completion to deliver to a port. The start command (0x1B00) does not
call it, and neither does a bare kick from the ND-100.

---

## 1. The firmware side

### 1a. Ring header set-up  [V]

At **0x7C60** the firmware sets up the superkick ring header cells in its own DRAM and stamps
the magic pattern (VERIFIED bytes):

```
7C60: 2079 0001 8a40   move.l ($18a40).L,A0      ; A0 <- pointer to PODIR cell (0x420)
7C66: 43f9 0002 d350   lea    ($2d350).L,A1
7C6C: 2089             move.l A1,(A0)            ; PODIR (0x420) = 0x2D350 (port directory)
7C6E: 2479 0001 8a34   move.l ($18a34).L,A2      ; A2 <- pointer to PATRN cell (0x414)
7C74: 24bc 5555 aaaa   move.l #$5555aaaa,(A2)    ; PATRN (0x414) = 0x5555 / 0xAAAA  <-- MAGIC
```

- `($18a34)`/`($18a40)` are entries of a data pointer-table at file 0x18a34 that lists the four
  header cell addresses **0x414, 0x418, 0x41C, 0x420** as longwords (VERIFIED - the same table
  also appears mirrored at 0x15cf8 and 0x75cf8). These are exactly the four PISUPER header
  slots (section 2). [V]
- Byte-search of the whole 512 KB image: the longword `0x5555AAAA` (superkick magic) appears
  only twice, at file 0x7C76 and its bank-mirror 0x68DC6 - i.e. this single `move.l #$5555aaaa`
  is the ONLY writer of the magic. [V]

So the firmware DOES publish the superkick header (magic 0x5555/0xAAAA at PIOC word 1012B =
68K byte 0x414, port directory at PODIR). PISUPER's pattern gate will therefore pass. [V]

### 1b. The code that writes an entry, 0xEAA6 / 0xEACC  [V]

Entry **0xEAA6** (prologue), body from **0xEACC**. It is passed (in the A6 activation frame)
a port handle and an info longword, looks the port up in the port directory, validates the
ring, then enqueues into the entry array and pulses SCIP:

```
EAEE: 0c6a aaaa 0004   cmpi.w #$aaaa,(4,A2)     ; validate ring magic (LSKPA=0xAAAA)
EAF4: 670a             beq  ...                 ;  mismatch -> moveq #-2 error return
EB38: ...              move.b (10,A0),D0 ...    ; ring-type / lock checks
EB48: 3d68 0012 0022   move.w (18,A0),(34,A6)   ; read head index
EB56: 2430 1816        move.l (22,A0,D1.L),D2   ; entry[idx] (entry array base = +22)
EB5A: 0802 001f        btst  #31,D2             ; entry EMPTY? (bit31 = empty/occupied flag)
EB5E: 664e             bne  ...full...
EB68: 21ae 0018 3816   move.l (24,A6),(22,A0,D3) ; STORE info -> entry
EB7C: 08c5 001f        bset  #31,D5             ; mark entry OCCUPIED
EB80: 2285             move.l D5,(A1)
EB9A..EBA4:            addq/limit head index, write back (18,A0)   ; advance ring head
...
ECEC: 206e 0044        move.l (68,A6),A0
ECF0: 4210             clr.b (A0)                ; (postbox side flag)
ECF2: 267c 00ef 0180   movea.l #$00EF0180,A3
ECF8: 4253             clr.w (A3)                ; ** SCIP mirror 0xEF0180 = 0 -> INT12 **
ED04:                  ...return with D0 status...
```

VERIFIED tail bytes `20 6e 00 44 42 10 26 7c 00 ef 01 80 42 53` = `move.l (68,A6),A0 / clr.b
(A0) / movea.l #$EF0180,A3 / clr.w (A3)`. The immediately preceding `addq.w #1,(4,A1)` and
`addi.w #1,(7,4)` increment postbox counters, exactly like the OPCOM path's
post_and_signal_nd100_scip at 0x1A48 does with 0xEF0080. [V]

So 0xEAA6 writes the ring entry (info, bit 31 = occupied, head index advanced) and then pulses
**SCIP 0xEF0180 -> ND-100 INT12**. Entry 0xEAA6, body 0xEACC. [V]

### 1c. Who calls it  [V]

- Only external control transfer into the 0xEA00-0xED10 block is `0xC2CC: jsr $eaa6`. [V]
- 0xC2CC lives inside a general "enqueue/deliver to ND-100" library function whose entry is
  **0xBFF8**. 0xBFF8 has **ten callers**, all in the message-handler region 0xCDC2, 0xD0A8,
  0xD1EE, 0xD290, 0xD46C, 0xD4B2, 0xDD2C, 0xDD82, 0xDFB0, 0xE006 - the message layer just above
  XMRECEIVER (0xBED8). [V]
- The start handler 0x1B00 has its own jump table at 0x512 (subfunctions 0..5) and signals through
  0xEF0080 (0x1A48), a *different* SCIP cell; none of those handlers calls 0xBFF8 or 0xEAA6. [V]

---

## 2. The ring, from the NPL source

From `MP-P2-PIOC-DRIV.NPL` (PISUPER, lines 37-141). All offsets are **ND-100 WORD** offsets in
the PIOC bank; the 68K sees byte = word*2.

**Fixed header at PIOC word `SUKOF = 1012B` (= 522 dec word = 68K byte 0x414):**

| NPL sym | word off | 68K byte | contents |
|---------|---------|----------|----------|
| PATRN | 0 (double) | 0x414 / 0x416 | magic `HSKPA=52525B (0x5555)` : `LSKPA=125252B (0xAAAA)` |
| RNTOP | 2 | 0x418 | ND100->PIOC ring pointer (byte addr; PISUPER does `SAD ZIN SHR 1` to word) |
| RPTON | 4 | 0x41C | PIOC->ND100 ring pointer (the ring PISUPER dequeues) |
| PODIR | 6 | 0x420 | port directory pointer (firmware wrote 0x2D350 here) |

**Ring descriptor (pointed to by RPTON, word offsets):**

| NPL sym | off | meaning |
|---------|-----|---------|
| RLOCK | 0 | lock |
| RSIZE | 1 | size |
| RHEAD | 2 | tail index (per PISUPER comment) |
| RTAIL | 3 | head index PISUPER reads (`RTAIL@3 LDATX`) |
| RENTR | 4 | start of entry array |

**Entry = 4 words** (PISUPER `SHA ZIN 2` = index*4, `AAA RHSIZ` add header size):

| NPL sym | off | meaning |
|---------|-----|---------|
| DEMPT | 0 | empty/occupied flag: **nonzero = occupied** (`DEMPT@3 LDATX; JAF NINT` = skip if zero). The 68K sets bit31 of the entry longword (1b), so ND-100 sees the first entry word = 0x8000 (nonzero) = occupied. |
| DLEVL | 1 | level. PISUPER: `AAA -5; JAF RTPR` (level != 5 -> **RT wake**), else `AAA -15; JAF KXMS` (level == 5 -> **XMSG kick**). |
| DPROC / DINF0 | 2 | RT: RT-description address to kick (RTPR). XMSG: high word of double info (link index + ring addr). |
| DINF1 | 3 | XMSG: low word of double info. |

**To wake ENNS0's RT read, the firmware must write an entry with:** DEMPT occupied (bit31 set),
DLEVL = an RT level (!= 5), DPROC = the RT-description address of ENNS0; advance RHEAD; then
SCIP 0xEF0180 -> INT12. PISUPER's RTPR path then does `COPY SX DA; JPL I (XRTEN` (line 124-125)
= XRTEN with A = RT description, which schedules ENNS0. [V - the firmware
code in 1b has the same layout: entry array base +22, bit 31 flag, head index +18.]

The way in on the ND-100: level-12 interrupt -> **PDRIV** (100765B) -> `CALL FAR PISUPER` (101052B) ->
PISUPER (077552B-077702B) walks the RPTON ring, then `XRTEN`/`RTACT`. PDRIV runs **only on a level-12
interrupt from the card**. [V]

---

## 3. Who moves first

- **PISTA** (114677B) starts the card: it polls word 1002B for PRKEY, then writes MPIOC (=5) and TRIG into
  the NORD->PIOC mailbox and rings `A:=11; T:=HDEV+3; *IOXT` (115077B). [V]
- **PIKIC** (`RP-P2-PIOC.NPL` 115175B) is the generic ND->PIOC kick: it sets `NTP+slot=TRIG`
  and rings the doorbell `A:=PWCR BONE BNDC; T:=HDEV+3; *IOXT` (115227B). **BNDC = the ND->PIOC
  doorbell bit in PWCR.** [V]
- The XMSG boxes are bidirectional (`MP-P2-PIOC-DRIV.NPL` DISP): `NXFNC` bit3 = "XMSG FUNC
  REQUESTED (by PIOC)", bit1 = "done (by ND100)"; `NXRTF` bit0 = "RTWAK REQUESTED by PIOC",
  bit2 = "RTWAK COMPLETED by ND100". So the **RTWAK/superkick is always produced by the PIOC
  (68K) side**; the ND-100 only *completes* it (PIWKF, 077771B, sets NXRTF bit2 and IOXTs the
  PIOC awake). [V]
- [I] In normal running the ND-100 queues a request and kicks the card, or a frame comes in; the
  firmware's message layer runs, and when it has something for a port it writes the superkick.

---

## 4. Addresses

Firmware:
- Ring-header magic: **0x7C60..0x7C74** (`move.l #$5555aaaa,($414)`, PODIR ($420) = 0x2D350).
- Header cell address table (0x414/0x418/0x41C/0x420 longwords): file **0x15cf8, 0x18a34, 0x75cf8**.
- Superkick: entry **0xEAA6**, body **0xEACC**, magic check **0xEAEE**, entry store **0xEB68**, occupied
  bit 31 **0xEB7C**, head advance **0xEB9A**, SCIP 0xEF0180 **0xECF2/0xECF8**.
- Caller: **0xC2CC jsr $eaa6**; message routine **0xBFF8** (10 callers, 0xCDC2..0xE006).
- Start handler: **0x1B00**, answer **0x1A48** (SCIP 0xEF0080). Kick scanner **0x250E**. RCVCOMPLETE
  **0x5C42**. XMRECEIVER **0xBED8**.

NPL: PISUPER **077552B..077702B**; SUKOF=1012B, HSKPA=52525B, LSKPA=125252B. PDRIV **100765B**. PIWKF
**077771B**; NXRTF bit 0 / bit 2. PISTA **114677B** (start command **115077B**). PIKIC **115175B**, kick
**115227B**.

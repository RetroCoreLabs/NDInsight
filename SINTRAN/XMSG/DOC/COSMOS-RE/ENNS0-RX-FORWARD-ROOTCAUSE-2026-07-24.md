# ND Ethernet II: how a received frame reaches the ND-100, and where it can be dropped

How the 68000 firmware of the ND Ethernet II card (PCB 3094 / ND-110063) handles a received
Ethernet frame: LANCE receive, the firmware routine RCVCOMPLETE, the three tests that can drop
the frame, and the hand-over to the ND-100 (COSMOS network server ENNS0).

Convention: **[V]** = byte-verified from the firmware disassembly / emulator source / a captured
frame. **[I]** = inferred (strongly supported, not fully traced). Firmware addresses are hex,
MC68000 big-endian, base 0x0, binary `encos-ser-all-banks-68k.bin`.

---

## 1. In short

**A frame that fails one of three tests is dropped inside the firmware's receive-completion
routine RCVCOMPLETE (0x5C42).** The firmware clears its "message built" pointer, takes the branch
at 0x601A that only puts the receive buffer back on the LANCE ring, and goes on. It never calls
the deliver routine (0x134E6) and so never raises SCIP/INT12. Seen from outside: the receive ring
pointers move, and the ND-100 is told nothing.

An emulator of the LANCE must be careful with the frame check sequence (FCS). If the sender adds
the 4 FCS bytes to the frame it hands over, and the receiver adds 4 to MCNT as well, every frame
is 4 bytes too long and is dropped at **gate 2** (0x5D18: the received data length must equal the
802.3 length field). With the FCS counted once, `conn-to d102` between two emulated machines
answers CONNECTION ESTABLISHED; with it counted twice the answer is "Remote system not available".
See [COSMOS-MULTI-NODE-NETWORK-2026-07-25.md](COSMOS-MULTI-NODE-NETWORK-2026-07-25.md).

---

## 2. The RX-completion handler RCVCOMPLETE @ 0x5C42 - full decode [V]

Entry is reached from the LANCE level-2 receive interrupt. Register `A6` is the frame pointer; the
important local is **`$18(A6)` = the message buffer this handler builds** (0 = "no message built" =
the frame is being dropped).

```
5C54  lea   $18000,A0            ; RX software ring header (FREE@+0, PROD@+2, CONS@+4)
5C5A  move.w $4(A0),D0           ; D0 = CONS index
5C62  lea   $8(A0,D0*8),A1       ; A1 = &descriptor[CONS]  (RMDs start at 0x18008)
5C6E  move.w $2(A2),D1           ; RMD1 (flags)
5C72  btst  #15,D1               ; OWN ?
5C76  bne   $604C                ;   OWN set (chip still owns) -> yield to scheduler
5C7A  move.w $4(A2),D2 / tst.l
5C82  beq   $604C                ;   zero byte-count -> yield
...   copy dst-MAC (6 bytes) to $30(A6); length d5 = (MCNT & 0x0FFF) - 4  (FCS stripped)
5CC8  btst  #14,D6 / bne $5EFC   ; RMD1.ERR -> error-counter path -> discard
```

### Frame-format classification -> sets `$36(A6)`  [V]
```
5CD0  cmp.w #60,D5 / bcs $5CDE   ; runt (<60)  -> $36 handling below
5CDA  cmp.w D5,D7(=1514)/bcc 5D0A; in [60..1514] -> length/type discrimination
5D0A  tst.w $1888A / beq $5D58   ; if card "802.3 mode" word == 0 -> treat as 802.3 ($36=1)
5D14  cmp.w D5,#60 / bcc $5D58   ; frame <= 60 bytes -> $36=1 (accept as 802.3)
5D18  sub.w #14,D5               ; else D5 = payload length
5D1C  move.w $C(A4),D1           ; D1 = frame bytes 12-13 (the 802.3 length / DIX type field)
5D20  cmp.w D5,D1 / bne $5D2C    ; length field == payload length ?
5D24    move.w #1,$36(A6)        ;   YES -> 802.3 length frame     ($36 = 1)
5D2C    clr.w  $36(A6)           ;   NO  -> Ethernet-II TYPE frame ($36 = 0)
```
`$36(A6) = 1` only for **IEEE-802.3 length-encapsulated** frames. A DIX Ethernet-II frame
whose bytes 12-13 are an EtherType (e.g. 0x0800 IP, 0x0806 ARP) that is larger than the
payload length gets `$36 = 0`.

### "Is it for us?" -> sets `$38(A6)`  [V]
```
5D5E  test dst-MAC bit0 (multicast/broadcast?) -> $5DC8 else unicast
      unicast: compare 6 bytes at $30(A6) (frame dst) vs $1885E (card MAC)
               match -> $38=1 ; mismatch (and not promiscuous $18888) -> $38=0
      mcast/bcast: bsr $542C multicast filter -> $38 from result
```

### The three discard gates -> all clear `$18(A6)` and jump to 0x5EF4  [V]
```
5DF2  tst.w $38(A6) / beq $5EF4  ; GATE 1: not addressed to us            -> DISCARD
5DFA  tst.w $36(A6) / beq $5EF4  ; GATE 2: not an 802.3 length frame      -> DISCARD
5E02  lea $188C6,A0 / tst.w (A0) / beq $5EF4   ; GATE 3a: rx-buffer pool not enabled
5E0E  move.l $4(A0),D0 / tst.l / beq $5ECA     ; GATE 3b: rx-buffer free-list head == 0
                                               ;         -> DISCARD (no free receive buffer)
5E1C..5EC8  ACCEPT: pop a free buffer, tag it (ori #$4C00 at msg+0x0A = "received message"),
            copy the frame in, store the buffer pointer in $18(A6).
5EF4  clr.l $18(A6)              ; DISCARD marker: "no message built"
5EF8  bra   $5FF2                ; common tail
```

### The decisive branch - deliver vs silent drop @ 0x601A  [V]

The common tail advances the receive ring, for accepted and dropped frames alike, and then splits:
```
5FFC  addq.w #1,(A0)            ; FREE++            (ring header 0x18000)
6008  CONS = (CONS+1) mod 128   ; consumer advanced (0x18004)
601A  tst.l $18(A6) / beq $6034 ; was a message actually built ?
6020    lea $188D6,A0           ; YES  ->
6024    jsr $134E6              ;   ENQUEUE to the ND-100 ready-ring ($188D6) + SIGNAL.
6032    bra $6048 -> $5C54      ;   (this call is the ONLY route to a SCIP / superkick)
6034    bsr $5B60 (RCVRINGAPP)  ; NO   -> just re-append the RX buffer to the LANCE ring
6046    jmp (A5)                ;         (error return).  NO $134E6, NO SCIP, NO INT12.
```
So: **deliver-to-ND-100 (and the SCIP that wakes ENNS0/PDRIV/XRTEN) happens only when
RCVCOMPLETE successfully built a message buffer (`$18(A6) != 0`), i.e. only when the frame
passed all three gates.** Every discard takes the 0x6034 branch.

Notes on reading this code:

1. **The ring advance belongs to both paths.** Accept and discard both reach the shared tail
   `0x5ff2` -> `LanceRxDescriptorClear` (0x553c) -> `0x5ffc` FREE++ / CONS=(CONS+1) mod 128. They
   part only at `0x601a`. What only the discard branch does is to give the buffer back through
   `0x5b60`.
2. **`0x5ffc` is not dead code**, although Ghidra shows no references to it. Execution goes on at the
   instruction after the `jmp (A5)`. The same holds at `0x5dd0` (after the group-filter call), where
   `0x5dd2` clearly uses the returned D0.
3. **`bsr` followed by `jmp (A5)` is the two-entry return of PLANC-MC**, not a task switch
   [V, byte level across the image]:
   - Every compiled routine ends `movea.l (SP)+,A6 ; movea.l (SP)+,A2 ; jmp (0x2,A2)`. The second
     pop takes the return address into A2, and the jump goes to **return address + 2**, past the
     2-byte `4E D5 jmp (A5)`. A byte search finds 400+ of these epilogues and no compiled routine
     that returns to +0.
   - `jmp (A5)` is the **error path**, reached only when the runtime returns to +0. A5 holds `#XRET`
     (0x135A8) normally, or `#ERET` (0x13596) at an outermost frame. `#XRET` is the only +0
     returner in the image; it pops one frame, sets A5 to itself again, and lands on the caller's
     `jmp (A5)` - the stack is unwound one frame at a time.
   - A5 is loaded in exactly 5 places: the three process roots (`POMNPROCES` 0x7BBA, `AUTO_START`
     0x7E26, `POCSPROCES` 0xE398) set it to `#XRET`; `#XRET` and `#ERET` set it again.
   - The firmware also has a real cooperative scheduler (the PIOCOS task system with STOP and
     `movem` save and restore, see
     [FIRST-SUPERKICK-BRIDGE-DECODE-2026-07-23.md](ENNS0-Startup-RE-2026-07-23/FIRST-SUPERKICK-BRIDGE-DECODE-2026-07-23.md)).
     The two have nothing to do with each other.
4. `0x1888a` is a "length field present" switch. Clearing it turns the gate-2 length test off, which
   is what makes Ethernet II traffic possible:
   [ETHERNET-II-FEASIBILITY-AND-MODE-WORD-RE-2026-07-25.md](ETHERNET-II-FEASIBILITY-AND-MODE-WORD-RE-2026-07-25.md).

---

## 3. What a dropped frame looks like from outside

| Seen | Explanation (from the decode) |
|---|---|
| `LANCE RX accepted ... rmd1=0x0303 (OWN cleared, RINT raised)` | LANCE receive and descriptor write-back done; firmware receive interrupt entered at 0x5C42. |
| firmware writes RX_FREE/CONS/PROD then moves on | the common tail (0x5FFC-0x6016) FREE++/CONS++ - runs on both accept and discard. |
| RX_PROD == RX_CONS (both 2) | ring fully returned to the LANCE after consuming - the normal state, not a fault. |
| **no SCIP, no INT12, no superkick after the receive** | the frame hit a discard gate -> `$18(A6)=0` -> 0x6034 branch -> no 0x134E6 -> no SCIP. |

---

## 4. The gates applied to a real connect-to frame

A captured COSMOS connect-to frame (node 102 -> node 100):
```
dst = 08:00:26:64:00:00   (= this card's MAC, node 100)
src = 08:00:26:66:00:00   (node 102)
bytes 12-13 = 00 0E       (= 14 : an IEEE-802.3 LENGTH field, NOT a DIX EtherType)
payload = a8 a8 03 0b 02 0f 00 00 ...   (XMSG/COSMOS LLC data), padded to 60 bytes
```
Walking the gates for this 60-byte frame, with the FCS counted once:
- **Gate 1 ($38, MAC):** dst == card MAC 08:00:26:64:00:00 -> `$38 = 1`. **PASS.** [V]
- **Gate 2 ($36, 802.3):** frame length <= 60 -> the short-frame branch (0x5D14 `bcc $5D58`)
  sets `$36 = 1` unconditionally. **PASS.** [V] (Independently, bytes 12-13 = 0x000E is a
  genuine 802.3 length, confirming COSMOS uses IEEE-802.3, not DIX Ethernet-II framing -
  despite the product name "Ethernet II".)
- **Gate 3 ($188C6, free rx buffer):** this is the only remaining gate -> **the discard is
  here: the card has no free XMSG receive buffer.** [V that it is the only reachable gate;
- **Gate 3 ($188C6, free receive buffer):** passes only if the ND-100 has enabled the pool and
  posted receive buffers (see below).

A broadcast **ARP** frame (EtherType 0x0806) longer than 60 bytes is dropped by **gate 2**: bytes
12-13 = 0x0806 are not equal to the payload length (`$36 = 0`). COSMOS traffic must be 802.3-framed
to pass gate 2.

### Who fills the 0x188C6 pool
`0x188C6` is a buffer-pool control block: `+0` = a word tested by gate 3a, `+4` (`0x188CA`) =
free-buffer list head for receive, `+8` = free-buffer list head for transmit (popped by XMTRINGAPP
at 0x6216). [V] The word at `+0` is an enable flag (0/1), not a count, and the card's own start-up
does not fill the list: the ND-100 enables the pool and posts each buffer. Decode:
[ENNS0-RXPOOL-PRODUCER-RE-2026-07-24.md](ENNS0-RXPOOL-PRODUCER-RE-2026-07-24.md). When no buffer is
posted, **every** inbound frame is dropped at gate 3 with no message to the ND-100.

---

## 5. Which gate dropped a frame

- pool enabled but list empty (0x5ECA) -> the ND-100 side must post receive buffers;
- pool not empty -> gate 1 (the destination MAC is not the card's) or gate 2 (bytes 12-13 are an
  EtherType, or the length does not match);
- 0x6020 reached -> the frame was delivered; a later failure is in XMSG/XROUT.

For two cards to talk, the frames between them must be IEEE-802.3 framed (bytes 12-13 = data
length); the firmware's own transmit code builds them so.

---

## 6. Key addresses (quick reference)

| Addr | Role |
|------|------|
| 0x5C42 | RCVCOMPLETE entry (LANCE RX complete, 68K level 2) [V] |
| 0x5DF2 | gate 1: dst-MAC-for-us (`$38`) `beq 0x5EF4` [V] |
| 0x5DFA | gate 2: 802.3-length-frame (`$36`) `beq 0x5EF4` [V] |
| 0x5E02 / 0x5E0E | gate 3: free rx-buffer pool 0x188C6 (+0 enable flag / +4 head) [V] |
| 0x5EF4 | discard marker: `clr.l $18(A6)` [V] |
| 0x601A | deliver-vs-drop branch `tst.l $18(A6); beq 0x6034` [V] |
| 0x6020 | DELIVERED: `jsr 0x134E6` -> ready-ring 0x188D6 + SCIP [V] |
| 0x6034 | DISCARDED: `bsr 0x5B60` RCVRINGAPP + `jmp (A5)`, no SCIP [V] |
| 0x134E6 | generic "enqueue buffer on list + signal" (deliver / return) [V] |
| 0x18000/2/4 | RX software ring header FREE/PROD/CONS [V] |
| 0x18008 | RX descriptors (RMD), 8 bytes each [V] |
| 0x1885E | card MAC (dst recheck target) [V] |
| 0x1888A | card 802.3-vs-typed mode word (gate-2 discrimination) [V] |
| 0x1888C | card statistics/counter control block base [V] |
| 0x188C6 | XMSG receive-buffer pool: +0 enable flag, +4 RX free-list, +8 TX free-list [V] |
| 0x188D6 | ND-100 delivered/ready message ring (target of 0x134E6 on RX) [V] |

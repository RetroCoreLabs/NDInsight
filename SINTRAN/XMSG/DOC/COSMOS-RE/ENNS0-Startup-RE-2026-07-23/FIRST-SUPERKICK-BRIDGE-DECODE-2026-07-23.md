# ND Ethernet II firmware: the scheduler, and what makes a task ready to run

The task scheduler of the card's 68000 firmware (`encos-ser-all-banks-68k.bin`, big-endian, base 0x0,
512 KB), the events that wake a task, and the start command. Decoded with
[tools/m68kdis.py](tools/m68kdis.py).
**[V]** = decoded firmware bytes, **[I]** = inferred.

**In short:**
- A task runs when bit 1 of its status byte (slot + 23) is **clear**. Only two instructions in the whole
  image clear it: 0x2292 (timer sweep) and 0x259A (an event has come in).
- The start command from the ND-100 (handler 0x1B00) sets STARTED, answers, and makes **no** task ready.
  So a start alone never gives a superkick (the message that wakes an RT program on the ND-100).

---

## 1. The scheduler's test [V]

Main loop `0x2CB6..0x2CEE` (list-head table at **0x0B06**, 16 longword heads; next-link at slot+40;
status word at slot+22, low byte = slot+23):

```
2CB6: clr.b  ($660)               ; scheduler-active flag = 0
2CBC: lea    ($b06),A0            ; A0 = list-head table
2CC2: moveq  #64,D0
2CC4: subq.l #4,D0 ; bmi $2CE2    ; iterate 16 heads (64,60,..,0)
2CC8: move.l (0,A0,D0.W),A1       ; A1 = list head
2CCC: cmpa.l #0,A1 ; beq $2CC4    ; empty list -> next head
2CD4: btst   #1,(23,A1)           ; ** node blocked? **
2CDA: beq    $2CF0                ;   bit==0 -> RUN this node (dispatch @2CF0)
2CDC: move.l (40,A1),A1           ;   bit==1 -> skip, follow link
2CE0: bra    $2CCC
2CE2: tst.b  ($660) ; bne $2CB6   ; something re-armed -> rescan
2CEA: STOP   #2000 (4E72)         ; nothing runnable -> STOP, wait for interrupt
2CEE: bra    $2CB6                ; woken -> rescan
```

Dispatch path `0x2CF0`: locks 0x662, stores the chosen node ptr to **0x650** (the "current task"
cell - the same 0x650 START reads), loads its SP from (108,A1), restores its registers
`movem.l (48,A1)` and lets the task go on. (`bsr` followed by `jmp (A5)`, seen all over the image, is
not a task switch but the error return of PLANC-MC; see
[ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md](../ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md) section 2.)

After the start of the card every task is blocked (bit 1 = 1), so the scheduler executes STOP. A task
can run again only when an event clears its bit 1. There is no `bset #1,(23,An)` in the image.

---

## 2. Who clears the bit [V]

Whole-image scan for bit-immediate #1 ops on `(0x17,An)`:

| addr | op | role |
|------|-----|------|
| 0x2CD4 | `btst #1,(23,A1)` | scheduler test (reader) |
| 0x2292 | `bclr #1,(23,A1)` | **make-runnable (list sweep / timer-deferred wake)** |
| 0x259A | `bclr #1,(23,A0)` | **make-runnable (inbound message-type event)** |

### 2a. 0x259A - inbound message-type dispatcher 0x2562  [V]

`0x2562` takes a `(code, info)` pair: `D2 = (A0)` (a type code), range-checks **0..0x1E (0..30)**,
indexes control-block table **0x0A8A**:

```
2562: D2 = (A0)                       ; message-type code
2568: tst.w D2 ; blt $25AA            ; code<0  -> ignore
256E: cmpi.w #$1E,D2 ; bgt $25AA      ; code>30 -> ignore   (top of type space = 30 = 0x1E)
2574: D1 = (2,A0)                     ; info longword
257E: A0 = ($a8a)[D2*4]               ; per-type control block
2584: cmpa.l #0,A0 ; beq $25AA        ; no block registered -> ignore
258C: or.l  D1,(118,A0)               ; OR arrived bits into pending mask (offset 118)
2590: D0 = (122,A0)                   ; enabled mask (offset 122)
2594: and.l (118,A0),D0               ; enabled AND arrived
2598: beq  $25A6                      ; nothing enabled matched -> done
259A: bclr #1,(23,A0)                 ; ** CLEAR pending bit -> node RUNNABLE **
25A0: beq  $25A6                      ;   (bit already 0 -> already runnable)
25A2: jsr  $2192                      ; ** request reschedule (force scheduler entry) **
25A6: D0 = 1 ; rts
```

**Precondition to fire 0x259A [V]:** an inbound event whose type code (0..30) has a *registered*
control block at 0x0A8A[code] AND whose info bits intersect that block's *enabled* mask (offset
122). Only then is the owning coroutine unblocked. `0x2192` then test-and-sets the 0x660/0x662
scheduler locks and rewrites the interrupted task's saved PC to re-enter the scheduler at ~0x2C90,
so the newly-runnable coroutine gets dispatched; it also links the node into the ready list
(0x4C2/0x4C6) and pulses `SCIP 0xEF0080` (0x2248).

Who calls 0x2562: `0x25B0` (`bsr $2562; ... rte`), the end of an interrupt or trap; and the scanner
for the ND-100's kick, **0x250E**, which builds an event record at 0x0C0E and hands it over with
`moveq #9,D0 / TRAP` (0x4E42). So **a kick from the ND-100 (GPIP-I6) or an inbound frame that gives an
event is what makes the task ready and leads to 0xEAA6**, the code that writes a superkick.

### 2b. 0x2292 - deferred/timer sweep  [V]

`0x2292 bclr #1,(23,A1)` sits in a routine (entry ~0x225C) that walks two linked lists (heads
0x4C2 and 0x4C6), and for each node whose flag qualifies (`btst #1,(5,A1)` / `btst #2,(21,A1)`)
unlinks it and clears its bit1@23. This is the timer/deferred-completion wake path (periodic
sweep), not the primary inbound-message path.

**Neither 0x2292 nor 0x259A is called from the START/OPCOM handler.** [V]

---

## 3. The start command makes no task ready [V]

Vector table:

| vector | addr | target | meaning |
|--------|------|--------|---------|
| 30 (0x1E) @0x78 | level-6 autovector (24+6) | **0x1B00** | OPCOM / monitor request box |
| 31 (0x1F) @0x7C | level-7 autovector | 0x1DD8 | NMI |
| 0x4E @0x138 (MFP) | GPIP-I6 | **0x250E** | ND->68K channel scanner |
| Timer-C (MFP) | 0x45 | (RTC) | ~1961 ticks, wakes STOP |

So the start command (**OPCOM**) is the 68000's level-6 autovector interrupt. PISTA writes
PWCR = 11B (RP-P2-PIOC.NPL 115077B), and that must reach the 68000 as an interrupt on level 6. In the
control word the bit is bit 3. The handler clears the source: `0x1B0A move.w #0,($EF0020)`.
**[I] 0xEF0020 is the latch for that interrupt.**

Seen on the RetroCore emulator: the handler runs (0x1B06 ... 0x1C60) and takes the path for
MPIOC = 5, 0x1C48, which answers MON_CODE = 1.

The body for subfunction 0, `0x1B4E..0x1B96`:
```
1B4E: cmpi.w #0,($4C0) ; bne $1B9A    ; already started? -> MON_CODE=-4
1B58: move.l ($500),A0                ; A0 = saved caller context ptr
1B5E: jsr   $1A66                     ; snapshot caller regs/SP/PC into context block @0x454
1B62: tst.l ($650) ; beq $1B80        ; current-task cell set?
1B6A:   move.l ($650),A0
1B70:   jsr $3A58 ; move.l D0,(152,A0) ; 0x3A58 = pointer-swap (set $fca=D0, return old); init 0x650 ctx
1B7A:   jsr $3A58
1B80: move.w #1,($4C0)                ; ** STARTED := 1 **
1B88: moveq #1,D0 ; MON_CODE = +1     ; success
1B96: bra  $1C0A                       ; epilogue -> jsr $1A48 post_and_signal (SCIP 0xEF0080)
```

- `0x1A66` [V] just saves the interrupted caller's registers (mask 7fff), SP (at +64), return
  address ((6,A7)->+68) and SR ((4,A7)->+72) into the fixed context block at 0x454. It does **not**
  create or unblock a server coroutine.
- `0x3A58` [V] is a trivial global-pointer swap (`push ($fca); ($fca)=D0; pop D0`). Structure init,
  not a scheduler op.
- Epilogue `0x1A48` [V] increments postbox counters and writes `move.b #1,($EF0080)` = SCIP INT to
  ND-100 - this is the OPCOM monitor **reply/completion**, on the OPCOM SCIP cell (0xEF0080), NOT
  the RTWAK superkick cell (0xEF0180/INT12) that PDRIV/PISUPER consume.

---

## 4. What gives ENNS0 its first wake-up

The task that delivers messages (0xBFF8 -> 0xEAA6 -> `SCIP 0xEF0180`, INT12) is made ready by 0x2562, fed
by a kick from the ND-100 with a message, or by a frame received by the LANCE, or by the timer sweep.
Who sends what, and when: [MAKE-RUNNABLE-TRIGGER-AND-FIX-2026-07-23.md](MAKE-RUNNABLE-TRIGGER-AND-FIX-2026-07-23.md).

An emulator of the card must raise the 68000's level 6 when the control word has the start bit, and
must drive GPIP-I6 as a **level**, not as one pulse, for the kick.

---

## 5. Addresses

- Makes a task ready after an event: **0x259A `bclr #1,(23,A0)`** in **0x2562**. Needs an event code 0..30
  with a registered control block at **0x0A8A[code]**, and `((118,A0) OR arrived) AND (122,A0)` not
  zero; then **0x2192** forces a new scheduling. Second path: **0x2292** (timer sweep).
- Start command: handler **0x1B00** (vector 30 at 0x78); body 0x1B4E-0x1B96 sets 0x4C0 = 1 and answers.
- Answer to the start command: SCIP **0xEF0080** (0x1A48/0x1A5C). Superkick: SCIP **0xEF0180** (code
  0xEAA6, SCIP at 0xECF8).
- Scanner for the ND-100's kick: **0x250E** (vector 0x4E at 0x138).
- Scheduler: test at **0x2CD4**, STOP at **0x2CEA**.
- ND-100 side: PISTA 115077B (start command), PIKIC 115227B (kick), PDRIV 100765B, PISUPER call
  101052B, PIWKF 077771B.

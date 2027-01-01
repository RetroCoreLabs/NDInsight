# How an ND XMSG HDLC link comes up: the link states, read from the code (2026-11-10)

## In short

SINTRAN's XMSG link layer is **not** the textbook LAPB "both sides must SABM" model. It has a
small state machine of its own, in the XMSG kernel (segment `076-S3XMK`, L-VSX-500):

```
INIT --(ZLINI)--> CALLING --(SABM or UA received)--> CONNECT --(any other frame)--> RUN
 1                  2      sends SABM, timer           3      sends UA            4
                                                                                  |
RUN --(SABM received)--> KILL --(ZLKIL)--> DEAD --(XROUT restarts it)--> INIT ... 5 -> 0 -> 1
RUN --(I-frame not acked after XLTCN timeouts)--> ZLKIL --> DEAD
```

- The ND needs **one** set-up frame (SABM *or* UA) from the peer, then **one more frame of any
  other kind** (an RR is enough). It never checks that its own SABM was answered, and it never
  needs the peer to answer a SABM of its own.
- An RR is built only in state RUN, so an RR from an ND proves the ND is in RUN.
- A SABM received in RUN **kills** the link (it is not answered in RUN; the link is torn down
  and set up again from scratch).
- DISC is never answered. In RUN and CALLING it is dropped; in CONNECT it moves the ND to RUN.
- RR with P=1 (a poll) is never answered. In RUN it is counted as an error and dropped,
  including its N(R).

**The 2026-11-09 hang:** D100 was **in RUN** from 23:52:46.138 and stayed there. XMSGGW was the
side that was stuck: it waited for a SABM from D100 that D100 had no reason to send. See section 5.

Tags: **[V]** = read from the carved bytes in this session (every word in the quoted ranges
re-checked against `076-S3XMK.hex`: 1699 words, 140575-144037, no mismatch; segment sha256
`96b2e01f...d67e152a` matches the meta file). **[I]** = inferred, not proven. **[OPEN]** = not
answered here.

Method and conventions follow `SINTRAN/XMSG/DOC/HDLC-ADDRESS-BYTE-ANALYSIS-2026-11-09.md`
(same segment, same base `120000` octal, same symbol list). That document's base checks are
not repeated.

---

## 1. Sources

- Code: `tools/sintran-segment-carver/versions/L-VSX-500/segments/076-S3XMK.bin` (XMSG kernel,
  load base `120000`), its disassembly and hex dump in
  `tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/076-S3XMK/`.
  XROUT: `.../re/segments-ref/077-S3XROU/` (load base 0).
- Symbols (octal): `SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT`.
  `XHLNK=140575`, `ZLINI=141046`, `ZLKIL=141114`, `XHCHK=142250`, `XHLIF=142706`,
  `XGACB=143155`, `XHLBR=143313`, `XHUTL=143403`, `XHLTI=143532`, `XHCTO=143566`,
  `XHSTR=143630`; XROUT `QLKIN=013052`.
- Field names and comments: `SINTRAN/XMSG/XMSG-POFTABS-L03.SYMB` lines 488-572. Link block
  words used here: `XLSTA=1`, `XLSTT=2`, `XLSID=3`, `XLCXD=7`, `XLRFM=10`, `XLRRQ=12`,
  `XLRVR=14`, `XLRMR=15`, `XLRAC=16`, `XLRRS=17`, `XLRCN=20` (error counter), `XLTIT=22`,
  `XLTCN=67` ("Retransmission counter (either SABM's or I-frames)"), `XLTTI=70` ("Time
  countdown"), `XLTTM=71` (time-out value), `XLTRC=74`. XD block: `XDNB1=15` (byte count),
  `XDDB1=16`, `XDDD1=17` (buffer address). Status bits: `XL5TX=0` (trigger transmitter),
  `XL5KR=1` (kick XROUT), `XL5AR=2` (autorestart), `XL5NW=4`, `XL5SR=5`, `XL5RC=6`,
  `XL5IO=13` (IOC gateway - not used on an HDLC link), `XL5AC=17` (descriptor in use).
- Manual `Reference-Manuals/ND-820023-1-EN SINTRAN III-VSX System Documentation.md` gives the
  six state names and values (page 256) but **no transitions**. No NPL source for the link
  layer is in the tree. Everything below is from the bytes.

Reading conventions (checked in the previous document): `RADD SA DP` / `RADD ST DP` jumps into
a table whose entry 0 is the very next word; P-relative operands are `instruction address +
displacement`; `SKP IF 0 LST SA` skips when A > 0; `BSKP` bit numbers are printed x8.

---

## 2. The link handler loop, `XHLNK` (140575) [V]

B = the link block for the whole pass (`140577 146173 RADD CLD SX DB`).

```
140601  044402  LDA ,B 2          ; XLSTT
140603  142065  SKP IF DA UEQ ST  ; T=0: DEAD -> leave
140605..140610                    ; XLSTT=5 (KILL) -> JPL ZLKIL 141114
140611..140614                    ; XLSTT=1 (INIT) -> JPL ZLINI 141046
140615  044401  LDA ,B 1
140616  175155  BSKP ZRO 150 DA   ; XL5IO (IOC gateway)? HDLC links: bit clear, go on
140630  135042  JPL I 42          ; -> M[140672]=142706 XHLIF  (received frames)
140631..140635                    ; XLSTT=5 now? -> JPL ZLKIL
140636  135035  JPL I 35          ; -> M[140673]=143313 XHLBR  (give buffers back to driver)
140637..140645                    ; XLTIT>0 (transmit done) -> XHCHK
140647..140653                    ; XLSTT=4 (RUN) -> JPL M[140675]=143403 XHUTL (handle N(R))
140654  135022  JPL I 22          ; -> M[140676]=143566 XHCTO  (time-out)
140655  044422  LDA ,B 22         ; XLTIT
140656  130005  JAP              ; transmitter busy -> no send
140657..140662                    ; XL5TX set -> JPL M[140677]=143630 XHSTR (send)
```

`XHLBR` sets `XL5TX` every time it hands an empty buffer back to the receiver
(`143317 044401 LDA ,B 1` / `143320 174205 BSET ONE 0 DA` / `143321 004401 STA ,B 1`), and
`XHLIF` returns every received buffer to `XLRFM` for it (`143055-143060`). So **every received
frame, accepted or not, makes `XHSTR` run once** [V].

---

## 3. What `XHSTR` sends in each state [V]

From the previous document (`143636 146052 RADD SA DP`, table `143637-143644`):

| State | Sends | Timer |
|---|---|---|
| 0 DEAD, 1 INIT, 5 KILL | nothing | - |
| 2 CALLING | SABM `0x3F` (`143650 170477 SAA 77`) | restarted: `143646 044471 LDA ,B 71` / `143647 004470 STA ,B 70` (XLTTI := XLTTM) |
| 3 CONNECT | UA `0x73` (`143652 170563 SAA 163`, `143653 124051 JMP`) | **not touched** |
| 4 RUN | I-frame, or RR/REJ only if window or N(R) changed | restarted only when an I-frame goes out (`143754`) |

So in CALLING the ND sends a SABM each time any frame arrives and each time the timer runs out.
In CONNECT it sends a UA each time any frame arrives, and once more when the timer that was
left running from CALLING runs out. In RUN it never answers a frame just because it arrived.

---

## 4. What `XHLIF` does with each received frame [V]

### 4.1 Before the state is looked at

```
142710  150401  IOF
142711  054412  LDX ,B 12         ; next XD block from XLRRQ; none -> return
142715  014407  STX ,B 7          ; XLCXD := it
142717..142722                    ; XLRMR := XLRMR - 1
142725  046013  LDA ,X 13         ; XDDST, driver status
142726  135137  JPL I 137        ; -> 142250 XHCHK; bad status -> 143044 (error)
142730  135136  JPL I 136        ; -> 143155 XGACB; rejected -> 143044 (error)
142732  050402  LDT ,B 2          ; XLSTT
142733  146062  RADD ST DP
142734  124110  JMP -> 143044     ; 0 DEAD  : error/drop
142735  124107  JMP -> 143044     ; 1 INIT  : error/drop
142736  124004  JMP -> 142742     ; 2 CALLING
142737  124021  JMP -> 142760     ; 3 CONNECT
142740  124043  JMP -> 143003     ; 4 RUN
142741  124103  JMP -> 143044     ; 5 KILL  : error/drop
```

`XGACB` (143155) reads the first word of the frame (A/C) with `LDATX`, then rejects the frame
unless: address bit 0 is 1 (`143175 175305 BSKP ONE 100 DA`); for an S or U frame the byte
count is exactly 4 (`143207 173374 AAT -4` / `143210 142006 SKP IF DT UEQ 0`) - that is, A/C
plus the 2-byte system number, no more. On success it stores the A/C word in `XLRAC`, returns
`A = control byte` (`143215 044007 LDA 7` -> `M[143224]=000377`, `143216 144415 RAND SD DA`),
`D = A/C word` with address bits 0 and 7 cleared (`143202 070021 AND 21` ->
`M[143223]=077377`), and skip-returns (`143217 040335 MIN -43`).

The control byte includes the P/F bit, and the states compare it **exactly**.

### 4.2 CALLING (state 2)

```
142742  171077  SAT 77
142743  142065  SKP IF DA UEQ ST  ; SABM 0x3F -> 142750
142745  171163  SAT 163
142746  140065  SKP IF DA EQL ST  ; UA 0x73 -> 142750
142747  124010  JMP -> 142757     ; anything else -> drop (143055)
142750  052016  LDT ,X 16
142751  056017  LDX ,X 17
142752  143310  LDATX 1           ; word 1 of the frame = peer system number
142753  004403  STA ,B 3          ; XLSID := peer system number
142754  054407  LDX ,B 7
142755  170403  SAA 3
142756  004402  STA ,B 2          ; XLSTT := 3 CONNECT
```

- SABM (P=1, `0x3F`) **or** UA (F=1, `0x73`) -> CONNECT, peer system number saved.
- Everything else (RR, I, DISC, DM, SABM with P=0 `0x2F`, UA with F=0 `0x63`) -> dropped, and
  through `XHLBR` -> `XHSTR` the ND sends its SABM again and restarts its timer.

### 4.3 CONNECT (state 3)

```
142760  050401  LDT ,B 1
142761  174206  BSET ONE 0 DT
142762  010401  STT ,B 1          ; XL5TX: send (a UA) again
142763  171077  SAT 77
142764  142065  SKP IF DA UEQ ST  ; SABM -> 142771 -> drop (UA goes out again)
142766  070101  AND 101           ; A &= M[143067] = 000037 (clear N(R) bits)
142767  171011  SAT 11
142770  142065  SKP IF DA UEQ ST  ; REJ with P=0 (0x09) -> 142771 -> drop
142771  124064  JMP -> 143055
142772  044076  LDA 76            ; M[143070] = 000377
142773  144415  RAND SD DA        ; A := control byte again
142774  171004  SAT 4
142775  010402  STT ,B 2          ; XLSTT := 4 RUN
142776  051073  LDT I 73          ; M[M[143071]] = M[120515]
142777  010467  STT ,B 67         ; XLTCN := I-frame retry count from the base field
143000  050401  LDT ,B 1
143001  174216  BSET ONE 10 DT
143002  010401  STT ,B 1          ; XL5KR: kick XROUT (link state changed)
                                  ; falls into the RUN code at 143003 with the same frame
```

- SABM -> stays in CONNECT, UA sent again.
- REJ (P=0) -> stays in CONNECT.
- **Anything else** - UA, RR (P=0 or P=1), RNR, I-frame, DISC, DM, FRMR - moves the ND to RUN,
  XROUT is told, and the same frame is then handled as a RUN frame.

### 4.4 RUN (state 4)

```
143003  171077  SAT 77
143004  140065  SKP IF DA EQL ST  ; SABM?
143006  170405  SAA 5
143007  004402  STA ,B 2          ;   yes: XLSTT := 5 KILL
143011  171163  SAT 163
143012  142065  SKP IF DA UEQ ST  ; UA -> drop, silently
143014  070053  AND 53            ; A &= 000037
143015  144015  SWAP SD DA        ; D = control & 037, A = A/C word
143016  171011  SAT 11
143017  140061  SKP IF DD EQL ST  ; REJ (P=0)?
143021  004417  STA ,B 17         ;   XLRRS := A/C (N(R) for XHUTL)
143022..143026                    ;   if XLTTI > 0: XLTTI := 0, JPL XHCTO (resend now)
143030  171001  SAT 1
143031  140061  SKP IF DD EQL ST  ; RR (P=0)?
143033  004417  STA ,B 17         ;   XLRRS := A/C, done
143035  175001  BSKP ZRO 0 DD     ; I-frame (bit 0 = 0)?  no -> 143044 error
143037  175241  BSKP ONE 40 DD    ; P bit set? -> 143044 error
143042  004417  STA ,B 17         ; XLRRS := A/C; go to 143075 (N(S) check, pass upward)

143044  054407  LDX ,B 7
143045  040420  MIN ,B 20         ; XLRCN := XLRCN + 1 (error counter), frame dropped
```

| Frame received in RUN | What the ND does |
|---|---|
| SABM `0x3F` | state -> KILL; the next `XHLNK` step calls `ZLKIL` (140631-140635) |
| UA `0x73` | dropped, no error count |
| RR P=0 | N(R) taken (`XLRRS`), acknowledgement handled by `XHUTL` |
| REJ P=0 | N(R) taken, retransmission started at once |
| I-frame P=0 | N(R) taken; N(S) = V(R) -> passed up, V(R)+1; otherwise REJ is armed (`143075-143110`) |
| RR P=1, REJ P=1, I P=1, RNR, DISC `0x53`, DM, FRMR, SABM P=0 | error count +1, dropped, **N(R) ignored** |

### 4.5 DEAD, INIT, KILL

Every frame goes to the error path and is dropped.

---

## 5. Timer and give-up rules [V]

`XHLTI` (143532) walks the link blocks, and for each one in use with `XLTTI > 0` counts it down;
at 0 it schedules the link handler (`143545-143553`). `XLTTI = -1` means stopped.

`XHCTO` (143566), called on every `XHLNK` pass:

```
143570  044470  LDA ,B 70
143571  140005  SKP IF DA EQL 0   ; not expired -> return
143573  170777  SAA -1
143574  004470  STA ,B 70         ; timer stopped
143600  044467  LDA ,B 67         ; XLTCN
143601  143050  SKP IF 0 LST SA   ; XLTCN > 0 ?
143602  124005  JMP -> 143607     ;   no (0 or negative): retry, never give up
143603  172777  AAA -1
143604  004467  STA ,B 67         ;   XLTCN := XLTCN - 1
143605  131402  JAF -> 143607     ;   still > 0: retry
143606  135017  JPL I 17          ;   reached 0: -> M[143625]=141114 ZLKIL
143607..143611                    ; retry: set XL5TX (send again)
143612..143623                    ; in RUN only: XLTVS := XLTVA (go back to the oldest
                                  ; unacknowledged I-frame), XLTRC := XLTRC + 1
```

Where the counters come from:

- **CALLING:** `XLTCN` and `XLTTM` are set by XROUT `QLKIN` from its caller's D and T
  registers (`013052 030375 STF -3` saves T/A/D at `013047-013051`; `013127 044322 LDA -56` /
  `013130 006067 STA ,X 67` and `013156 044271 LDA -107` / `013157 006071 STA ,X 71`).
  `QLKIN` also sets `XLSTT := 1` (`013201 170401` / `013202 006002`), `XLTTI := -1`, zeroes
  `XLRVR`, `XLTVS`, `XLTVA`, `XLTFR`, and sets `XL5AR` (autorestart) when that retry count is
  negative (`013215 050234 LDT -144` / `013216 143006 SKP IF DT LST 0` /
  `013220 174225 BSET ONE 20 DA`). So a negative retry count means: SABM forever, and restart
  after a kill. **The value passed in is not in this carve [OPEN].**
- **RUN:** `XLTCN := M[120515]` (base-field cell) on entry to RUN (`142776`) and again by
  `XHUTL` when an acknowledgement moves forward (`143444 045056 LDA I 56` -> `M[143522]=120515`).
  Value runtime only [OPEN]; the wire shows 5 (section 6) [I].
- `ZLINI` (141046) for an HDLC link starts the driver (`XHSUP`, `XHINI`), sets `XLSTT := 2`
  (`141077 170402` / `141100 004402`) and `XL5TX`: INIT goes straight to CALLING and a SABM
  goes out.
- `ZLKIL` (141114) sets `XLSTT := 0`, `XLTTI := -1`, stops the driver, and releases every
  frame on the retransmission list from `XLTVA` to `XLTFR` (`141166-141205`). Unsent and
  unacknowledged frames are lost. Who starts the link again: XROUT, using `XL5AR`
  (field comment "Autorestart bit (used by XROUT in QCLLK)") [I, `QCLLK` not traced].

**What this means for each state:**

- CALLING: SABM again at every time-out; gives up (kills the link) after `XLTCN` time-outs if
  the count is positive, never if it is negative.
- CONNECT: the timer still running from the last SABM fires once more, sends one more UA and
  stops (`XHSTR` does not restart it in CONNECT). After that **the ND waits in CONNECT for
  ever**, until a frame arrives. It sends no I-frames in CONNECT.
- RUN: the timer runs only while an I-frame is unacknowledged. With nothing to send, an ND in
  RUN is silent for ever and never checks the peer.

---

## 6. The 2026-11-09 log, frame by frame

Frame log of the XMSGGW (node 101, ESP32 + libxmsg) to D100 (node 100) bridge, lines
4041-4100 (kept outside this repository).

| Time | Frame | D100 state before -> after, and the code |
|---|---|---|
| up to 23:52:09 | I, RR both ways, XMSGGW RR P=1 polls | RUN. Polls never answered (RR P=1 -> error path 143044) |
| 23:52:38.665 | D100 I N(S)=3 | RUN, timer started (143754). XMSGGW rebooting, no answer |
| 39.644, 40.762, 41.985, 43.035 | same I-frame again | 4 time-outs: `XHCTO` resends from `XLTVA`, `XLTCN` 5->4->3->2->1 [I: start value 5] |
| 23:52:44.258 | D100 SABM | 5th time-out: `XLTCN` -> 0 -> `ZLKIL` -> DEAD, frame N(S)=3 released; restarted -> INIT -> `ZLINI` -> CALLING -> SABM [restart by XROUT: I] |
| 23:52:45.125 | D100 SABM | CALLING, time-out (about 0.87 s), SABM again, timer restarted |
| 23:52:46.047 | XMSGGW SABM `0x3F` | CALLING -> **CONNECT** (142742-142756), XLSID := 101 |
| 23:52:46.123 | D100 UA, UA | CONNECT: one UA because a frame arrived (via `XHLBR` -> `XHSTR`), one more when the CALLING timer from 45.125 ran out [I: about 1.0 s later, matches] |
| 23:52:46.138 | XMSGGW RR N(R)=0 | CONNECT -> **RUN** (142772-143002), XROUT told; then the RR is handled as a RUN RR |
| 23:52:46.216 | D100 RR N(R)=0 | **proof D100 is in RUN**: `XHSTR` builds an RR only in RUN (table entry 143643) |
| 23:53:16.226 | XMSGGW RR P=1 | RUN: error count +1, dropped, no answer |
| to 23:56:47 | silence | RUN with nothing queued: no timer, nothing to send |
| 23:56:47.847, 50.854 | XMSGGW DISC | RUN: error count +1, dropped, never answered |
| 23:56:51.071 | XMSGGW SABM | RUN -> **KILL** (143003-143007) -> `ZLKIL` -> DEAD -> restart |
| 23:56:51.352 | D100 SABM | CALLING again (about 0.28 s after the kill) |
| 23:56:51.368 | XMSGGW UA + RR | CALLING -> CONNECT on the UA; then CONNECT -> RUN on the RR |
| 23:56:51.463-464 | D100 UA, RR | UA sent while still in CONNECT, RR once in RUN [I: the two frames were handled in two passes] |

So D100 was not stuck in a set-up state. It was in RUN, waiting for the peer to send
something - which is all RUN ever does when it has nothing queued. Why its ~58 s TAD notices
did not come back after the link restart is **not shown by this carve [OPEN]**; the old notice
was thrown away by `ZLKIL`, and the higher layer was told the link state changed (`XL5KR`). Had
D100 sent any new I-frame, the hang would have cleared by itself: XMSGGW would have ignored it,
D100 would have timed out 5 times, killed the link and sent SABM again.

---

## 7. What a remote LAPB station must do with an ND

1. **Count the link as up after ONE exchange**: when your SABM is answered by UA, or when you
   answer the peer's SABM with UA. Never wait for the second one. An ND that has received your
   SABM or your UA does not send a SABM again; waiting for it can last for ever.
2. **After the link is up, send one frame straight away** - an RR with P=0 and N(R)=0 is the
   right one. An ND in CONNECT moves to RUN only when a frame other than SABM or REJ arrives,
   and it does not ask again after its last UA.
3. **Ignore a UA that arrives while you are up.** An ND that receives your UA while it is
   calling answers with a UA of its own (section 4.2 + section 3). Do not treat it as an error
   and do not answer it with SABM, DM or FRMR. An ND in RUN also drops a UA silently.
4. **Do not send SABM to a running ND unless you mean to reset it.** It kills the link:
   unacknowledged frames are lost and XROUT is told. It does work as a hard reset - the ND
   comes back with its own SABM within a fraction of a second.
5. **Do not rely on DISC.** An ND never answers it. In RUN and CALLING it is dropped; in
   CONNECT it even brings the link up.
6. **Do not rely on polls.** RR with P=1 is never answered with F=1, and in RUN it is dropped
   with its N(R). Acknowledge with RR P=0 (libxmsg already does). An idle RR P=1 is harmless
   but only raises the ND's error counter `XLRCN`.
7. **Exact frame shapes the ND accepts:** SABM `0x3F` (P=1), UA `0x73` (F=1), address byte odd,
   S and U frames exactly 4 bytes before the FCS (A/C plus the 2-byte system number). A SABM
   with P=0 or a UA with F=0 is not recognised as a set-up frame.

For the question as asked: a station whose own SABM was answered with UA but which never saw
the peer's SABM **should treat the link as up and send an RR** (P=0). Sending SABM again also
recovers, but only by killing and restarting the ND's link.

---

## 8. Not shown here

- [OPEN] The retry count and time-out value XROUT passes to `QLKIN` for an HDLC link, and the
  value in `M[120515]` (RUN retry count). The wire suggests about 1 s and 5 tries [I].
  On another link the same count of five came about 2.0 s apart: D100 sent one I-frame at 68.06, 70.04, 72.01,
  74.04 and 76.01 s, the next I-frame at 77.98 s and SABM at 79.96 s, and never a poll
  (`captures/FRMR-ON-INNAK-2026-08-08/frmr-on-innak.pcapng`, frames 365 to 401). There the other side answered
  each try with FRMR. Why the time differs is not known.
- [OPEN] Whether, and where, an ND ever builds DISC, DM or FRMR (not in `XHSTR`); the receive
  side shown here never answers them.
- [OPEN] `QCLLK` (the XROUT autorestart path) and why the TAD notices stopped after the restart.
- [OPEN] The IOC-gateway branch (`XL5IO`, `140700-140761`), which has its own state moves and
  does not apply to an HDLC link.

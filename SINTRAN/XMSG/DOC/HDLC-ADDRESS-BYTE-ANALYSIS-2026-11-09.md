# The LAPB address byte on the XMSG HDLC link: it is the receive window (2026-11-09)

## In short

On an ND XMSG HDLC link, the first byte of every LAPB frame (the "address") is **not** a fixed
station address. On I, RR and REJ frames SINTRAN puts its **current receive window** in it, so
the other side can see how many more frames it may send right now:

```
address = window * 2 + 1          window = (free receive buffers - 1), never below 0, max 7
address = 0x01                    SABM and UA (link set-up frames)
address = address + 0x80          I-frame whose total length in bytes is odd
```

| Address on the wire | Free receive buffers on the sender | Window it offers |
|---|---|---|
| `0x09` (`0x89` odd length) | 5 - all free, the normal case | 4 |
| `0x07` (`0x87`) | 4 - one received frame not handed back yet | 3 |
| `0x05` (`0x85`) | 3 | 2 |
| `0x03` (`0x83`) | 2 | 1 |
| `0x01` | 1 or 0 (and always on SABM/UA) | 0 |

So `0x07` is not an error and not a special "ACK variant": it means "I am one buffer short at
this moment". It turns up mostly on the frame the machine sends straight after it received one.

**Where this is proven:** the XMSG kernel routine `XHSTR` ("HDLC start transmitter") at
`143630` octal in segment `076-S3XMK` of the L-VSX-500 image. The instruction trace is in
sections 1-4 below.

### What a program talking to an ND must do

- **Receiving:** accept ANY address on I and S frames. Never drop a frame because the address is
  not `0x09`. A receiver that drops `0x07` frames loses them, so the ND must send them again
  after its timeout (follows from LAPB; not measured here). (The RetroIO C# `LapbLayer` accepts any address; libxmsg does since commit
  `39c573b`, counting unusual values in `stats.unusual_address`.)
- **Sending:** `0x09` (`0x89` for an odd length) is always safe - it claims a window of 4, and an
  ND sends at most what its own buffers allow anyway. The `0x80` bit on odd lengths is NOT
  optional: an ND silently drops an odd-length I-frame sent with `0x09`.
- **Honouring the peer's window** (sending no more than `window` unacknowledged frames when the
  peer says less than 4) is what the code implies the address is for. Neither libxmsg nor the
  C# does it today; no capture shows an ND refusing or losing frames because a sender ignored it.

### Bit layout of the 16-bit A/C word SINTRAN builds (address = high byte)

```
 bit 15 | 14 13 12 | 11 10  9 |  8 |  7  6  5 |  4  | 3 2 1 | 0
 odd    |  0  0  0 |  window  |  1 |   N(R)   | P/F |  N(S) | 0     I-frame
 0      |  0  0  0 |  window  |  1 |   N(R)   |  0  | type  | 1     RR (type 000), REJ (type 100)
```

Address byte = bits 15-8: `odd<<7 | window<<1 | 1`.

---

## Measured on the wire (2026-11-09)

Every `.pcap`/`.pcapng` in NDInsight and RetroIO (112 files) was re-read: TCP streams joined in
sequence order, HDLC deframed, only frames with a good FCS kept, each stream given the node
number it carries most often. 16,004 good frames.

| Address | I-frames | RR (S) | From |
|---|---|---|---|
| `0x01` | - | - | 3,248 U frames (2,227 from SINTRAN nodes, 1,021 from our node 19999) |
| `0x09` | 7,922 | 4,061 | 10,511 from SINTRAN nodes 100/102/103, 1,472 from node 19999 |
| `0x89` | 288 | - | SINTRAN nodes only |
| `0x07` | 364 | 78 | SINTRAN nodes only (100: 197, 102: 139, 103: 106) |
| `0x87` | 4 | - | node 102 |
| `0x05` | 11 | 24 | SINTRAN nodes only |
| `0x03` | - | 4 | node 102 |

- Never above `0x09` - matches 5 receive buffers per link (`X4NBF` default 5).
- `0x80` matches the frame length on all 8,578 I-frames (odd length <=> bit set), no exception.
- Of the 368 I-frames with address `0x07`/`0x87`: 340 are the 14-byte XMSG ACK, none was sent
  again within the next 8 frames (so the receiving ND took them), 291 (79%) have an odd N(S).
  For `0x09` I-frames the odd share is 48%. The odd-N(S) lean is NOT explained by the code.
- Our own software (node 19999) only ever sent `0x01` and `0x09`.

---

## How this was verified (2026-11-09)

- The instruction words in section 2 were read twice: once by the carving agent from the
  disassembly, then again directly from `076-S3XMK.hex` (words `143630-144027`): every quoted
  octal word matches, and so do the literals `143742=000007` and `144026=000400`.
- The counter updates were re-read from the hex the same way: `XHLIF` `142717-142722`
  (`044415 172777 004415 130003`) and `XHLBR` `143332` (`040415`, MIN ,B 15).
- The same 8 words at `143654-143663` are in the save copy `074-S3SXMK`.
- Symbols from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT`: `XHSTR=143630`,
  `XLRVR=000014`, `XLRMR=000015`, `XLTAC=000052`, `XDHAC=000023`.
- Field texts: `SINTRAN/XMSG/XMSG-POFTABS-L03.SYMB:543` (`XLTAC` "Transmitter A/C bytes"),
  `:641` (`XDHAC` "HDLC A/C FIELD"); ND-820023-1 SINTRAN III-VSX System Documentation, `XLRMR`:
  "The window size sent to the remote transmitter is one less than this number" and "I-frames
  have A/C byte from XD-block header"; `SINTRAN/XMSG/XMSG-SYS-DEF-L.SYMB:44` `X4NBF` default 5.
- Older notes that called `0x07` "non-standard", "early phase" or "meaning unknown"
  (`SINTRAN/Devices/HDLC/HDLC-ALL.md`, `SINTRAN/Devices/HDLC/WireShark/hdlc_tcp.lua`) were
  updated the same day to point here.

---

# Detailed trace


**Question.** SINTRAN nodes send I and RR frames with address bytes 0x09, 0x07, 0x05, 0x03,
0x01 on SABM/UA/DISC/DM/FRMR, and 0x80 added for an odd length. What code makes that byte?

**Answer [V, from the carved bytes].** The address byte is the receive window the sender
offers its peer, encoded as

```
address = ((max(XLRMR - 1, 0) & 7) << 1) | 1        (I-frames, RR, REJ)
address = 0x01                                       (SABM, UA)
address |= 0x80                                      (I-frames whose total byte count is odd)
```

`XLRMR` (link block word 15 octal) is "No of frame buffers currently queued to HDLC receiver".
The hypothesis that was handed in is **confirmed** in every part the code shows. The one part not
shown here is the upper limit of `XLRMR` (see section 6).

Tags: **[V]** = read from the carved bytes in this session. **[I]** = inferred, not proven.

---

## 1. Where the code is, and which image

- The frame building is **not in XROUT**. It is in the **XMSG kernel**, segment
  `076-S3XMK` (L-VSX-500 carve, load base `120000` octal, 24 pages), in the routine `XHSTR`
  ("HDLC start transmitter"). File:
  `tools/sintran-segment-carver/versions/L-VSX-500/segments/076-S3XMK.bin`.
- Symbols: `SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT` (octal).
  `XHSTR=143630`, `XHLNK=140575`, `XHLIF=142706`, `XHLBR=143313`, `XHUTL=143403`, `LDFIL=144037`.
- **Base check [V].** `XHSTR` at `143630` starts with `146145 RADD CLD SL DA` / `004376 STA -2`,
  the normal prologue, and right after its state dispatch sits a 6-entry jump table whose
  entries line up exactly with the link states `XLDED..XLKIL` (section 2). `XHLNK`'s pointer pool
  at `140664-140677` holds `XHLIF 142706`, `XHLBR 143313`, `XHUTL 143403`, `XHCTO 143566` and
  `XHSTR 143630` - five symbol values found together as call pointers.
- **Version check [V].** The 8-word sequence at `143654-143663` is also in the "save" copy
  `074-S3SXMK` at `143654`, and in `SINTRAN/XMSG/XMSG-KERNEL-L03.BPUN` (loaded with
  `bpun_load.py`) at `143645` - the same code, 7 words lower in that older build.
- Disassembled with `nd100-dis -a -o -b 0120000` on the byte-swapped carve.
- **XROUT (`077-S3XROU`, base 0 [V]: agrees with the `XMSG-XROUT-L03.BPUN` load base 0 and with
  L07 symbols such as `QLKIN=013052`).** Its candidate stores are NOT the A/C field:
  - `013134 006023 STA ,X 23` is in `QLKIN` with `X` = link block (`LDX ,B -132`), so it is
    `XLDRA` (link word 23 = DCB restart address), not `XDHAC`.
  - `014665 006023 STA ,X 23` and `014554 006015 STA ,X 15` are in `QNSIN` (network server /
    gateway init) on a link block: `XLNTM` and `XLNRB`, which share those offsets.
  - `021734 006023 STA ,X 23` has `X` = `M[021771]` = `120200` (`XXBAS`, kernel base area).
  - `013061 002015 STZ ,X 15` in `QLKIN` is `XLRMR := 0` at link init.
  - XROUT has no `,X 52` / `,B 52` store into a link block at all.

Structure offsets used below (from `SINTRAN/XMSG/XMSG-POFTABS-L03.SYMB`, cross-checked against
the L07 symbol list): link block `XLSTA=1`, `XLSTT=2`, `XLRFM=10`, `XLRRQ=12`, `XLRVR=14`,
`XLRMR=15`, `XLTIT=22`, `XLTTL=35` (DMA list), `XLTAC=52`, `XLTLS=54` (8 sent-frame pointers),
`XLTFR=64`, `XLTVS=65`, `XLTVA=66`, `XLTTI=70`, `XLTTM=71`, `XLTNO=72`; XD block `XDHAC=23`.
Link status bits: `XL5TX=0`, `XL5NW=4`, `XL5SR=5`.

In `XHSTR`, **B = the link block (XL)**; X is used for indexes and for the XD block.

---

## 2. Instruction sequence, `XHSTR` (segment 076-S3XMK)

```
143630  146145  RADD CLD SL DA       ; prologue
143631  004376  STA -2
143632  044401  LDA ,B 1             ; XLSTA
143633  174005  BSET ZRO 0 DA        ; clear XL5TX (transmit trigger)
143634  004401  STA ,B 1
143635  044402  LDA ,B 2             ; XLSTT = link state
143636  146052  RADD SA DP           ; jump into the table below by state
143637  124006  JMP -> 143645        ; 0 XLDED  -> exit
143640  124005  JMP -> 143645        ; 1 XLINI  -> exit
143641  124005  JMP -> 143646        ; 2 XLCAL  -> SABM
143642  124010  JMP -> 143652        ; 3 XLCON  -> UA
143643  124011  JMP -> 143654        ; 4 XLRUN  -> RR / REJ / I-frame
143644  124001  JMP -> 143645        ; 5 XLKIL  -> exit

; --- XLCAL: SABM ---
143646  044471  LDA ,B 71            ; XLTTM
143647  004470  STA ,B 70            ; XLTTI := timeout
143650  170477  SAA 77               ; control = 077 octal = 0x3F (SABM, P=1)
143651  124053  JMP -> 143724
; --- XLCON: UA ---
143652  170563  SAA 163              ; control = 163 octal = 0x73 (UA, F=1)
143653  124051  JMP -> 143724

; --- XLRUN: build the window + N(R) part in D ---
143654  044415  LDA ,B 15            ; A := XLRMR
143655  172777  AAA -1               ; A := XLRMR - 1
143656  130002  JAP -> 143660        ; if A >= 0 keep it
143657  146105  RADD CLD 0 DA        ; else A := 0
143660  070062  AND 62               ; A &= M[143742] = 000007
143661  156404  SHA ZIN 4            ; A <<= 4
143662  074414  ORA ,B 14            ; A |= XLRVR  (V(R), 0..7)
143663  156405  SHA ZIN 5            ; A <<= 5   -> window in bits 9-11, V(R) in bits 5-7
143664  146151  RADD CLD SA DD       ; D := A
143665  054465  LDX ,B 65            ; X := XLTVS
143666  052454  LDT ,X ,B 54         ; T := XLTLS[XLTVS] (XD block of the next I-frame)
143667  045054  LDA I 54             ; trace flag (M[M[143743]] = M[120445] XTRFL)
143670  131004  JAZ -> 143674
143671..143673                       ; trace call when tracing is on
143674  044401  LDA ,B 1             ; XLSTA
143675  175055  BSKP ZRO 50 DA       ; bit 5 = XL5SR (send REJ)?
143676  124010  JMP -> 143706        ;   set: go send REJ
143677  044464  LDA ,B 64            ; XLTFR
143700  140057  SKP IF DX EQL SA     ; XLTVS == XLTFR (nothing new to send)?
143701  124047  JMP -> 143750        ;   no: send an I-frame
143702  044452  LDA ,B 52            ; old XLTAC
143703  070323  AND -55              ; &= M[143626] = 077360
143704  142015  SKP IF DA UEQ SD     ; window or N(R) changed since the last frame?
143705  125322  JMP I -> exit        ;   no: send nothing
143706  044401  LDA ,B 1
143707  175245  BSKP ONE 40 DA       ; bit 4 = XL5NW (wait for network layer)
143710  124004  JMP -> 143714
143711..143713                       ;   set: call out and exit, no RR now
143714  175255  BSKP ONE 50 DA       ; XL5SR?
143715  124005  JMP -> 143722
143716  174055  BSET ZRO 50 DA       ;   clear XL5SR
143717  004401  STA ,B 1
143720  170411  SAA 11               ;   control type = 011 = REJ
143721  124002  JMP -> 143723
143722  170401  SAA 1                ; control type = 001 = RR
143723  145415  RORA SD DA           ; A |= D  (window + N(R))

; --- common bubble-frame store (SABM, UA, RR, REJ) ---
143724  174305  BSET ONE 100 DA      ; set bit 8 = address bit 0
143725  004452  STA ,B 52            ; XLTAC := A/C word
143726  171004  SAT 4
143727  146161  RADD CLD ST DD       ; D := 4 (byte count: A/C + XLTID)
143730  044016  LDA 16               ; A := M[143746] = 002001 (DMA element key)
143731  171400  SAX 0
143732  022435  STD ,X ,B 35         ; XLTTL[0..1] := 002001, 4
143733  044014  LDA 14               ; A := M[143747] = 000052
143734  146035  RADD SB DA           ; A := address of XLTAC
143735  171403  SAX 3
143736  006435  STA ,X ,B 35         ; XLTTL[3] := &XLTAC
...

; --- I-frame ---
143750  146575  RADD AD1 CLD SX DA   ; A := XLTVS + 1
143751  070054  AND 54               ; &= M[144025] = 000007
143752  004465  STA ,B 65            ; XLTVS := (XLTVS + 1) & 7
143753  044471  LDA ,B 71
143754  004470  STA ,B 70            ; restart timer
143755  146175  RADD CLD SX DA       ; A := old XLTVS = N(S)
143756  156401  SHA ZIN 1            ; A := N(S) << 1  (bit 0 = 0: I-frame)
143757  145415  RORA SD DA           ; A |= D  (window + N(R))
143760  074046  ORA 46               ; A |= M[144026] = 000400 (address bit 0)
143761  146167  RADD CLD ST DX       ; X := T = the XD block
143762  006023  STA ,X 23            ; XDHAC := A/C word
143763  004452  STA ,B 52            ; XLTAC := same word (kept for the RR test at 143702)
143764..143767                       ; XLTNO += 1 (double word)
143770  135037  JPL I 37             ; call LDFIL (M[144027] = 144037): build DMA list from XD
...
144003  173774  AAX -4
144004  046435  LDA ,X ,B 35
144005  074025  ORA 25               ; |= M[144032] = 000002 on the last DMA element key
144006  006435  STA ,X ,B 35
144007  175206  BSKP ONE 0 DT        ; T = total frame byte count from LDFIL; odd?
144010  124006  JMP -> 144016
144011  171403  SAX 3
144012  056435  LDX ,X ,B 35         ; X := XLTTL[3] = &XDHAC (first DMA element address)
144013  046000  LDA ,X 0
144014  174375  BSET ONE 170 DA      ; set bit 15 = 0x80 of the address byte
144015  006000  STA ,X 0             ; XDHAC |= 100000
```

Every P-relative literal named above was read from the listing at the computed address:
`143742=000007`, `143626=077360`, `143746=002001`, `143747=000052`, `144025=000007`,
`144026=000400`, `144032=000002`, `144027=144037` (`LDFIL`). `BSET`/`BSKP` bit fields are printed
as bit x 8 (`100` = bit 8, `170` = bit 15, `50` = bit 5, `40` = bit 4).

`LDFIL` (`144037`) starts the I-frame DMA list with key `002001`, byte count 20 octal and the
address of `XDHAC` (`144050 SAA 23` / `RADD SX DA` / `STA ,B 3`), then adds the XD block's
buffer 1 and buffer 2 if their lengths (`XD` words 15 and 20) are above zero, and returns the
total byte count in T.

---

## 3. The rule, read off the code

The 16-bit A/C word is address byte (high) and control byte (low).

| Frame | A/C word built | Address byte |
|---|---|---|
| SABM (state XLCAL) | `000400 OR 077` = `000477` | `0x01` |
| UA (state XLCON) | `000400 OR 163` = `000563` | `0x01` |
| RR | `(w << 9) OR 000400 OR (V(R) << 5) OR 001` | `(w << 1) OR 1` |
| REJ | same, with `011` | `(w << 1) OR 1` |
| I-frame | `(w << 9) OR 000400 OR (V(R) << 5) OR (N(S) << 1)` | `(w << 1) OR 1`, plus `0x80` if the total byte count is odd |

with **`w = max(XLRMR - 1, 0) AND 7`**.

Examples: `XLRMR=5` gives `w=4`, address `0x09`; an RR with V(R)=0 is `004401` octal, the value
given in the brief. `XLRMR=4` gives `0x07`, `3` gives `0x05`, `2` gives `0x03`, `1` or `0` gives
`0x01`.

Side facts the same code shows [V]:
- P/F is always 0 on RR, REJ and I-frames from this routine; 1 only on SABM/UA.
- When there is nothing new to send and REJ is not pending, an RR is only sent if the window or
  N(R) differs from the last A/C word sent (mask `077360` = address bits 1-6, P/F and N(R); it
  leaves out the 0x80 bit, address bit 0 and the frame type).
- The 0x80 bit is set only in the XD block copy (`XDHAC`), after `XLTAC` was saved, and only when
  `LDFIL`'s total byte count is odd. Bubble frames (RR/REJ/SABM/UA) are always 4 bytes, so they
  never get it.
- DISC, DM and FRMR are **not** built in `XHSTR`; this carve does not show where they come from.

---

## 4. How XLRMR moves [V]

Link handler `XHLNK` (`140575`) calls, in this order on each pass: `XHLIF` (`140630`), `XHLBR`
(`140636`), then later `XHUTL`, `XHCTO`, and `XHSTR` (`140662`, only when `XL5TX` is set and the
transmitter word `XLTIT` is negative).

- **Down by 1 per received frame** - `XHLIF`:
  ```
  142711  054412  LDX ,B 12     ; next XD block from XLRRQ (frames back from the driver)
  ...
  142717  044415  LDA ,B 15
  142720  172777  AAA -1
  142721  004415  STA ,B 15     ; XLRMR := XLRMR - 1
  142722  130003  JAP -> 142725 ; negative -> error call at 142723
  ```
- **Up by 1 per empty buffer given to the receiver** - `XHLBR`: takes XD blocks off `XLRFM`
  (link word 10, "Empty XD-Blocks returned from network layer or other links"), hands each to
  the driver, then
  ```
  143332  040415  MIN ,B 15     ; XLRMR := XLRMR + 1
  ```
- **Zero at link init** - XROUT `QLKIN`, `013061 002015 STZ ,X 15`.

So the window shrinks by one for every received frame whose XD block has not yet come back on
`XLRFM`.

---

## 5. Against the measured traffic

- 0x09 most of the time = all receive buffers queued (`XLRMR=5`, `w=4`). Rule [V]; the count 5
  is [I], see section 6.
- 0x07 on the ACK/RR sent right after an I-frame: `XHLIF` has taken one buffer off (`XLRMR=4`)
  and it is not yet back when `XHSTR` builds the reply. The code allows this; **that the XD block
  is still upstream at that moment is [I]**, not traced.
- Never above 0x09: the code allows up to 0x0F (`AND 7`); the ceiling 0x09 comes from how many
  receive buffers exist per link, not from this routine.
- 0x80 on odd lengths: shown at `144007-144015`.
- The lean toward odd N(S) on 0x07 frames: **not explained by this code** (no N(S) term in the
  address).

---

## 6. Not shown by this carve

- **[I]** that the number of receive XD blocks per link is `X4NBF` (default 5,
  `SINTRAN/XMSG/XMSG-SYS-DEF-L.SYMB:44`), which would cap `XLRMR` at 5. The allocation code was
  not traced. The measured ceiling of 0x09 agrees with it.
- What the routine called at `143711` does when `XL5NW` is set (RR held back while waiting for
  the network layer).
- Where DISC, DM and FRMR A/C words are built.
- What the key bit `000002` that `144005` ORs into the last DMA element means to the HDLC driver.

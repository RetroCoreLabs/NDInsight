# XMSG field inventory: every field on the link, and how well it is known

One row for each field of the frames that XMSG sends over HDLC. What a field is for is told in [XMSG-PROTOCOL.md](XMSG-PROTOCOL.md); this page
tells where the knowledge comes from.

| Status | Means |
|---|---|
| **CARVED** | the kernel's symbol table or its code says it |
| **WIRE** | seen in the same way in all captured traffic, but nothing in the kernel tells what it means |
| **UNKNOWN** | not understood |

The counts are from the HDLC captures in [captures/ARCHIVE-2026-07/](captures/ARCHIVE-2026-07/). Addresses are of the kernel
`XMSG-KERNEL-L03`, in octal.

## 1. A frame

| Bytes | Part |
|---|---|
| 0-13 | SINTRAN header, 7 words |
| 14-27 | transported header, 7 words |
| 28- | body |

An acknowledgement and some other frames have only the first part. In a message of two fragments, the second has no transported header
(section 5).

## 2. LAPB layer

| Field | Status | Note |
|---|---|---|
| Address | WIRE | `0x01` link management, `0x09` data, `0x89` data of odd length (bit `0x80`). `0x07` on some acknowledgements: UNKNOWN |
| Control | WIRE | mod-8 I/S/U; the kind of S frame is in `control & 0x0F` |
| FCS | WIRE | CRC-16 `0x8408`, residue `0xF0B8` |

## 3. SINTRAN header: seven words

```
21 13 | 00 0e | 00 64 | 00 66 | 03 d3 | 00 80 | d9 c1
 w0      w1      w2      w3      w4      w5      w6
markers subtype dest    src     Flags1  Flags2  ProtoID:Counter
```

| Word | Bytes | Field | Status | Note |
|---|---|---|---|---|
| 0 | 0-1 | marker | WIRE | `21 13`; `21 12` on a frame that was relayed; `21 FE` and `21 FD` on a refused initialisation (section 6). Why `0x21` is UNKNOWN |
| 1 | 2-3 | subtype | WIRE | `0x03` acknowledgement, `0x07` network error, `0x0A` and `0x0C` the two fragments of a long message, `0x0E` data, `0x13` and `0x19` reachability, `0x17` refused initialisation. Always below `0x100`; the high byte is not a field of its own |
| 2 | 4-5 | destination system | WIRE | |
| 3 | 6-7 | source system | WIRE | the system that made the frame, not the neighbour on the link |
| 4 | 8-9 | Flags 1, sequence number | CARVED | `XMSEQ`, section 3.1 |
| 5 | 10-11 | Flags 2 | CARVED | a copy of `XMCSM`, section 4.1. In a second fragment: where it belongs in the message |
| 6 | 12-13 | checksum | CARVED | ones-complement sum over the other six words: `w6 = ~sum(w0..w5)` with the carry added in. Right on all 3595 frames. [XMSG-HEADER-WORD6-IS-A-CHECKSUM-2026-07-31.md](XMSG-HEADER-WORD6-IS-A-CHECKSUM-2026-07-31.md) |

An acknowledgement is a header only: `21 13 | 00 03 | 0066 | 0064 | 03d3 | 0001 | da 4b`. Its last byte is the low half of the checksum, not
data. `XSACK` (140076) sets the `0x03` bit by bit in a register.

The code that puts this header together was not found in the XMSG kernel or in XROUT. Neither image holds `0x2113` or `0x2112`
(`020423`, `020422` octal). The kernel builds the transported header (section 4) and hands the message on.

### 3.1 Flags 1 counts to 0x7FFF

```
134004  LDA ,B 154        ; A := XMSEQ            (0o154 - the datagram sequence)
134005  JAP -> 134013     ; already assigned -> skip
134006  LDATX 4           ; A := phys[X+4]        the per-link counter
134007  STA ,B 154        ; XMSEQ := pre-increment value  <- THIS message's sequence
134010  AAA 1             ; A += 1
134011  AND 54            ; A &= 077777           <- FIFTEEN-bit mask (constant at 134065)
134012  STATX 4           ; phys[X+4] := A        write the counter back
134013  LDA ,B 144        ; A := XMSIZ
134014  STA ,B 142        ; XMCSM := XMSIZ
134015  LDATX 7           ; A := phys[X+7]        <- THE FLAG WORD
```

The message gets the value from before the increment, and only once. The mask is the constant `077777` at 134065, so the number goes from
`0x7FFF` to 0. No capture shows that; the highest number in the captures is `0x03D4`. Reachability frames have `0xFFFF`, which is not a count.

The counter is in a block for the other system. It is described, with the captures of three machines, in
[captures/TRIO-SEQUENCE-2026-08-11/FINDINGS.md](captures/TRIO-SEQUENCE-2026-08-11/FINDINGS.md).

## 4. Transported header: seven words

From `SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT`:

| Symbol | Octal | Word | Bytes | Status | Meaning |
|---|---|---|---|---|---|
| `XMTHD` | 134 | 0 | 14-15 | CARVED | header type, `0x2100` (constant `020400` at 134054, stored at 133730) |
| `XMSTA` | 135 | 1 | 16-17 | CARVED | low byte: state of the message (`5M*`); high byte: send options (`XF*`) |
| `XMDSY` | 136 | 2 | 18-19 | CARVED | destination system |
| `XMDPT` | 137 | 3 | 20-21 | CARVED | destination port word: port << 7, plus 7 random bits (`5PSHZ=7`, `5PMS1=177`) |
| `XMSSY` | 140 | 4 | 22-23 | CARVED | source system |
| `XMSPT` | 141 | 5 | 24-25 | CARVED | source port word |
| `XMCSM` | 142 | 6 | 26-27 | CARVED | size or checksum, section 4.1 |

`XM5HE=7` (words) and `XM5HL=16` octal (14 bytes) give the length. `XMLEN` (147) is five words further on and is not sent; it is the length
that the kernel uses for its own checksum. Bytes 28-31 are the first words of the body (`0x07F0`, `0x07D2` ... for file access, `0x0041` XSLET,
`0x014B` XSGSY, `0x0100` XRSOK).

### 4.1 `XMCSM`

The symbol list says *"datagram checksum; if not checksum, then message size"*, and the code does that:

```
134013  LDA ,B 144        ; A := XMSIZ
134014  STA ,B 142        ; XMCSM := XMSIZ          <- stores the SIZE; this is the default
134015  LDATX
134016  BSKP ONE 110 DA   ; flag bit test
134017  JMP  -> 134034    ;   clear -> keep the size, done
134021  BSKP ONE 120 DA   ; second flag bit test
134022  JMP  -> 134034    ;   clear -> keep the size, done
134024  LDA ,B 135        ; A := XMSTA
134025  STA -104          ; save XMSTA
134026  STZ ,B 135        ; XMSTA := 0
134027  STZ ,B 142        ; XMCSM := 0              <- zero the field before computing
134030  JPL  I 36         ; -> mem[134066] = 137335
134031  STA ,B 142        ; XMCSM := result         <- stores the CHECKSUM instead
134032  LDA -111
134033  STA ,B 135        ; XMSTA restored
```

`XMSIZ` is 144, `XMSTA` 135 and `XMCSM` 142. The listing prints the bit number times 8 in octal: `110` is bit 9 and `120` is bit 10. Each
`BSKP` jumps over the next instruction when its bit is set. So **the size is the normal case, and a checksum is made only when bits 9 and 10 of
a word are both set**. The word is at `X+7` in the same block in physical memory that has the sequence counter at `X+4`. So it belongs to
the link or the route, not to the message. What the block is called and what the two bits mean is not known.

The checksum is a ones-complement sum over the data, `XMLEN` bytes long, at 137335:

```
137337  LDT ,B 145        ; T := XMDAB   data buffer address
137340  LDX ,B 146        ; X := XMDAW
137341  LDA ,B 147        ; A := XMLEN   the LENGTH
137342  SHA ZIN SHR 1     ; A >>= 1      bytes -> words
137343  RADD CLD SA DL    ; L := word count
137344  RADD CLD 0 DD     ; D := 0       accumulator
137345  SKP IF DL UEQ 0   ; while L != 0
137347  LDATX             ;   A := mem[X+T]
137350  RADD SA DD        ;   D += A
137351  RADD ADC CLD SD DD;   D += carry            <- END-AROUND CARRY
137352  AAX 1             ;   X++
137353  RADD CM1 0 DL     ;   L--
137354  JMP -> 137345
137355  BSKP ONE SSM      ; odd-length tail, masked with AND 21
```

In the captures `XMCSM` is always the same as Flags 2. On data frames it is either the length of the body, or one of a few constants:
`0x0008`, `0x0064`, `0x0080`, `0x0100`, `0x0108`, `0x0400`, `0x0406`. These do not change with the length of the body and are the size of
the message buffer (`XMSIZ`). A checksum was not seen.

## 5. Subtypes `0x0A` and `0x0C`: one message in two frames

A message that does not fit in a frame goes as two, with the same Flags 1:

| | first, `0x0A` | second, `0x0C` |
|---|---|---|
| bytes, without LAPB | 622 | 450 |
| Flags 2 | `0x0406` = 1030, the length of the whole message | `0x0252` = 594, where this part begins |
| headers | both, 28 bytes | SINTRAN header only, 14 bytes |
| data | 594 bytes | 436 bytes |

594 + 436 = 1030. In the four file transfers of the folder the two kinds alternate without exception. The text is ND ASCII with parity:

```
c5 53 56 41 d2 bd 30 30 b7 b1 36 35   ->  "ESVAR=007165"
53 cc 41 4b 4b bd 30 30 30 b2 30 30   ->  "SLAKK=000200"
```

See also [FA-READ-FRAMING-CARVED-2026-08-10.md](FA-READ-FRAMING-CARVED-2026-08-10.md), where the message has 1032 bytes.

## 6. Marker `21 FE` and `21 FD`

Header-only frames with subtype `0x17`, Flags 1 `0xFFFF` and Flags 2 `0xFFFD`. In `li-rout-102-tree.pcapng`, from system 103:

```
21 fe 00 17 0066 0067 ffff fffd dd   + one trailing byte 0x1F
21 fd 00 17 0066 0067 ffff fffd dd   + one trailing byte 0x20
```

Their checksum is right. SINTRAN calls them INNAK: [SUBTYPE-17-INIT-REJECT-2026-08-07.md](SUBTYPE-17-INIT-REJECT-2026-08-07.md). What the
second marker byte says is not known.

## 7. Not known

- What decides whether `XMCSM` is a size or a checksum: bits 9 and 10 of the word at `X+7` (section 4.1).
- What the second marker byte `0xFD` / `0xFE` means, and why the first is `0x21`.
- LAPB address `0x07` on some acknowledgements.
- Which program builds the SINTRAN header.

## 8. Reading the kernel file

`XMSG-KERNEL-L03.BPUN` has to be made into a flat image first. `nd100-dis` does not know this kind of BPUN file and reads it as raw data
(23833 words, where the loader places 23551):

```
python bpun2raw.py XMSG-KERNEL-L03.BPUN kernel-l03.bin      # uses tools/bpun_load.py
nd100-dis -a -b 40960 -s <offset> -n <count> kernel-l03.bin
```

`-b` and `-s` take decimal numbers: base 120000 octal is `-b 40960`, and an address `A` is `-s (A - 120000 octal)`. `-b 120000` goes round at
65536 and every address is wrong. As a check, `-b 40960 -s 4653` shows `ZCRMG` at 131055.

A search for a constant finds instructions too: `020400`, the `0x2100` of the header, is also `STD 0,B`. Of six hits in the kernel only the one
at 134054 is the constant, loaded by `LDA 125` at 133727. Useful addresses: `XSFOR` 137560, `XSCTR` 137562, `XSDGM` 137601 (send
datagram), `XSACK` 140076, `ZDCHN` 122204.

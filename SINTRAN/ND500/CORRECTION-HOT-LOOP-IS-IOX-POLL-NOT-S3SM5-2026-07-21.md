# The control-store load loop in 030-S3SM5, word by word

The part of `030-S3SM5` (SINTRAN III L) that reads the microcode file and writes it to the ND-500, as seen running at the word addresses 0xDA40-0xDAB7 (155100B-155267B), with the words in hex. What the loop does, step by step, is in
[CARVE-S3SM5-CSLOAD-VERIFY-LOOP-2026-07-21.md](CARVE-S3SM5-CSLOAD-VERIFY-LOOP-2026-07-21.md).

**Where it comes from.** An instruction trace of SINTRAN III L while it loaded the control store, on the RetroCore emulator. The words were compared with `tools/sintran-segment-carver/versions/L-VSX-500/segments/030-S3SM5.bin`.

---

## 1. Checking that the running code is this segment

Several segments can lie at the same virtual address, so an address in a trace does not tell which segment runs. The words do. File byte = (address - 0x4000) * 2, big-endian:

| Address | Word, in the trace and in the `.bin` | Instruction |
|---|---|---|
| 0xDA50 (155120B) | `0xD64F` (153117B) | `MON 117B`, RFILE |
| 0xDAAD (155255B) | `0xD10D` (150415B) | `IOXT` |
| 0xDAB3 (155263B) | `0xBA14` (135024B) | `JPL I *0x14` |
| 0xDAC8 (155310B) | `0xCC7E` (146176B) | `COPY SX DT` |
| 0xDACA (155312B) | `0xD10D` (150415B) | `IOXT` |

The same words are in `re/030-S3SM5.dis`. The `.bin` must be byte-swapped before `nd100-dis` reads it (see [CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md](CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md) section 1); without the swap 155120B comes out as
`LDA I ,B ,X -52`.

## 2. The listing

Numbers are hex.

```
0xDA40 09EC  STA -0x14,B
0xDA41 4986  LDA -0x7A,B        ; A := blocks left [B-7A]
0xDA42 F201  SAT 0x1
0xDA43 C035  SKP IF DA EQL ST
0xDA44 A803  JMP *0x3 -> 0xDA47
0xDA47 4855  LDA *0x55
0xDA48 0988  STA -0x78,B
0xDA49 4980  LDA -0x80,B
0xDA4A 098B  STA -0x75,B
0xDA4B BA52  JPL I *0x52        ; call (via pointer)
0xDA4D BA51  JPL I *0x51        ; call
0xDA4F 49F6  LDA -0xA,B
0xDA50 D64F  MON 0x4F           ; MON 117B = RFILE
0xDA51 C005  SKP IF DA EQL 0
0xDA53 4984  LDA -0x7C,B
0xDA54 B327  JAF 0x27 -> 0xDA7B ; if [B-7C] is not 0
0xDA55 F308  SAX 0x8
0xDA56 4E4A  LDA ,X I *0x4A
0xDA57 59D2  LDX -0x2E,B        ; X := interface datafield [B-2E]
0xDA58 0CF9  STA -0x7,X
0xDA59 CC69  COPY SA DD
0xDA5A 0410  STZ 0x10,X
0xDA5B 5046  LDT *0x46
0xDA5C C335  SKP IF DA MGRE ST
0xDA5E 5044  LDT *0x44
0xDA5F C735  SKP IF DA MLST ST
0xDA61 F202  SAT 0x2
0xDA62 A802  JMP *0x2
0xDA64 59D2  LDX -0x2E,B
0xDA65 4C17  LDA 0x17,X
0xDA66 703D  AND *0x3D
0xDA67 CB35  RORA ST DA
0xDA68 0C17  STA 0x17,X
0xDA69 CC45  RCLR DA
0xDA6A F264  SAT 0x64           ; T := 100
0xDA6B C3B0  RDIV ST            ; divide by 100
0xDA6C 5038  LDT *0x38
0xDA6D C32E  SKP IF DT MGRE SA
0xDA6E A804  JMP *0x4
0xDA72 CC46  RCLR DT
0xDA73 F886  BSET ONE 0 DT
0xDA74 A802  JMP *0x2
0xDA76 59D2  LDX -0x2E,B
0xDA77 4CF8  LDA -0x8,X
0xDA78 F805  BSET ZRO 0 DA
0xDA79 CB35  RORA ST DA
0xDA7A 0CF8  STA -0x8,X
0xDA7B 4986  LDA -0x7A,B        ; A := blocks left
0xDA7C F5FF  AAA -0x1           ; one block less
0xDA7D 0986  STA -0x7A,B
0xDA7E 5985  LDX -0x7B,B
0xDA7F 4826  LDA *0x26
0xDA80 0989  STA -0x77,B
0xDA81 498B  LDA -0x75,B
0xDA82 BA24  JPL I *0x24
0xDA83 F1F7  SAA -0x9
0xDA84 098A  STA -0x76,B
0xDA85 5188  LDT -0x78,B
0xDA86 C037  SKP IF DX EQL ST
0xDA87 A820  JMP *0x20 -> 0xDAA7
0xDAA7 CC79  COPY SX DD
0xDAA8 4E1E  LDA ,X I *0x1E
0xDAA9 59D2  LDX -0x2E,B
0xDAAA 54FD  LDT -0x3,X         ; T := [X-3], IOX base of the 3022
0xDAAB CC77  COPY ST DX
0xDAAC F60B  AAT 0xB            ; + 13B = LDAT5
0xDAAD D10D  IOXT               ; write the data word
0xDAAE F101  SAA 0x1
0xDAAF BA18  JPL I *0x18
0xDAB0 F108  SAA 0x8
0xDAB1 BA16  JPL I *0x16        ; call the write routine (0xDAC8)
0xDAB2 F105  SAA 0x5
0xDAB3 BA14  JPL I *0x14
0xDAB4 4977  LDA -0x77,B
0xDAB5 CC7D  COPY SX DT
0xDAB6 F60B  AAT 0xB
0xDAB7 D10D  IOXT               ; IOX[T]
```

# Linker B01: how an error number is printed, and the "segment used" check (error 42)

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

The linker shows an error as `*** <text> (SSI:NN)`. Both numbers come from **one** error word.

## 1. One word, two octal numbers [V]

**`B0035C88`** (`ents $0x118`) is the error reporter. Its argument (`b.0x30`, passed as `r.0x30`) is the error word. The first number is the word DIV 64, the second the word MOD 64, both in octal:

```
B003604F: w move $0xE,r.0x14          ; output op
B0036052: b.0x104:=$0x48 b.0x100:=$0x45  ; line columns 0x45..0x48 (4 chars)
B003606D: w3 := b.0x30                ; THE ERROR WORD
B003606F: w3 / $0x40                  ; DIV 64
B0036079: call B00403B8               ; format number into the line
B0036094: w move $0xE,r.0x14
B0036097: b.0x104:=$0x4B b.0x100:=$0x4A  ; columns 0x4A..0x4B (2 chars)
B00360B2: w3 div4 b.0x30,$0x40,r4    ; MOD 64      (FC 7E 4C CD 40 D3)
B00360BF: call B00403B8
```

| Word | Calculation | Shown |
|---|---|---|
| 0x906A (as a signed half word -28566) | 64 * (-447) + 42 | `(-677:52)` |
| 0xB61 | 64 * 45 + 33 | `(0055:41)` |
| 0x9000 | 64 * (-448) | `(-700:00)` |

The template ` (0000:00) ` is at `0xB0049BD0` (file 0xA13D0), its descriptor at `0xB0049BDC`; it is added at `B0036031`. The number of the subsystem (SSI) and the code are described in ND-860289-2 (line 519).

**The text** is looked up in a message file: `B0035E31` takes the pending text (`w swap $0xB0049B6C,r1`, `52 C4 B0 04 9B 6C D0`), `B0035E5D` calls `B003ABAF`, the result flag goes to `0xB0048CE4`. Text found: printed by `B0040BB1`, then `B0035EAA` calls `B004C95B`. Not found: `B0035EC3` calls `B004C95B` with the language string "EN"
(`0xB0049BAC`, file 0xA13A8). `B004C95B` copies the 13-character name `UE-ERMSG-EN-C` (`0xB00542F0`, file 0xABAF0; copy at `B004C961`), puts the language in characters 9-10 and calls `B004C9C1`, which makes MON 143B (RSIO, `B004CA35`) and MON 257B (FOPEN, `B004CA76`). Without the message file the text is blank.

## 2. Where the word comes from: `B0015B3F` [V]

```
B0015B45: h1 =: b.0x54 / b.0x56      ; save raw code (halfword)
B0015B4C: comp 3 -> silent; comp 0x12 -> silent (ret)
B0015B57: comp 0xB6 -> replace with 0x494
B0015B71: h comp2 b.0x56,$0x3E8      ; >= 1000 -> internal-code path
B0015B7A: comp 0x3E7 (=999)          ; 999 = "already reported" -> skip
B0015B91: h wconv b.0x56,r1          ; sign-extend halfword
B0015B96: w1 =: r.0x30 ; call B0035C88   ; direct path: report raw code
```

Two of the six calls of `B0035C88` first move the code to another base:

```
B0015E07: h1 := b.0x56 ; - $0x442 ; - $0x1     ; code - 0x443
B0015E12: h wconv r1,r2
B0015E16: w2 + $0xB002C5DC                     ; + base in memory (0 in the file, set at run time)
B0015E1C: w2 =: r.0x30 ; B0015E1E: call B0035C88
```

(the same at `B0015F06`-`B0015F1D`). In a run on the nd500x emulator `mem[0xB002C5DC]` was **0x497**, so shown word = code + 0x54, and code **0x9016** ("parameter too long") came out as 0x906A = `(-677:52)`. The -677 is therefore a product of that addition and does not name a subsystem. The cell is saved and put back at `B0013DE8`/`B0013E0D`, `B00157D0`/`B00157EC` and `B0016142`.

After a report the code 0x3E7 (999) is raised, so that the error is not printed twice.

## 3. The LOAD command [V]

Two equal routines, **`B00163FD`** and **`B00165FC`** (`ents $0x6A0`), ask for "File name" with the default type `:NRF` (descriptors `0xB0035CFC`/`0xB0035D08` used at `B0016458`, `0xB0035D24`/`0xB0035D30` at `B0016657`; the strings are at file 0x8D4EC, 0x8D4F5, 0x8D514 and 0x8D51D). They collect up to 23 names of 65 characters and then call **`B0019914`** for each:

```
B0019914: syntax check B00026A2 (bad -> 0x494)
B001993E: open via B000061B(name, ":NRF" desc 0xB0036058, mode) ; file number -> halfword global 0xB00272FA
B00199EC+: B0005358, B0000876 (MON 62B RMAX wrapper), B000074E,
          then NRF processing B0020616 / B001D6CF / B001CE27
B0019960: local error handler: reports the code via B0015B3F, closes the NRF file and returns -
          one bad file does not stop the list
```

The error handler of LOAD itself (`B0016405`, `B0016604`) accepts 0x9011 and passes everything else on (`B0016446`).

## 4. Error 42: a segment that is not marked "used" [V]

Internal code **0x46D** (= 0x443 + 42) is raised at two places: `B001735E` in `B0016D4F` (command family `B0017CEE`, default type `:SEG`) and `B00185D2` in `B0018289` (called from `B0018637`, `B0018681` and `B00186BC`); bytes `08 CE 04 6D`. The test:

```
B00172F1: r := b.0x138            ; domain context struct
B00172F5: w2 laddr r.0x10         ; descriptor of the segment-descriptor array
B00172FD: by rladdr @b.0x150+     ; current descriptor record
B0017302: by4 := r.0xA            ; ATT byte +2 (bits 15..8 of ATT word)
B0017305: by4 and $0x20           ; bit 13 of ATT = "Segment used"   (FC 92/93 CD 20)
B0017309: if = go $0x30           ; CLEAR -> B0017339 = error block
B0017339..B001735E: r.0x14 := 65-char name buffer b.0x61 ; h1 := $0x46D ;
          call B0015B3F ; close fd 0xB0025470 ; w1 := $0x3E7 ; retk
```

The program part and the data part of a segment descriptor are each 0x1C = 28 bytes (`B0016F5B`, `B0017251`, `B001729B`), as in ND-860289-2 p.249 (LB, SZ, ATT, FLA, FUA, AFA 4 bytes each, MINP/MAXP 4). Bit 13 of ATT is "Segment used" (p.256; that the manual counts from bit 0 = lowest is [I]; SEGTABDISP is on p.257). The same test is at
`B0017237`-`B001725F` and, in the second routine, at `B0018540`-`B001854B` and `B001857B`-`B0018586`. The domain structure used by `B0016D4F` is at `0xB001845C`.

`B0015B3F` is also called with codes from a table (`0xB0001204`, `B0016FCC`), so these may not be the only places that give error 42. Manual example of a basic LOAD with `P01`/`D01`: p.157.

## 5. Base of the data part

The record of the first basic command holds the pointer `0xB00314F4`, and the string `CLOSE` is at file offset 0x88CF4: offset = address - 0xB0000000 + 0x57800. With 0x58000 every read is 0x800 bytes too far.

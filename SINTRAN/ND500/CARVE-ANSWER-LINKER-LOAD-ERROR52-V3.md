# Linker B01: the routine that reads one parameter (`B003472C`) and its error codes 0x9011-0x9016

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

Nearly every question the linker asks goes through one routine, **`B003472C`** (about 100 calls, the first at `B00041BD`). If the answer is longer than the field it gives code **0x9016**, "parameter too long". During `LOAD` that is a file name of more than 64 characters; it has nothing to do with the domain.

## 1. Arguments

`ents $0x1F0` (`B8 CF 00 00 01 F0`); the body ends at `B0035318`. The caller fills `r.0x14` and up; inside they are `b.0x14` and up. [V]

| Slot | Content | Value from LOAD (`B0016458`-`B0016481`) |
|---|---|---|
| b.0x14..0x1C | prompt text descriptor | 0xB0035CFC -> "File name" |
| b.0x20..0x28 | default text descriptor | 0xB0035D08 -> ":NRF" |
| b.0x2C | kind of parameter | 0x42 (`B001646A`) |
| b.0x30..0x38 | destination descriptor | {address of LOAD's `b.0x18`, 0, 0x40} = 65 bytes |
| b.0x3C | result | read by LOAD at `B00164A3` |

```
B001646E: FD 3C 46             w1 laddr b.0x18          ; address of LOAD's 65-byte name slot
B0016471: 18 CF B0 03 5C 8C    r := $0xB0035C8C
B0016477: 20 80                w1 =: r.0x0              ; desc.ptr
B0016479: 4A 81                w stz r.0x4              ; desc.lo = 0
B001647B: 1A CD 40 82          w move $0x40,r.0x8       ; desc.hi = 0x40  -> capacity 65
B0016481: FE 79 ... 8C 03      w bmove $0xB0035C8C,r.0x30,$0x3
B001648A: C3 B0 03 47 2C 00    call B003472C
```

## 2. The word from the input line

The scanner `B0036620` takes a word ("token") from the input line, and its descriptor is stored in `b.0x44`/`0x48`/`0x4C`. The line is in a 256-byte buffer at **`0xB0048FEC`**, written only by `by bmove r1,$0xB0048FEC,$0x100` (`B0039236`, `FD 20 D0 C4 B0 04 8F EC CE 01 00`). The stream descriptors at `0xB0049918`, `0xB004A034` and `0xB004A040`
are {B0048FEC, 0, FF}; the default destination `0xB0049924` is {B0048DB0, 0, 4F}. [V]

Which characters end a word depends on the kind of parameter. For a file name see [CARVE-ANSWER-LINKER-LOAD-ERROR52-V4.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V4.md). The other kinds use the bit table at `0xB0048F40` (file 0xA0740, `80 00 00 00 06 08 00 00`: NUL, `%`, `&`, `,`), passed at `B00349A7`:

```
B00349A7: w bmove $0xB0048F40,r.0x20,$0x8   ; delimiter bitmap, 8 words
B00349B0: w set1  r.0x40
B00349B2: call    B0036620                  ; scan token from input stream
B00349C4: call    B00402A1                  ; adjust/trim
B00349CD: w bmove r.0x14,b.0x44,$0x3        ; token descriptor -> b.0x44/0x48/0x4C
B00349D2: w bmove b.0x44,b.0x50,$0x3
```

The character that ended the word is kept at `0xB0048CE0` (`B0034A02`).

## 3. The length check [V]

```
B0035274: w move $0x9014,$0xB0048CFC        ; arm "copy phase" code
B003527F: w2 := b.0x4C ; - b.0x48 ; +1 ; +1 ; = token_len + 1
B0035287: w3 := b.0x38 ; - b.0x34 ; +1     ; = dest capacity
B003528D: w2 comp r3
B003528F: if <= go -> B003529C               ; fits
B0035291: w move $0x9016,$0xB0048CFC        ; TOO LONG
B003529C: r := b.0x8
B003529E: w bmove b.0x44,r.0x14,$0x3        ; both paths do the (bounded) copy
B00352A3: w bmove b.0x30,r.0x20,$0x3
B00352A8: call B00401FC                     ; copy token -> destination
```

The extra 1 is for the end byte written after the copy (`B00352C2`-`B00352C8`, from `0xB0048E0C`). At the end:

```
B0035303: w test $0xB0048CFC ; if = go +9   ; clean -> plain ret
B003530B: w1 := $0xB0048CFC  ; retk         ; code -> raised as an error
```

## 4. The codes in `0xB0048CFC`

Each step first puts its own code in this cell and clears it when it succeeds. What is left at the end is raised. [V for the places]

| Code | Set at | Meaning |
|---|---|---|
| 0x9011 | `B0034777`, `B00351F0` | no parameter [I]. Cleared at `B0034C2F`. LOAD uses it as "no more names" (`B00164B0`, `2E C2 06 78 CF 00 00 90 11`) |
| 0x9014 | `B0035274` | copy failed [I] |
| 0x9015 | `B0033996` | error in the input of the line [I]; treated separately at `B000F399`, `B000F444`, `B000FF71`, `B001001C`, `B0013BAB` |
| 0x9016 | `B0035291`, and `B003541F` in the routine `B0035319` | parameter too long for its field (bytes `1A CF 00 00 90 16 C4 B0 04 8C FC`) |

Returned directly: 0x9003 (`B003507E`), 0x9021 (`B003475C`, `B003508D`, `B0035096`), 0x9024 (`B003476B`). At `B00351E3` a code from `0xB0048F60` can be passed on through the cell.

## 5. How LOAD collects names [V]

```
LOAD body B00163FD (twin B00165FC)
    B0016458: prompt desc  0xB0035CFC "File name"
    B0016461: default desc 0xB0035D08 ":NRF"
    B001646A: kind := 0x42
    B0016471: dest desc {b.0x18, 0, 0x40}
    B001648A: call B003472C                  ; twin: B0016689
    B0016490: if -k go +8
    B0016492:   call B0016405                ; error: code -> b.0x678; not 0x9011 -> report via
                                             ; B0015F6A and raise again (B0016446)
    B00164B0: w comp2 b.0x678,$0x9011        ; 0x9011 = no more names -> go and load
    B00164BC: name accepted: slot index * 0x41 (B00164C7, 6D CD 41), next name
  then: B0019914 for each name
```

So after `B:NRF` the next "File name" question is answered with an **empty line**. Any other error in the list stops the whole command, and the names already given are not loaded.

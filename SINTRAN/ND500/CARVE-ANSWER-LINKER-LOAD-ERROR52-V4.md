# Linker B01: how long a file name is read - the line length in `0xB00491D4`

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

For a file name the scanner reads to the **end of the line** unless it meets `%`, `&`, `,` or `=`. NUL, space, CR and the other characters up to 0x20 do **not** end the name. The end of the line comes from the length that the line reader gives. A reader that reports 71 characters for `B:NRF` therefore gives a name of 71 characters and error 0x9016.

## 1. The scanner `B0036620` [V]

```
B003671F: r := $0xB0049140
B0036725: w3 := r.0x94 ; - $0x1 ; =: b.0x98    ; LIMIT = count - 1     (0E A5 / 62 01 / 22 66)
B003672B: w2 comp r3 ; if > go $0x3E           ; empty -> out
B003672F: w1 := b.0x50 ; =: b.0x54
B0036733: by2 := @b.0x14+                       ; ch = next char
B0036736: w2 =: b.0x58
B0036738: w2 comp $0x20                         ; (35 CD 20 / C8 08 / BF 54 66 F2)
B003673B: if > go $0x8                          ; ch >  0x20 -> delimiter tests
B003673D: d loopi b.0x50,b.0x98,-0xE            ; ch <= 0x20 -> keep scanning
B0036741: go $0x2A                              ; count exhausted -> token ends
B0036743: comp $0x25 / $0x26 / $0x2C / $0x3D    ; % & , = -> token ends
```

The count is `0xB0049140` + 0x94 = **`0xB00491D4`**, read each time. A name that starts with `'` (0x27) takes another path; without a closing `'` it also ends at count - 1 (`B00366D8`-`B00366E2`).

The bit table for file names (kind 0x42) is at `0xB0048F20` (file 0xA0720, `80 00 00 00 86 08 00 04`): NUL, space, `%`, `&`, `,`, `=`. The loop above still passes the characters up to 0x20.

## 2. Where the count comes from [V]

```
B0035151: call B003F876                          ; line reader (editor/history layer)
B003515A: w bmove r.0x18,b.0x5C,$0x3             ; returned line descriptor
B0035163: (copy whole line into 0xB0048FEC via B00401FC at B0035177)
B003518F: w3 := b.0x64 ; - b.0x60 ; + $0x1       ; line length
B003519B: w3 =: r.0x94                            ; count := LINE LENGTH   (22 A5)
B00351A1: w bmove $0xB0049918,r.0x0,$0x3          ; stream desc reset {0xB0048FEC,0,0xFF}
```

`B003F876` (frame 0x54) is the line editor: it uses the cells at 0xB004D8xx and a list of earlier lines with 0xA2 (162) bytes each (`B003F932`, `6E CE 00 A2`). The system call that reads the characters is further down and was not followed. The count is also set at `B003483C`.

With a correct reader, `B:NRF` and CR give length 5, a name [0,4], and 6 <= 65 in the length check.

## 3. The path through `B003472C` for a file name [V]

1. `B003497B`-`B003498A` choose by kind (`2E 4B 0C / CA 07 / 2E 4B 0D / CE 11 / 2E 4B CE 00 D2 / CB 00 84`): kind 0x42 goes to `B0034A0E`.
2. `B0034A2C` calls the scanner; the result goes to `b.0x44` and `b.0x50` (`B0034A35`-`B0034A3A`).
3. `B0034AEB` calls the matcher `B003C66E` (fixed alternatives).
4. No match: `B0034B1E`-`B0034B50` copy the word into the local buffer `b.0x98` with `B00401FC` (`B0034B34`), and `b.0x44` then points to that copy.
5. `b.0x8C` -> `b.0x3C`, the code cell is cleared (`B0034C2F`), and the code goes on at `B003523F`, which holds the length check (`1A 63 4F / 4A C4 B0 04 8C FC / C1 06 0A`).

`B00401FC` (`B00401FC`-`B004024F`) is the general copy with a limit. It gives back, in `r.0x20`, the descriptor {destination, lo, lo + copied length - 1} (`B0040214`-`B004021E`, written at `B004024A`, `FD 20 4D 48 0C`).

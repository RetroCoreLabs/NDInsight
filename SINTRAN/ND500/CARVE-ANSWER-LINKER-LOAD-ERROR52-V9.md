# Linker B01: the two ways in which `B0040C3C` accepts a name

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

`B0040C3C` accepts a name that contains a `"` (0x22) **or** a `.` (0x2E). Anything else, such as `B:NRF`, goes to the error at `B0040D85`.

## 1. The code [V]

After the loop that counts the stages:

```
B0040D2F w2 comp r3 ; B0040D31 if > go B0040D44              ; empty name
B0040D33 by1 := $0x22 ('"')                                  ; (04 CD 22 / 2D E5 18 D0 / C6 04 / 84 / 80 / BF 4F 70 F3)
B0040D38 by comp2 @b.0x18+,r1 ; B0040D3C if >< go B0040D40
B0040D3E bi1 clr ; B0040D3F ret                              ; a '"' -> ACCEPTED (A)
B0040D40 d loopi b.0x3C,b.0xC0 -> B0040D38
B0040D44 ... B0040D5C call B004D4F4                          ; DEABF
B0040D75 ...
B0040D7D by comp2 b.0x49,$0x4 ; B0040D81 if >< go B0040D85   ; not stage 4 -> error
B0040D83 bi1 clr ; B0040D84 ret                              ; stage 4, a '.' -> ACCEPTED (B)
```

The quote is `"`, not the `'` (0x27) of SINTRAN file names.

## 2. Where the name comes from [V]

`B003C8F4`, the routine for the argument of `LOAD`, makes a descriptor of a part of the input line: {0xB0048FEC, 5, 9} = `B:NRF`. It goes through `B003CFDA` to `B0040C3C` (calls at `B003D064`, and at `B003D0E2` after `B003D08F`). Nothing on the way adds a quote or a point.

## 3. Not known

Which form a real machine gets here: `LOAD "B:NRF"`, `LOAD B.NRF`, or a name that was changed before. Neither form was tried.

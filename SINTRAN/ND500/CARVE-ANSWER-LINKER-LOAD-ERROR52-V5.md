# Linker B01: the name check `B0040C3C` and its stage counter `b.0x49`

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

`B0040C3C` reads a name and checks its form before the file is opened. It accepts a name with a `"` in it, or one that brings the stage counter `b.0x49` to 4, which only a `.` does. `B:NRF` has neither and ends with error 52 in the runs on the nd500x emulator. The first way out is in
[CARVE-ANSWER-LINKER-LOAD-ERROR52-V9.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V9.md).

## 1. The input [V]

```
B003D0BB: call B003CFDA            ; name pre-processor
B003D0C3: w bmove r.0x14,b.0x20    ; its result descriptor
B003D0D3: w bmove b.0x20,r.0x18    ; argument r.0x18 = b.0x18 in B0040C3C
B003D0DD: w move  b.0x108,r.0x30   ; a mode word
B003D0E2: call B0040C3C
```

The name is a part of the input line: in the run the descriptor was {0xB0048FEC, 5, 9}, characters 5-9 of `LOAD B:NRF`.

## 2. The stages [V]

```
B0040C3C ents $0x100
B0040C4F w bmove b.0x18,b.0xAC,$0x3   ; copy the {ptr,lo,hi} string descriptor
B0040C59 by set1 b.0x49               ; stage := 1                       (FC 87 C1 49)
B0040C79 by1 comp $0x3B  (';')  -> B0040C7E by move $0x2,b.0x49   ; stage 2   (19 02 C1 49)
B0040C86 by1 comp $0x29  (')')  -> B0040C8B by move $0x3,b.0x49   ; stage 3   (19 03 C1 49)
B0040CA9 by1 comp $0x3A  (':')  -> B0040CB8 w set1 b.0x4C         ; only a flag, same stage
B0040CBC by1 comp $0x2E  ('.')  -> B0040CC1 by move $0x4,b.0x49   ; stage 4   (19 04 C1 49)
```

The loop is `B0040C74`-`B0040CC7`, one character at a time (`@b.0x18+`).

## 3. The decision [V]

```
B0040D5C call B004D4F4            ; file system: MON 256B, DEABF (code 0xAE)
B0040D75 if -k go $0x8            ; error flag clear -> B0040D7D
B0040D77 call B0040C44            ; error flag set   -> saves l and w1, returns
B0040D7D by comp2 b.0x49,$0x4     ; both ways come here       (2D C1 49 04 / C6 04 / 84 / 80)
B0040D81 if >< go $0x4            ; not 4 -> B0040D85, the error
B0040D83 bi1 clr
B0040D84 ret                      ; 4 -> accepted
```

- The error flag from DEABF does not decide: with or without it the test at `B0040D7D` is made. `B0040C44` (`9C / FD C0 6E / 20 43 / 80`) is `entd ; l=: b.0xB8 ; w1 =: b.0xC ; ret`; its partner `B0040C4B` is `clrk ; jumpg b.0xB8` (`FE 03 / B4 6E`).
- The name is read at `B0040C4F`, before DEABF is called, so the name that DEABF gives back (`B.NRF`) cannot change the result. This was also seen in a run.

## 4. The error way [V]

```
B0040D85 w stz b.0x40 ; w stz b.0x38
B0040D8B by move $0xB004DADC+,b.0x48
B0040DA0 jumpg $0xB004DB78+              ; table, by b.0x49
```

`B004DADC` is code, not a table of texts: it writes a message from parts (`callg b.0x40`, format codes 0x6A, 0x8F and others; `B004DADC`-`B004DBFx`). So this is an error of the linker itself, not of the file system. How the number `(-677:52)` is made from it on this way was not followed; the calculation of the two numbers is in
[CARVE-ANSWER-LINKER-LOAD-ERROR52-REFINED.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-REFINED.md).

`B0040C3C` has more than ten callers.

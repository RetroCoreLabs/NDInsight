# Linker B01: the routine `B003DCE2` that splits a name at the point

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

`B003DCE2` divides a name at `.` (0x2E) in the part before and the part after. It never adds a point. A name like `B:NRF` comes out unchanged.

## 1. What it does [V]

Entry `ents $0x104`:

```
B003DCFA w bmove b.0x14,r.0x14,$0x3   ; input descriptor {ptr=b.0x14, lo=b.0x18, hi=b.0x1C}
B003DCFF call B0040711                 ; checks the characters
B003DD06 w test r1 ; if = go +8        ; r1 <> 0 -> return error 0x2F (B003DD0A-B003DD0F)
B003DD26 by1 := $0x2E                  ; '.'        (04 CD 2E / 2D E5 14 D0 / C4 08 / BF 50 6E F5 / C0 2E)
B003DD2B by comp2 @b.0x14+,r1
B003DD2F if = go +8  -> B003DD37       ; found
B003DD31 d loopi b.0x40,b.0xB8
B003DD35 go +0x2E   -> B003DD63        ; not found
```

- **Found** (`B003DD37`-`B003DD61`): `b.0x78` = the part before the point, `b.0x84` = the point and the rest. `b.0xBC` is only used to build them (`B003DD3F`, `B003DD43`, `B003DD52`, `B003DD56`).
- **Not found** (`B003DD63`-`B003DD68`, `FE 79 00 5E 03 / FE 79 45 61 03`): `b.0x78` is empty and `b.0x84` is the whole name.

## 2. Calls to the file system [V]

`B004D4F4` is the way to the system calls; its first argument is the number of the call:

```
B003DDBD w move $0x28,b.0xCC            ; 0x28 = 40 = 50B, OPEN [I]
B003DDC3 by bmove b.0x14,b.0xBC        ; name descriptor
B003DDC8 by bmove b.0x20,b.0xD4
B003DDCD call B004D4F4,$0x9,b.0xCC,...
B003DDE2 if -k go +8
B003DDEE call B004D4F4,$0x2,b.0xCC     ; 0x23 = 35 = 43B, CLOSE [I]
```

(The same pattern gives 0xAE = 174 = 256B, DEABF, at `B0040D5C`.) A name without a point skips this block: `B003DD82` goes to `B003DE13`.

## 3. It is also used for the text of the question [V]

One pass had the descriptor {0xB0035CEC, 0, 8}: the nine characters `File name` of the constant `File name:NRF`, that is the prompt with its default type. The pass for the argument had {0xB0048FEC, 5, 9} = `B:NRF`.

# Linker B01: `LOAD B:NRF` and the error `(-677:52)` - the whole picture

This page tells how the ND Linker B01 reads and checks the file name of the `LOAD` command, and where the error `(-677:52)` comes from. Details are in the pages listed in section 5.

Program: `linker-b01.dom` (not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + 0x57800. Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred.

## 1. What `(-677:52)` is

One error word, 0x906A, shown as DIV 64 and MOD 64 in octal. It came from code 0x9016 + 0x54. [V] Code **0x9016** means "parameter too long for its field".

Two different conditions stopped `LOAD` in the runs:

1. **The name was too long.** The name field of `LOAD` has 65 characters. A file name is read to the end of the line, and spaces, CR and NUL do not end it. The emulator's line reader reported 71 characters. On a correct system the reader gives the length that was typed.
2. **The form of the name.** With the right length the command reaches the name check `B0040C3C`. It accepts only a name with a `"` or a `.`; `B:NRF` has neither. [V] What a real machine has at this point is not known.

After `B:NRF` the linker asks "File name" again; an empty line ends the list.

## 2. The way of the argument [V]

```
B003C8F4   takes B:NRF out of the input line: {0xB0048FEC, 5, 9}
B003CFDA   name routine (calls itself through B003D19E, B003D337, B003D442)
B003DCE2   splits at '.'; without a '.' the name is unchanged
B0040C3C   check: '"' -> accepted; '.' -> stage 4 -> accepted; else error
```

The file itself would be opened at `B004E874` (MON 50B).

## 3. The jump on a character at `B003C8F4`

`b.0x30` holds a **character** of the argument, not a code for its type: 0x42 is `B`, the first letter of `B:NRF`. [V]

```
B003C85D by1 := $0x3A             ; ':'
B003C862 by comp2 @b.0x34+,r1
B003C8C7 w comp2 b.0x30,$0x3C     ; below '<' ...
B003C8CD w comp2 b.0x30,$0xC7     ; above 0xC7 ...
B003C8E2 FC 7D 4C CE 01 00 D2   w2 div4  b.0x30,$0x100,r3
B003C8E9 1D 52                  by2 =:   b.0x48
B003C8EB 31 C4 B0 04 A5 84      by2 comp $0xB004A584         ; limit = 0x0D (13)
B003C8F1 D5 0E 20               if >> go $0xE20              ; above -> B003D711
B003C8F4 B4 E1 B0 04 A5 88      jumpg    $0xB004A588+        ; table
B003C8FA                        ... call B003E0F5            ; first case
B003D09F w comp2 b.0x30,$0x41     ; 'A'?
B003D0A3 if >< go $0x6
B003D0A5 w set1 b.0x218           ; 'A' -> set a flag
```

`B0040C3C` is reached from the case at `B003D08F` (`call B003DCE2`, then `B003D0E2 call B0040C3C`). (`B003D711` was checked against `B003C913 go $0xE1E` and `B003C93D go $0xDF4`, which both go to `B003D731`.)

The area from `B004A570` is data, although a disassembler shows it as code: `B003C850 by scopa b.0x1C0,$0xB004A570` and `B003C876 w bmove $0xB004A578,...` use it as data.

```
0xB004A584: 0D              <- limit 13
0xB004A585: C4 B0 05
0xB004A588: 2B 10 55 01 21 4C 44 4D C6 0C 0D C4 B0 05 2B 14 55 01 21 4D 2E 4A 01 ...  <- jumpg table
```

## 4. Not known

- The format of the `jumpg` table, and what `div4` leaves in `b.0x48`. If it were the character 0x42 itself, the jump would go to `B003D711`; the run came to `B003D08F`.
- Whether `LOAD "B:NRF"` or `LOAD B.NRF` is accepted, and what the argument looks like on a real machine.
- How the number `(-677:52)` is made on the way from `B0040D85`.
- The table that joins a command to its routine.

## 5. The pages

| Page | Content |
|---|---|
| [CARVE-ANSWER-LINKER-LOAD-ERROR52.md](CARVE-ANSWER-LINKER-LOAD-ERROR52.md) | the check of the DDBTABLES block at start (error 0x106A), the command loop |
| [-REFINED](CARVE-ANSWER-LINKER-LOAD-ERROR52-REFINED.md) | how an error number is printed; the routines of `LOAD`; error 42, segment not "used" |
| [-V3](CARVE-ANSWER-LINKER-LOAD-ERROR52-V3.md) | `B003472C`, which reads one parameter; codes 0x9011-0x9016 |
| [-V4](CARVE-ANSWER-LINKER-LOAD-ERROR52-V4.md) | the scanner and the length of the line |
| [-V5](CARVE-ANSWER-LINKER-LOAD-ERROR52-V5.md) | the name check `B0040C3C` and its stages |
| [-V6](CARVE-ANSWER-LINKER-LOAD-ERROR52-V6.md) | `B003DCE2`, which splits a name at the point |
| [-V7](CARVE-ANSWER-LINKER-LOAD-ERROR52-V7.md) | where files are opened |
| [-V8](CARVE-ANSWER-LINKER-LOAD-ERROR52-V8.md) | the command names, how a command is started |
| [-V9](CARVE-ANSWER-LINKER-LOAD-ERROR52-V9.md) | the two ways to accept a name |
| [CARVE-ANSWER-LINKER-B01-CONFIG-PROMPTS.md](CARVE-ANSWER-LINKER-B01-CONFIG-PROMPTS.md) | the questions at start, input and output |

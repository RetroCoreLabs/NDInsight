# Linker B01: where the linker opens files

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

MON 50B (OPEN, `call $0xF8000028`) is called at two places. Only one of them opens the file that the user names. Neither is reached through the name check `B0040C3C`.

## 1. The two calls [V]

| Call | Routine | File |
|---|---|---|
| **`B004E874`** | `B004E80F` | the file of the user. The name `b.0xEC` is built just before the call, in quotes `'` (`B004E85C`-`B004E872`, `by move $0x27`); arguments `b.0xEC, b.0x2C, b.0x34, b.0x3C` |
| `B004CABC` | `B004C9C1` | a file with a fixed name (`$0xB0054314`), access 3 (`B004CAB9`); arguments `$0x4,$0xB0054314,b.0x2C,...` |

`B004E80F` is called from `B004AEBC` and `B004DC33`. `B004C9C1` is called from `B004C95B`, that from `B0035C96` and that from `B0035ED3`; it is the routine for the file with the error texts.

`B004AEBC` lies just after the routine that reads a line with MON 511B (`B004ACBF`, `call $0xF8000149`) and the routine `B004ACD9`. In the part that was read there is no call to `B0040C3C` or `B003CFDA`.

## 2. The name routines [V]

`B003CFDA`, `B003D19E`, `B003D337` and `B003D442` call each other. `B003CFDA` also calls `B0040C3C`, at `B003D064` and `B003D0E2`, and makes system calls through `B004D4F4` with the numbers 0x28 (`B003D012`) and 0x23 (`B003D03F`).

The characters that `B0040C3C` looks for, `;`, `)` and `.`, are not those of a SINTRAN file name. It may be a check for a more general specification than a file name. [I]

In the runs on the nd500x emulator `LOAD B:NRF` ended in `B0040C3C` and no file was opened. Whether a real machine goes the same way has not been seen.

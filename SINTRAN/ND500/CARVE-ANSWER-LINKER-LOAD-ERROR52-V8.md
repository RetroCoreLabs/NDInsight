# Linker B01: the command names and how a command is started

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

## 1. The tables of names [V]

They are in the data part, packed and in alphabetical order.

| File offset | Content |
|---|---|
| 0x88A54 | all commands: `APPEND-DOMAIN` ... `LOAD` (0x88B52) ... `SPECIAL-LOAD`, `MULTI-DOMAIN-HANDLER` |
| 0x88C94 | table of the basic mode, 8 records {address of the name, 0, length} of 4 bytes each |
| 0x88CF4 | names of the basic mode (`LOAD` at 0x88D20) |

```
CLOSE         0xB00314F4 len 5     EXIT          0xB00314F9 len 4     LIST-DOMAINS       0xB00314FD len 12
LIST-ENTRIES  0xB0031509 len 12    LIST-STATUS   0xB0031515 len 11    LOAD               0xB0031520 len 4
OPEN-DOMAIN   0xB0031524 len 11    SET-ADVANCED-MODE  0xB003152F len 16
```

These are addresses of names, not of routines. The table that joins a command to its routine was not found. (SET-ADVANCED-MODE has 17 characters; the stored length is 16.)

## 2. Starting a command [V]

- `B0031504`-`B003152B` put an address to continue at, `0xB0031531`, in the block `0xB003DFE4`-`0xB003DFF8`, save `b` and `tos`, and then `jumpg $0xB003DFE8` (bytes `1acf b003 1531 c4b0 03df e4 ... b4c4 b003 dfe8`).
- At `B0031531`-`B0031549` a description of the command at `0xB003EE90` is passed to **`B002EF7F`** (`w test 0xB003E3F0 ... w bmove 0xB003EE90,r.0x14 ; call B002EF7F`, bytes `fe79 c4b0 03ee 90 8503 / c3 b0 02 ef 7f 00`).

Many jumps go through saved addresses (`b.0xD0`, `b.0x120`, `0xB003DFE8`), so a list of direct calls does not show the way from a command to its routine. The format of the description and the work of `B002EF7F` are not known. In the runs on the nd500x emulator `B004ACD9` was never reached, and the cell `0xB00530BC` is not
a table of commands.

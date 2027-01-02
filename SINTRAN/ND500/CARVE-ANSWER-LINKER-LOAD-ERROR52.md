# Linker B01: the DDBTABLES check at start (error 0x106A) and the command loop

Program: ND Linker B01 (`linker-b01.dom`, not in this repository). Addresses are ND-500 program addresses, hex. Program file offset = address - 0xB0000000 + 0x1000; data file offset = address - 0xB0000000 + **0x57800**.
Marks: [V] read in the bytes, or seen in a run on the nd500x emulator where that is said; [I] inferred. The whole picture is in [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md).

The check at `B004AFBE` belongs to the start of the linker, not to the `LOAD` command: in a run on the nd500x emulator it passed at start and was never reached by `LOAD`. Its error word 0x106A would be shown as `(101:52)`. The `(-677:52)` of a failing `LOAD` is another word, 0x906A.

## 1. The check

```
B004AFB3: 44 6F                    w test  b.0xBC          ; earlier result, 0 -> far exit
B004AFB5: C5 02 71                 if = go $0x271
B004AFB8: 18 CF B0 05 30 BC        r:=     $0xB00530BC     ; context base
B004AFBE: 2E 80 01                 w comp2 r.0x0,$0x1      ; word[0] == 1 ?
B004AFC1: C4 0A                    if = go $0xA            ; yes -> continue (slot scan)
B004AFC3: 0C CE 10 6A              w1 :=   $0x106A
B004AFC7: FE 02                    setk
B004AFC9: B4 6E                    jumpg   b.0xB8          ; error exit
```

`B004AFC3` is the only place that raises 0x106A. [V]

When word 0 is 1, the code scans a slot table in the same block (`B004AFCB`-`B004B015`): base +0x78, at most min(word at +4, 0x64) entries, each compared with the global `0xB0052E88` and with 0x3E7 (999 = empty). If nothing fits it raises **0x1036** (`B004B017`, `0C CE 10 36`). [V]

The block at `0xB00530BC` is 0x228 bytes long and is handed to the file layer as one unit [V]:

```
B004B2AE: r:= $0xB00530BC
B004B2B4: w1 laddr r.0x0 ; =: b.0x104     ; block address
B004B2BB: w move $0x228,b.0x100           ; block length 0x228
B004B2C4: w smove b.0xEC,b.0x100          ; hand to generic I/O exit (jumpg b.0xE8)
```

| Offset | Content |
|---|---|
| 0 | 1 = valid [I] |
| +4 | number of entries |
| +0x78 | slots, at most 100; 999 = empty |

It lies just after the cells of the buffered stream (0xB0053068-0xB0053084).

## 2. The command loop [V]

- `B0013B41`: `init $0xB0001ABC,$0xD4,$0x10000` (PLANC stack; bytes `DC B0 00 1A BC CF 00 00 00 D4 CF 00 01 00 00`), then `call B00162FA`, then `call B00150CD` at `B0013B5D`.
- **`B00150CD`** runs one command line: it calls **`B0035972`** (read, match and start one command), which uses the matcher `B003C66E`. Its error handler at `B00150D5` catches exactly 0x106A (`B00150DB`, `34 CE 10 6A`) and prints a message in two parts through `B004E01D` and the gateway `B004D4F4`.
- The matcher `B003C66E` is called from `B00340F5`, `B0034AEB`, `B00353DA` and `B0036F06`; the number of the match goes to `0xB0048F60` (`B0034AFC`).

The commands of the basic mode are CLOSE, EXIT, LIST-DOMAINS, LIST-ENTRIES, LIST-STATUS, LOAD, OPEN-DOMAIN and SET-ADVANCED-MODE. There is no SET-DOMAIN or OPEN-SEGMENT in basic mode, so `OPEN-DOMAIN "X"`, `LOAD f`, `EXIT` is a complete session. The tables: [CARVE-ANSWER-LINKER-LOAD-ERROR52-V8.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V8.md).

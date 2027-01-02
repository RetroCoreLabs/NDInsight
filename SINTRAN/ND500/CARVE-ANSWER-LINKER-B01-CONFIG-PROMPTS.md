# Linker B01: the questions at start, and how the linker reads and writes

Program: `linker-b01.dom` (not in this repository), ND-500 code written in PLANC. Addresses are ND-500 program addresses, hex. Marks: [V] read in the bytes; [I] inferred. Arguments are passed in the R record: the caller fills `r.*`, the routine sees them as `b.0x14` and up.

The questions at start are ordinary questions, one for each setting. Each wants an answer in the input, or an empty line for the default. There is no state cell that must be set from outside.

## 1. The questions [V]

The code `B0014341`-`B0014626` is one block after the other:

```
per item:  bmove <name>, <unit>, limit -> r.14/r.20/r.2C
           bmove <default DSEG var> -> r.30          ; value in/out
           call <fetcher>            ; B0035319 / B003472C / B0020C7A / B0006FDC / ...
           ifkret                    ; error -> return from the whole sequence
           bmove r.30 -> <DSEG var>  ; store the (possibly defaulted) value
           w move r.3C -> B0030DE8   ; number of the last answer
           w1 =: B0031040            ; last status
```

- `0xB0030DE8` and `0xB0030DEC` hold the last answer. They are written at `B0014380`, `B0014495`, `B0014569`, `B0014618` (from +0x3C of the record) and `B00144B5` (from `B0020C7A`), and read at `B0014424` and `B0014435`.
- `B0006FDC` asks nothing. It reports the settings: it gets (`B0030DE8`==2), (`B0030DEC`==1) and a 12-character name from `B003174C` (`B0014424`-`B001444D`), and writes them with `B0007796` (flag `B0026104`) or `B000719E` (flag `B0026108`). With neither flag it returns error 0x47A (`B0006FF1`-`B0007071`).
- In a batch or mode job with no input left, each question takes its default, and "Batch abortion (Yes,No)" also takes its default, Yes.

## 2. Reading an answer [V]

- **`B0035319`** and **`B003472C`** take a parameter from the input line. Their cells are at `B0048CC0`-`B0049930`: the character that ended the last word at `B0048CE0` (compared with 0xB, 0xD, 0x20, `,` 0x2C, `&` 0x26, `=` 0x3D, `%` 0x25 at `B0035365`-`B0035394` and `B0034784`-`B003479E`), the error cell `B0048CFC`, error returns 0x9021 and 0x9024 when
  `B0048D08` or `B0048D10` is set. At `=` `B0035319` goes on in `B003472C` with the same record (`B0035396`-`B00353B0`): `name=value`.
- When `B0048DAC` is set (no more input), both call **`B0038FDC`**, which writes the prompt and reads a new line: first `B0047300` (write out what is waiting), then `B003F485` and `B003E127`, then the system calls below.
- The reading loop `B0039077`-`B00390CA` takes one character at a time, clears the parity bit (`and $0x7F`, `B003909A`) and stops at 0xA, 0xB or 0xD (`B00390A8`-`B00390B5`).
- An answer such as Yes or No is compared as a word with a list of alternatives by **`B003C66E`** (called at `B00353DA`: item name in `r.0x14`, word in `r.0x20`, list in `r.0x34`; number of the match in `r.0x40`, stored in `b.0x44`, and in `B0048F60`). Which number means Yes is not known.

## 3. System calls through `B004D4F4` [V]

`B004D4F4` is the one way to the system: the first argument is a function code (`w4 := @b.0x14`, `B004D504`), followed by `jumpg $0xB005482C+` (`B004D50F`). It is not a table of commands. Seen codes:

| Call | Code |
|---|---|
| `B0039087`: `$0x3,b.0x30,b.0x34(=0),b.0x24` | 1: read one character |
| `B0039003`: `$0x3,b.0x1C,b.0x14(=1),b.0x18` | 0xE: the result is divided by 0x100 and compared with 0x6E and 0x71 (`B003900C`-`B003901E`) |
| `B003904B`, `B00070AB`: `$0x2,b.0x1C,b.0x20(=1)` | 0x3A |
| `B0039056`: `$0x1,b.0x1C` | 0 |

The codes are the numbers of monitor calls: 1 = MON 1B (INBT), 0x28 = 50B, 0xAE = 256B. [I] The character comes from MON 1B on device 0 (`B0000019` -> `B004E753` -> `B004E759`).

The table at data address 0x5482C is zero in the file. At 0x546DC there are records {0x28 -> B0054EE4, 0x29 -> B0054EF4, 0x3A -> B0054F04, ... -> B0054F14, FFFFFFFF = end}.

`EXIT` ends the program with MON 0B (LEAVE) at `B0016205`. The command words are found in the routines around `B004D3F8` and `B004D4D6`.

## 4. The stack

`init $0xB0001ABC,$0xD4,$0x10000` (`B0013B41`) makes the PLANC stack: first frame at 0x1ABC, size 0xD4, limit 0x10000. The cells at `0xB0002000`-`0xB00020E4` are call frames (saved B, return addresses, error codes; `entd` stores `l =: b.0x28 / w1 =: b.0xC`). `call`, `ents` and `entd` fill them.

## 5. Buffered input and output (`B0047129`-`B004AA28`) [V]

| Cell | Use |
|---|---|
| `B0053068` | descriptor of the current stream, 12 bytes: word 0, start of the buffer (+4), end (+8) |
| `B0052E70` | number of the current output stream (compared at `B004A996`) |
| `B0053074`, `B0053078` | number of bytes waiting (cleared at `B004735A`-`B0047361`) |
| `B005307C`, `B0053080`, `B0053084` | saved position, "changed", "valid" |
| `B0052D80`, `B0052D84`, `B0052DBC` | input buffer (`B00471C0`-`B00471D8`) |

| Routine | Work |
|---|---|
| `B0047129`-`B0047178` | end of the buffered read: copies at most 0x17 elements from the buffer to the caller (loop `B0047150`-`B0047173`) |
| `B0047179` | buffered read. Error 0x102E becomes **0x1012** ("no more input") in its handler at `B0047181`; fills the buffer with `B004A69C` (call at `B00471F6`, `w1`=0x1F) |
| `B0047246` | makes a descriptor for `B00476B8`; error 0x1001 becomes 0 (`B00472B9`-`B00472C1`) |
| `B00472C4` | chooses the output stream |
| **`B0047300`** | writes out what is waiting: if `B0053074` > 0 it calls `B004A990` (`B0047328`-`B004734B`); errors go on through its handler at `B0047308`. `B0038FDC` calls it first, so that the question is on the screen before the answer is read |
| `B00473A6`, `B00473B5` | write in parts of 0x800 (2 KB). Large parts go out with MON 504B (DVOUTS) in `B004ACA7` (`call $0xF8000144`, `B004ACAD`), small ones through `B004A990` |
| `B004A990` | puts bytes in the buffer; writes the buffer out when the stream changes (`B004A996`-`B004A9A6`) or when it is full (`B004AA28`) |

Not known: which system call `B004A69C` uses, and the other function codes of `B004D4F4`.

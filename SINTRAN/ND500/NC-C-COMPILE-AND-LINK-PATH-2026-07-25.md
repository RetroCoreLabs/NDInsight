# Compiling C with NC on the ND-500: which files it needs, and two facts about the programs themselves

The NC compiler (Norsk Data C, `NC-A06`) makes an `:NRF` file from a C source, and the ND Linker (`LINKER-B01`) makes the domain. This page holds the command sequence, the files that take part, and what was seen of the memory use and the calling convention of these programs. The full guides are
[../../Developer/ND500/NC-C-COMPILER-GUIDE.md](../../Developer/ND500/NC-C-COMPILER-GUIDE.md) and [../../Developer/ND500/ND-LINKER-PRACTICAL-GUIDE.md](../../Developer/ND500/ND-LINKER-PRACTICAL-GUIDE.md).

**Where it comes from.** Runs of the real programs on the nd500x emulator, the files `NC-A06.DOM` and `CAT-CAT5-B06.DOM`, and the manual ND-05.009.4 EN.

---

## 1. The files

| File under user SYSTEM | What |
|---|---|
| `NC-A06.DOM` | the C compiler, "Norsk Data C - Version: A06 - 1989-01-10" |
| `CAT-CAT5-B06.DOM` | the code generator for the ND-500 ("-CROSS-A"), which NC uses |
| `LINKER-B01.DOM` | the ND Linker, version B01 |
| `NC-LIB-A06.NRF`, `USLIB3.NRF` | libraries |
| `LINKER-AUTO-C.JOB` | the commands the linker carries out by itself for C; there is one for each language |

## 2. Compiling

`compile` asks for three names. A name without quotes must already exist: SINTRAN answers error 56B, no such file, when it is opened. So make the files first, or write the names in quotes.

```
CREATE-FILE HELLO:NRF
CREATE-FILE HELLO:LIST
NC-A06
compile
HELLO            <- source file  (HELLO:C)
HELLO            <- list file    (HELLO:LIST)
HELLO            <- object file  (HELLO:NRF)
exit
```

The first part answers `preprocessing: ok`, `syntax check: ok`, `semantic check: ok`, and the list file ends with `*** no errors detected ***`. Then the code generator runs and writes the `:NRF` file. An `:NRF` file of 0 bytes means that the code generator did not finish.

## 3. Linking

The linker makes the domain with `SET-DOMAIN "NAME"`, `LOAD-SEGMENT` and `EXIT`; the libraries are taken in at `CLOSE`. All commands: [ND500-DOMAIN-HANDLING-TEST-COMMAND-SEQUENCE.md](ND500-DOMAIN-HANDLING-TEST-COMMAND-SEQUENCE.md). The linker's error 52 at `LOAD` is described in
[CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md) and the pages before it.

## 4. The code generator uses much memory

It writes to its data segment as far up as about 34 MB (address `0x02200000`) (*seen on the nd500x emulator*). One level of page table covers 1 MB, so the data segment needs two levels ("double indexed", 128 MB) and pages that are made when they are first used.

## 5. Arguments are passed by address

`CALL` passes the **address** of each argument, and `ENTS` puts the addresses in the stack frame (ND-05.009.4 figure 3, lines 1096-1120: "addresses of arguments"):

| Offset from B | What |
|---|---|
| 0 | previous B |
| 4 | return address |
| 8 | stack pointer |
| 12 | auxiliary |
| 16 | number of arguments |
| 20, 24, ... | address of argument 1, 2, ... |

A routine normally reads an argument with `IND(b.20)`. `NC-A06.DOM` also has a routine that reads `b.20` directly, at `0x0801D94D`:

```
0x0801D94D  ents #52
0x0801D958  w1 := b.20              ; bytes 0C 45: direct, not through an address
0x0801D95A  w1 * $5
0x0801DAC8  jumpg $0x08019588(r1)   ; jump table: address 0x08019588 + 4*I1
```

Address code `0x45` is the short direct form; the indirect forms are `0xC5`, `0xC6` and `0xC7`. Address code `0xE0` is an absolute address with index, scaled by 4. The bytes are in `NC-A06.DOM` at file offset `0x2194D` (`file offset = address - 0x08000000 + 0x4000`).

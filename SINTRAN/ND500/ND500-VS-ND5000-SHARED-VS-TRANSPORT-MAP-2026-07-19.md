# ND-500 (3022) and ND-5000 (octobus): what is the same and what is not

SINTRAN talks to an ND-500 through the 3022 interface and to an ND-5000 through the octobus. This page tells which parts are the same for both, which belong to one of them, and where the same message means different things on different CPUs.

`[V]` = read in the code or the symbols. The details are in [ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md), [ND500-BUS-INTERFACE-REFERENCE.md](ND500-BUS-INTERFACE-REFERENCE.md) and [../ND5000/README.md](../ND5000/README.md).

---

## 1. The same for both: messages and what they mean `[V]`

| What | Detail |
|---|---|
| The message block in shared memory (5MPM) | the same fields, in octal words: `N5STA` 2, `SENDE` 3, `X5CPU` 4, `X5ACT` 5, `MICFU` 6, `STOPR` 11, `NUMPA` 12, `MCNO` 13, `MSWMC` 14, `TRAPN` 16, `SMCNO` 37 |
| Status codes | free 0, `MSGN500` 1, `WAITING` 2, `ANSWER` 3, `5ERANSWER` 4 |
| Monitor calls | answered in the same message: `N5STA := 3`, `MICFU` not changed, then by `STOPR`: `MOCALL` 1, `TRAPCODE` 2, `5FMOCALL` 3 |
| Commands on the ND-100 | MON 60B -> `N500M` -> `5IFUNC` -> `FUNCS`. Most of this does not know which CPU there is, so the same monitor commands work on both |
| The shared memory | a window of 8 MB, at ND-100 byte address `0x420000` on the configuration used here; high byte first on both sides |

## 2. Not the same: how the two sides reach each other

| What | 3022 | Octobus |
|---|---|---|
| Giving work | `LMAR5` twice (high half, low half), then `LCON5 := 5` | `X5ACT := 0`; a kick only interrupts a running process |
| Interrupt to the other side | signals between the 3022 and the 5015 | octobus messages of the ACCP, `100501B` / `100401B` |
| Loading the microcode | words of 144 bits, in parts of 16; STATUS bit 9 tells that the micro clock is stopped, and then the answer is `ECSLOAD` | words of 128 bits; ACCP commands `LOCSD`, `LOCSM`, `STARTMIC`; no such status bit |
| Is there a CPU | `CH5CPUPRESENT`: read `RSTA5` and see whether the IOX gives an error | ACCP: `CMSYSPAR` and its answer `MFACK`, `RTEST`, `CMALI` |
| Registers | the IOX registers `RMAR5`, `RSTA5`, `RCON5` and so on | command bytes of the ACCP in frames, and the registers of the octobus station |
| Answer to the ND-100 | level 12, `5STDRIV` | level 12 too, by an octobus interrupt and the ring `X5FIF` |
| Master clear | `MCLR5`, `TERM5` | emergency messages `241B`, `242B`, `244B` to the ACCP |

## 3. The same message, another meaning

These differ with the CPU, not with the way it is connected:

- On an ND-5800, `3MONO` (34B) reads instruction memory and `33MON` (46B) dumps the changed part of the cache. They are not kinds of monitor call.
- `3RMICV` answers with two words on an ND-5800: the microprogram version (027232B for B30) and a word with CPU parameters.
- `3SWMESS` (05) and `3FITRNSF` (27B) are illegal on an ND-5000 (`MSG_ILLEG`) and are carried out on a classic ND-500. The same goes for 20B and 21B.
- `3MONCO` (24B) puts the returned value in I1 of the process.

An emulator must therefore know which CPU it stands for before the function codes can be handled. The handling of the messages can be one piece of code for both links.

# MON 52B (octal) - TERMO / TerminalMode, worker MTERM

Sets the terminal mode of a terminal: four mode bits, each kept in a different datafield word.
All addresses and values are octal. SINTRAN III VSX/500 **L07**.

- Listing: [`52B-TerminalMode.ASM`](52B-TerminalMode.ASM)
- Emulator model: [`52B-TerminalMode.pseudo.c`](52B-TerminalMode.pseudo.c)
- Sibling: [`../306B-GetTerminalMode/`](../306B-GetTerminalMode/) reads the same four bits back.

## Where the code is

| Role | Segment | Address | Byte offset | Evidence |
|------|---------|---------|-------------|----------|
| MCTAB[52B] | `044-S3IDPIT` (load 004000B) | `005672B` = `046535B` | 1908 | VERIFIED (bytes; MCTAB checked against 5B, 144B) |
| MTERM worker | `025-S3IRPIT` (load 032000B) | `046535B-046713B` | 12986 | VERIFIED (bytes) |
| same bytes | `016-S3SRPIT` | `046533B-046716B` | | VERIFIED identical |

**Why RPIT and not `003-S3CP` or commoncode.** The monitor-call workers run on RPIT ("resident
code: most monitor calls", see `../../../../../LEVELS-AND-PAGE-TABLES.md`). At `046535B`
`003-S3CP` holds a run of `LDA n / JMP` error-number loaders, and commoncode lands mid-loop
(`SAA 1`). In `025-S3IRPIT` both `MTERM` and `GTMOD` (`046716B`) start right after two zero
words (their local variables) and a pool, call `GET2`/`GET0` (the parameter fetchers at
`000370B`/`000374B`, commoncode), end through `RET 010341B`, and `MTERM` calls `BMTMOD`
(`120264B`), whose NPL source says "CALLED FROM MTERMODE". Trap 4 of the carving skill (sibling
coherence) is met.

```
dd if=044-S3IDPIT.bin bs=1 skip=1908  count=2 | od -An -tx1  ->  4d 5d  (046535B)
dd if=025-S3IRPIT.bin bs=1 skip=12986 count=2 | od -An -tx1  ->  ba 2d  (135055B, JPL I 55)
```

## What it does (all from the bytes)

1. `GET2`: `D0` (B+20B) = logical device, `D1` (B+21B) = mode.
2. Device with `(D0 AND 177700B) = 100B` (100B-177B): error **2**.
3. Mode negative or above 17B: error **201B**.
4. A background program (`BACKG` 004004B nonzero) asking for device 1, with word -103B of the
   field at 144200B zero, gets the device in word -147B of that field instead. The names
   (`BFIEL`, `XTTNO`) come from value matches only - **INFERRED**.
5. `LOGPH` (010376B) gives the device's two datafields in A and D. Either zero: error **174B**.
6. The mode bits, each written on its own:

| Mode bit | Datafield | Word (offset) | Bit | How |
|----------|-----------|---------------|-----|-----|
| 1B (upper case) | A-datafield | `DFLAG` (-12B) | 13B `5CAPITAL` | `MMASK`, under IOF |
| 2B (CR delay) | A-datafield | `TINFO` (-45B) | 7 `5CRDLY` | `MMASK` |
| 4B (stop on full page) | D-datafield | `SCREEN` (-10B) | whole word = 1 or 0 | `XSTDF` |
| 10B (log out on lost carrier) | A-datafield | `FLAGB` (+42B) | 5 `5LBLOG` | **never written**: the code at `046646B-046657B` is jumped over (`046645B JMP`) and nothing in the segment jumps into it |

7. If the A-datafield's word 3 has bit 4 set (a TAD terminal - name INFERRED), `XISWT` then
   `BMTMOD` send the mode to the remote end.
8. A := 0 (`ZAREG`), return through `RET` **without** a skip.

Which of A and D is the input and which the output datafield: the TAD source `CTMOD`
(RP-P2-TAD.NPL, a different revision) reads `DFLAG`/`TINFO` from the input datafield and `SCREEN`
from the output one, so A = input, D = output - **INFERRED**, but the bytes are consistent with it
in both MTERM and GTMOD.

## Open

- What clears `SCREEN` at log-in (lane 2: a log-in turns 17B into 13B) is not in this worker.
- Word -103B of the 144200B field and the meaning of the device 100B-177B refusal.
- `LOGPH` itself was not walked past its `LDD ,X 0` (010424B), which loads the A/D pair.

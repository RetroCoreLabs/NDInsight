# MON 306B (octal) - GTMOD / GetTerminalMode, worker GTMOD

Reads the terminal mode back: the same four datafield bits that MON 52B writes. All values
octal. SINTRAN III VSX/500 **L07**.

- Listing: [`306B-GetTerminalMode.ASM`](306B-GetTerminalMode.ASM)
- Emulator model: [`306B-GetTerminalMode.pseudo.c`](306B-GetTerminalMode.pseudo.c)
- Sibling: [`../52B-TerminalMode/`](../52B-TerminalMode/) (sets the mode; the segment choice is argued there).

## Where the code is

| Role | Segment | Address | Byte offset | Evidence |
|------|---------|---------|-------------|----------|
| MCTAB[306B] | `044-S3IDPIT` | `006126B` = `046716B` | 2220 | VERIFIED (bytes) |
| GTMOD worker | `025-S3IRPIT` (load 032000B) | `046716B-047006B` | 13212 | VERIFIED (bytes) |

```
dd if=044-S3IDPIT.bin bs=1 skip=2220  count=2 | od -An -tx1  ->  4d ce  (046716B)
dd if=025-S3IRPIT.bin bs=1 skip=13212 count=2 | od -An -tx1  ->  ba 39  (135071B, JPL I 71)
```

## What it does (from the bytes)

1. `GET0` (no parameter list), then `GZTRE` (044276B) finds the datafields of the device in
   the caller's **T** register (A and D); its non-skip return lands on `046720B RAND 0 0`, which
   does nothing, so both returns go on at 046721B. GZTRE's own checks were not walked.
2. A-datafield zero: error **33B**. A-datafield word 3 with neither bit 5 nor bit 4 set: error
   **240B**. Both error exits put the code in A and return **without** a skip.
3. Result, built bit by bit:

| Result bit | Read from | Word | Bit |
|------------|-----------|------|-----|
| 1B | A-datafield | `DFLAG` (-12B) | 13B `5CAPITAL` |
| 2B | A-datafield | `TINFO` (-45B) | 7 `5CRDLY` |
| 10B | A-datafield | `FLAGB` (+42B) | 5 `5LBLOG` |
| 4B | D-datafield | `SCREEN` (-10B) | any nonzero word |

4. A := result, **skip return** (`MIN ZPREG`).

Bit 10B is read here but MON 52B never writes it in L07 (see the 52B README), so 10B shows what
something else - the terminal's generation or another command - put in `FLAGB` bit 5. That is
consistent with lane 2 (10B kept over a log-in) but the writer of `FLAGB` bit 5 is not carved.

## Open

- `GZTRE` (044276B): how T is checked, and its error codes.
- What a log-in does to `SCREEN` (lane 2 shows bit 4B cleared): the log-in code was not carved here.

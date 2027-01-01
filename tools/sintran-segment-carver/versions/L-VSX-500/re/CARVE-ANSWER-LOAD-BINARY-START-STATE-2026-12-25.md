# What SINTRAN L07 sets before it starts a LOAD-BINARY program

Question: when `@LOAD-BINARY` starts a program, which machine state does SINTRAN set, and which does
it keep from the previous program? Asked because an emulator kept the previous program's page-table
setting and a BPUN program then read its data through the wrong page table.

Short answer [V, read in the bytes]:

| State | What SINTRAN does |
|---|---|
| Page-table setting (PCR) of the program | `LOAD` stores `004214` in `BACTP`; at the start `PCR := BACTP AND 077777` = `004214` |
| `004214` decoded | normal page table 1, alternative page table 1, level 1, 16-page-table mode, ring 0 |
| STS bit 0 (PTM, use the alternative table) in the saved register block | cleared by `LOAD`; set again at the start only if `BACTP` = `004414` (normal 1, alternative 2), so it stays 0 here |
| P | word 0 of the saved register block `ESCBL` (`144330`) is written; then loaded with `LRB` |
| X, T, A, D, L, B | NOT written: they come from `ESCBL` as the previous program left it |
| X, T, A, D, L, B | NOT written: they come from `ESCBL` as it stands (`command-processor/ESCBL-WRITERS-2026-12-25.md`) |
| `UEFLG` (`145462`) | bit 6 cleared by `LOAD`; at the start bit 5 is copied to bit 4, then bit 5 cleared |
| `UEFLG` (`145462`) | bit 6 cleared by `LOAD`; on a start through `RCOM` bit 5 is copied to bit 4, then bit 5 cleared |

So the program always starts with both page-table fields set to table 1 and PTM off, whatever the
previous program used. The registers other than P are kept.

## Sources

- Bytes: `versions/L-VSX-500/segments/003-S3CP.bin` (base `030000`),
  `versions/L-VSX-500/resident/SINTRAN-DATA_commoncode.bin` (base 0),
  `versions/L-VSX-500/segments/026-S3IMPIT.bin` (base `032000`; `017-S3SMPIT` has the same first 2000 words).
  Disassembled with `nd100-dis -a -o` on the byte-swapped images, octal bases with a leading zero.
- Names: `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST`: `LOAD=071001`, `PLACE=071003`, `RCOM=014220`,
  `XSETU=013571`, `MSTUS=032640`, `PITEX=032000`, `ESCBL=144330`, `BACTP=145557`, `UEFLG=145462`.
- Register block order (P, X, T, A, D, L, STS, B) and `LRB`: ND-06.014.2A section 3.3.2.
  PTM = STS bit 0: same manual. PCR fields: `tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md` section 6.

## The code, in order

1. `LOAD` (S3CP `071001`), after `MON 50` (open) succeeds:
   - `071022 LDA 112` / `071023 STA I 112`: `BACTP := 004214` (pool words `071134` = `004214`, `071135` = `145557`).
   - `071035 LDX 103` (pool `071140` = `ESCBL`), `071036 STA ,X 0`: P word of the block.
   - `071037..071041`: `ESCBL+6` (STS) bit 0 cleared.
   - `071042..071044`: `UEFLG` bit 6 cleared. `071045..071047`: word `145602` bit 0 cleared.
2. The start: S3CP `070555 LDA ,B -171`, `070556 JMP I 10` -> pool `070566` = `014220` (`RCOM`, resident).
3. `RCOM` (`014220`): `ESCBL+0 := A`; compares `BACTP` with `004414` (pool `014254`): equal -> STS bit 0 set,
   else cleared; `UEFLG` bits as above; jumps through pool `014261` to `014121`.
2. The start: S3CP `071113 LDA ,B -200`, `071115 JMP I 33` -> pool `071150` = `014121` (resident), when that word is not 0.
3. Another start goes through S3CP `070555 LDA ,B -171`, `070556 JMP I 10` -> pool `070566` = `014220` (`RCOM`, resident).
   `RCOM`: `ESCBL+0 := A`; compares `BACTP` with `004414` (pool `014254`): equal -> STS bit 0 set,
   else cleared; `UEFLG` bits as above; jumps through pool `014261` to `014121`. `LOAD-BINARY` does not use it.
   `TRR PCR`. Then `LDX` `ESCBL`, `LRB 10` (level 1's whole register block from `ESCBL`), and jump to
   `PITEX` (`032000`).

The same pair of constants appears in the resident code before `RCOM` (`014213`/`014215`: `004414` or
`004214` into `BACTP`), so `004414` is the two-bank setting and `004214` the one-bank setting.

## Related page

`command-processor/PROGRAM-START-REGISTERS-2026-12-25.md` reads `STUSE` (`014121`) onward, including
`XBMRE` (`001135`), which switches PCR to `035616` only while it calls `144163` and then puts the old
setting back. That switch is temporary; the program's own PCR is the one `XSETU` loads from `BACTP` (step 5).

## Not checked [OPEN]

- The path from `LOAD` to `070555` was not traced instruction by instruction; the value of A at
  `071036` and at `RCOM` (the start address) was not followed.
- What page table 1 itself holds (the program's page entries) was not read here.
- Not checked on a running machine. A live check: breakpoint at `XSETU` (`013571`) during
  `@LOAD-BINARY` after PED, and read A before `TRR PCR` (expected `004214`).

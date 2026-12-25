# Who writes ESCBL, the level-1 register block that a program start loads - L07

Carve 2026-12-25. All numbers octal. [V] read in the bytes or the symbol list, [I] inferred, [OPEN] not done.
Files read: `../../resident/SINTRAN-DATA_commoncode.bin` and `.dis` (the resident code, word address = file word),
the L07 symbol list `SINTRAN/NPL-SOURCE/SYMBOLS/L07/l07-kallsyms.txt` (names; its addresses are hex).

Question (ndmonlib BUGS M99): at a program's first start after log-in, lane 2 has D 000124, B 000201 and
L 001027 going into the program's first monitor call (GRAFS by LOAD-BINARY, BPUN-FILES; the command processor's
log-in register set M99 records). The LOAD-BINARY carve (`../CARVE-ANSWER-LOAD-BINARY-START-STATE-2026-12-25.md`)
has the start load every level-1 register from `ESCBL` (144330) with `LRB` and rewrite only P. So the three
values are whatever was last stored in `ESCBL`. Which code stores them?

## Every instruction in the resident code that addresses ESCBL [V]

The resident code holds the constant 144330 in four pool words: 002230, 013225, 014257, 017130. These are the
instructions that load it into X (P-relative `LDX` to those pool words), and what follows:

| Load of X | Routine (symbol at or just before) | What follows | Kind |
|---|---|---|---|
| 002174 | `ESCOP` 002170 (entered also from `XEROP` 002165, which jumps to 002174) | `SRB 10` at 002175: level 1's registers -> ESCBL; then ESCBL+1 := a word through pool 002225 | writer |
| 002207 | `XJABO` 002206 | `SRB 10` at 002210: level 1's registers -> ESCBL; then ESCBL+1 := a word through pool 002225; ESCBL+0 := word 25 of the block X points at (from pool 002200-1) | writer |
| 002215 | `XJABO`, after the above | `STA ,X 0`: ESCBL+0 (P) | writer of P only |
| 002425 | (B-relative, `LDX ,B -175`) | not read | [OPEN] |
| 013115 | `EDINB` 013075 | `LRB 4` at 013114 from X = B+7, then `SRB 40` at 013116 into ESCBL: an 8-word copy of a block at B+7 into ESCBL, through level 4's registers | copier |
| 017060 | `MENTR` 017045 (just after `MMLE` 017043, which is `MON 0`) | `LRB 4` at 017057 from X = B+7, then `SRB 40` at 017061 into ESCBL: the same copy | copier |
| 014220 | `RCOM` | ESCBL+0 := A, then the start (`LRB` of level 1 from ESCBL) | reader |

`SRB 10` / `SRB 40`: the level field is bits 3-6, so 152412 is level 1 and 152442 is level 4 [V arithmetic];
the disassembler's own text writes these as `SRB 10`, `SRB 40`, `LRB 1`, `LRB 4`.

So ESCBL gets the level-1 registers in two ways:
- **directly** (`ESCOP`/`XEROP`, `XJABO`): the registers level 1 holds at that moment, with word 1 (X) replaced
  [V for the instructions; I that these run when level 1 is interrupted: escape, error, job abort, as the
  names say];
- **by copy** (`EDINB`, `MENTR`): 8 words from B+7 [V]. If B there is the RT description + 1, B+7 is DPREG..DBREG,
  the RT program's saved registers (RT description words 10-17, `SINTRAN/OS/02-QUEUE-STRUCTURES-DETAILED.md`)
  [I: what B holds there was not traced]. Both copiers test word 22 of an X block against 2 before copying
  (013107-013111, 017051-017054) [V]; what that word is [OPEN].

## What this says about D 124, L 1027, B 201 [I]

The three values are not written as constants by any of these paths: they are register contents taken
from level 1 (directly) or from a saved register block (by copy). So they are the command processor's own
registers at the last of these events before LOAD-BINARY: most likely the copy in `MENTR` or `EDINB` of the
background program's saved registers, since no program and no escape ran between the log-in and the load in
the GRAFS row (only `SET-TERMINAL-TYPE 1,93`, a command). Which of the four paths ran last is [OPEN]; so is
where the command processor's registers get D 124, L 1027 and B 201 (L is a return address, 001027 in the
command processor's own code [I]).

## How to settle it on lane 2

A data watch is safer than a code breakpoint here: the 8b breakpoint at 032656 (PIL 2) never fired, so a
code address with a guessed level is not to be trusted. Proposed: one lane-2 boot of the GRAFS row with
nd100x's write watch on ESCBL's eight words (physical address of 144330 in the resident area, to be read from
the boot's page tables) and the MON trace, then read for each write: P, the level, and the words written.
The last writer before `LOAD-BINARY GRAFS` is the answer. Nothing should be built in sintranx before that
(M99 stays open).

## Measured on lane 2, 2026-12-25: the GRAFS start does not take D, L, B from ESCBL

One lane-2 boot of the GRAFS row (user BPUN-FILES: log in, `SET-TERMINAL-TYPE 1,93`, `LOAD-BINARY GRAFS`,
ESCAPE), with code breakpoints at any level set after the log-in on 002175, 002210, 002216, 013116, 017061
and on `RCOM` 014220 [V]:

- 002175 (`ESCOP`'s `SRB`) stopped twice, both at PIL 1 with PCR 035606: `ESCOP` runs on level 1 itself, so
  its `SRB` of level 1 saves its own registers.
  - after the log-in, before `SET-TERMINAL-TYPE`: ESCBL after the `SRB` = P 002176, X 144330, T 1, A 1, D 0,
    L 001133, status 5, B 000560;
  - at the ESCAPE after GRAFS: P 002176, X 144330, T 1, A 102, D 0, L 064362, status 044, B 044315.
- 002210, 002216, 013116, 017061 and `RCOM` 014220 never stopped, the GRAFS start included.
- GRAFS's first monitor call (167B) still had D 000124, L 001027, B 000201.

So the last write into ESCBL before the GRAFS start left D 0, L 001133, B 000560, and the start did not go
through `RCOM` at 014220. **The reading above ("the three values are whatever was last stored in ESCBL") is
contradicted for this case.** Either LOAD-BINARY starts a :BPUN by another path than `RCOM`, or `RCOM` runs
under a page table the breakpoint did not match [OPEN: which]. `ESCOP` was caught at PIL 1, so resident code
can be caught there. The LOAD-BINARY carve's step "RCOM ... LRB 10 from ESCBL" is now unconfirmed for a
:BPUN start. Next: a breakpoint at GRAFS's own first instruction, and the CPU trace ring, to see which code
jumps there.

### LOAD's own last jump (static, `../003-S3CP.dis`) [V]

`LOAD` (071001) does not reach `RCOM` itself. After `MON 50` (071016) it reads the file in a loop (071051-071107,
the `!` test at 071053 `SAT 41`), closes it with `MON 43` (071111), then:

- 071113 `LDA ,B -200`, 071114 `SKP IF DA EQL 0`, 071115 `JMP I 33` through pool 071150 = **014121**
  (`STUSE`, resident), when the word at B-200 is not 0;
- otherwise 071116 `JMP I ,B -36` (back to the caller).

So the start of a program loaded by `LOAD` goes straight to 014121 with the command processor's registers as
they are after `MON 43`, and only A is loaded on the way (071113). That matches `RCOM` (014220) not stopping in
the lane-2 run. The jump to `RCOM` through pool 070566 at 070556 is another path [OPEN: which command uses it].
From 014121 the carve has `SAA 0`, `MON 4`, `MON 3`, `IRW 20 DP` (level 2's P := `MSTUS` 032640), then
`XSETU` (013571), `LDX` ESCBL, `LRB 10` (`PROGRAM-START-REGISTERS-2026-12-25.md`). If that `LRB 10` ran in the
GRAFS start, D would be 0 as ESCBL held it; lane 2 has D 124. Whether `XSETU`'s `LRB` runs for this start is
[OPEN].

S3CP's symbol list has `BPUNL` at 030233; the pool words naming it are at 077127, 077614 and 115475, used by
`JPL I` at 077106, 077115, 077567, 077576, 115427 and 115456. None of them is in `LOAD`'s path above [V].

Expected path for the next lane-2 run, to check with breakpoints: 071115 -> 014121 -> 032640 -> 013571 -> the
`LRB` in `XSETU` -> GRAFS's first instruction; read D, L and B at each stop.

## Measured on lane 2, 2026-12-25, second run: the start path, and D 124 / L 1027 / B 201 in ESCBL

Same GRAFS row, code breakpoints set after `SET-TERMINAL-TYPE` [V]:

| Stop | PIL | What was read |
|---|---|---|
| 071115 (`LOAD`'s `JMP I` to 014121) | 1 (PVL 2), PCR 045606 | A 1, D 071077, T 101, X 0, L 071110, B 144200 |
| 014121 (`STUSE`) | - | reached next |
| 032640 (`MSTUS`) | - | reached next |
| 013571 (`XSETU`) | 2 | `LDA I`, `STA ,X 17`, `TRR PCR`, ..., `EXIT` back to `MSTUS` |
| 032642 (`MSTUS`: `LRB` of level 1, after `LDX` 144330) | 2, PCR 051606 | X 144330 |

At the `LRB` (032642), the eight words at 144330 read through level 2's DATA page table (`dspace:`) are
**P 000000, X 000024, T 000001, A 000000, D 000124, L 001027, status 000044, B 000201**: the log-in register set
of ndmonlib BUGS M99 exactly, with P 0, the start of GRAFS. Then `JMP I` (032643) to `PITEX` 032000.

So the start path for a :BPUN is `LOAD` 071115 -> 014121 -> `MSTUS` 032640 -> `XSETU` 013571 -> back in `MSTUS`,
`LDX` ESCBL, `LRB` (032642) -> `PITEX`. The `LRB` loads level 1 from ESCBL as level 2's data page table maps it.
The earlier reads of 144330 (first lane-2 run above) were plain virtual reads, not `dspace:` reads, and do not
match this. Why is [OPEN]. The PCRs read (045606 at 071115, 051606 at 032642, 035606 at 002175) all have data page
table field 7 [V: bits 10-7], so a different data page for level 1 and level 2 is not what the bits say [I]. **The D, L and B a program starts with ARE the ESCBL block's**, the copy level 2 sees.
Who wrote 000124, 001027 and 000201 into that copy is [OPEN]: the next measurement is a write watch on
`dspace:144330..144337@2` from the log-in on.

## Measured on lane 2, 2026-12-25, third run: the set is in ESCBL before LOAD-BINARY starts

Same row; all reads of 144330 through the data page table (`dspace:`) [V]:

- After the log-in, ESCOP's `SRB` (002175, PIL 1, PCR 035606) left P 002176, X 144330, T 1, A 1, D 0, L 001133,
  status 5, B 000560. Read the same through level 1's and level 2's data mapping, so it is one block.
- A store at 042357 (PIL 1, PCR 045606, `STA ,X 0` with X 144330) then put 176262 in word 0 only.
- At `LOAD`'s 071036 for `LOAD-BINARY GRAFS` (PIL 1, PCR 045606, X 144330), before `LOAD` writes anything,
  the block already held X 000024, T 1, A 0, D 000124, L 001027, status 044, B 000201 (word 0 105151).
- 032642 (`MSTUS`'s `LRB`) also runs for other starts (twice before `SET-TERMINAL-TYPE`, with the block as
  ESCOP left it), so it is the common start of level 1, not only of a :BPUN.

So M99's set is written into ESCBL after the ESCOP save and before `LOAD-BINARY` begins: during
`SET-TERMINAL-TYPE 1,93` or the command reading around it. The writer is [OPEN]. A write watch on 144330
(any page table) also stopped many times at 002040, after a `STA ,X 0` at 002037 with the alternative page
table bit set (`BSET ONE SSPTM` at 002036). That is a copy loop through the alternative page table. Whether one
of those stores is the writer, or they go to another page, is [OPEN]. Next: a breakpoint at 002037 with the
condition `X == 144334` (the D word), started after `SET-TERMINAL-TYPE`.

## Measured on lane 2, 2026-12-25, runs 4 and 5: one more copier, the set's writer still open

[V] unless marked:
- A data watch given as `dspace:144334@2` never stopped, not even on ESCOP's known write. Given as
  `dspace:144334` (no `@`), it stopped on that write at 002175. This is how nd100x defines `@N` on a watch: it
  stops only while the CPU runs at level N (`src/cpu/cpu_bkpt.c` line 787), and ESCOP writes at level 1. So
  `@N` names the writer's level, not the page table.
- With `dspace:144334` armed after the log-in, the stops were, in order:
  - 147705, PCR 026606 (data page table 11), a `BFILL` in a user page: not ESCBL;
  - **027107**, PIL 1, PCR 021606 (data page table 7), X 144330, B 144401: a copier at 027104-027106,
    `AAX 7` / `LRB 4` / `LDX` / `SRB 40`, which copies the eight words at B+7 = 144410 into ESCBL (the same form
    as `EDINB` and `MENTR`). Block after: P 176274, X 307, T 1, A 56, D 7, L 016556, status 5, B 473;
  - 002176 (`ESCOP`'s `SRB`, data page table 7): P 002176, X 144330, T 1, A 1, D 0, L 001133, status 5, B 000560;
  - many stops at 002040 (the fill loop), PCR 034406 and 034206 (data page tables 2 and 3): not ESCBL.
- Then code breakpoints on 027106, 013116, 017061, 002175, 002210 and 071036: none of the five writers stopped
  between `SET-TERMINAL-TYPE` and `LOAD`'s 071036, where the block already held X 24, T 1, A 0, D 124, L 1027,
  status 44, B 201.

So the set's writer is none of the five known writers [V for this run]. One of the fill-loop stores reaching
data page table 7 through the alternative page table is possible, but the fill stores one value and the set
has different words [I]. [OPEN]

## Measured on lane 2, 2026-12-25, runs 6 to 8: no CPU store to 144334 writes the set

[V] unless marked:
- A watch on virtual 144334 stops on a write to that address through any page table. Armed from log-in, it
  stopped only at ESCOP (002176), the copier (027106), the fill loop (002040) and 002440. The last two
  write through level 1's alternative page table (PCR 034206 is page table 7, alternative table 1), not
  ESCBL. The earlier reading "data page tables 2 and 3" for the fill loop was a misreading of that field.
- After `SET-TERMINAL-TYPE`, ESCBL's physical copy (page table 7 page 50 was frame 755 hex, so the block was at
  physical word 1D54D8 hex) already held X 24, T 1, A 0, D 124, L 1027, status 44, B 201. So no CPU store
  to virtual 144334 put the set there. It comes by a load of the frame (disc or DMA) or by a store through
  another virtual address of the same frame [I]. [OPEN]
- The frame is not the same in every boot: in run 8 that frame was zero after log-in. A stop at 075706
  (`IOX 1545`) into it in run 7 is therefore not shown to be ESCBL. [OPEN]
- Next: at `LOAD`'s 071036, read level 1's page-50 frame, then watch that physical frame from boot,
  checking first that it is the same frame in the new boot.

## The set is on the base pack's disc (2026-12-25)

[V], read in `ND5000.IMG` (read only), word-aligned, both byte orders:
- Only one copy, big-endian, at byte 5BF1B0 hex = disc page 2942, words 330-337:
  `105151 000024 000001 000000 000124 001027 000044 000201`. That is the whole block, P to B, at ESCBL's own offset in
  its page. Word 327 of the same page is `144000`. P `105151` is the P word seen at `LOAD`'s 071036 in run 5.
- NDFS object: `(SYSTEM)SEGFIL0:DATA`, page 2814 of its 10000 (the file starts at disc page 128).
- No segment in the pack's table (`ndtool --segments -v`, 87 entries, MADR to MADR+pages) covers SEGFIL0
  page 2814. S3ERRS, the only one loaded at 144000, has zeros at word 330. So the page lies outside every
  listed segment; that it is swap space is [I], not checked against SINTRAN's swap table.
- GRAFS.BPUN, DB-GRAFS.BPUN, MAIN-GRAFS.BPUN: no copy of the set.

## How a :BPUN start sets level 1's registers: what is read

| Step | Code | Mark |
|---|---|---|
| `LOAD` writes ESCBL+0 (P) | S3CP 071035-071036 | READ (`../CARVE-ANSWER-LOAD-BINARY-START-STATE-2026-12-25.md`) |
| `LOAD` clears ESCBL+6 bit 0 (PTM) | 071037-071041 | READ (same page) |
| `RCOM` writes ESCBL+0 and STS bit 0 from `BACTP` | 014220 on | READ, but `LOAD` does not go through it (measurement 1) |
| `STUSE`, `MSTUS`: `XSETU` sets PCR from `BACTP`, `LDX ESCBL`, `LRB` loads all 8 words | 014121, 032640-032643, 013571 | READ |
| X, T, A, D, L, B | none on this path | READ: nothing on the path above writes them |
| ESCAPE / log-in save: `ESCOP` `SRB` of its own registers | 002175 | READ, and measured at PIL 1 |
| `XJABO` 002210/002216, `EDINB` 013116, `MENTR` 017061, copier 027104-027106 | | READ as writers; none ran between `SET-TERMINAL-TYPE` and 071036 (run 5) |
| What brings the page with the old set into memory after log-in (swap-in, `IOX 1545` at 075706 seen in run 7) | | NOT READ |
| Whether log-in or ESCAPE clears X..B on another path | | NOT READ beyond the writers above; none found that clears |

So a :BPUN start writes only P and the PTM bit, sets PCR from `BACTP`, and takes X, T, A, D, L, status and B from
whatever ESCBL holds in the page in memory. On lane 2 that was the copy that came from the disc [V for the
words; that it came by a swap-in is I, NOT VALIDATED].

## GRAFS's own stack check (static read, 2026-12-25)

Source: `GRAFS.BPUN` from the test root's BPUN-FILES. Its preamble is a 37-word loader at 0 that reads
paper-tape words: X = load address (0), T = count (0, so 65536 words), the data, a checksum. The memory image
is therefore the 65536 words after the `!` + 4 bytes, loaded at 0. Disassembled with `nd100-dis`.

- READ: the text `" - STACK OVERFLOW -      L="` is in the image three times, at 064140, 065270 and 114706
  (three copies of the same run-time part [I]). The copy at 064140 is named by pool word 064366.
- READ: the code after it, 064206-064361, is a procedure-entry routine that builds a frame on a B-relative stack
  (`STX ,B -177`, `STA ,B -176`, `STX ,B -174`, `LDX ,X -175` and so on).
- READ: the test is at 064300 `SKP IF DL MLST SX`. If L is below X (unsigned), it returns normally through
  `JMP I ,B -174`. Otherwise it goes on to 064302 `T := L` and prints the message through `MON 2`/`MON 65`
  (064321-064354). So the number after `L=` is the L register at the test.
- READ: the first instruction, 064206 `SKP IF DX EQL 0`. With X = 0 on entry it takes 064210-064211
  (`LDX` of a pool address, `B := 0`). With X not 0 it skips that and builds the frame from the B it was given.
- [I], NOT VALIDATED: that this is the routine GRAFS's first procedure call enters; that X = 0 means "first
  call, set the stack up" and X not 0 means "a frame exists"; and what L and X hold at 064300 (the limit
  word B-175 and the new frame end, by my reading of the operands).
- NOT READ: GRAFS's own start code from its start address; the other two copies (065270, 114706); which
  copy the printed L=057327 comes from.

First prediction (X and B feed the check) is withdrawn; see the start trace below.

### GRAFS's first instructions (static)

- [I], NOT VALIDATED: GRAFS starts at 0. The tape has no start word after its checksum, the number before `!` is
  0, and the loader's own `JMP I` goes through word 043.
- READ, from 0: `LDX 12` (X := 070000), `LDT 12` (T := 002000), then a loop 002-006 that reads and writes one word
  per page and adds T to X until X = 0. So **X from the start is overwritten, and X is 0 when the loop ends**.
  Then `LDA I 5` / `STA I 5` copies the word at 167000 to 167127, and `JMP I 5` goes to **167136**.
- READ, 167136: `STA I 135` stores **A as the program got it**, then 167137-167140 store **L** (`A := L`, `STA I 134`).
  The words after that set up pointers with `,X` stores and sums (167141-167205). B is not read in the first
  40 instructions.
- NOT READ: the path from 167136 to the first call of 064206. Nine pool words hold 064206 (047111, 047147,
  047224, 047257, 047344, 047373, 047462, 047530, 047576); which call comes first is not traced.

Prediction for the mirror test [I]: X from the start does not reach 064206, because the loop at 000 sets it to
0. The registers GRAFS keeps from the start are **A and L** (167136-167140). Lane 2 gives A 0 and L 1027.

### What nd100x and sintranx give a :BPUN start (m11's pinned sources)

- READ, nd100x a05b838 `src/ndmon/nd100_run.c:452` `nd100_run_start_at`: sets the page-table setting and PTM
  (`machine_prog_set_start_map(false)`), sets P, starts the CPU. X, T, A, D, L, status (other bits) and B are not written.
- READ, sintranx d778446 `src/subsys/nd100/nd100.c:122-135`: LOAD-BINARY does no load and no reset, and
  calls `nd100_run_start_at`. The registers "stay as the last run left them".
- READ, nd100x a05b838 `src/ndmon/nd100_run.c:408` `nd100_run_load_empty`: a new terminal memory runs `cpu_reset()`,
  which sets the registers to 0 [I for "to 0": cpu_reset not read].
- READ, nd100x a05b838 `src/cpu/cpu.c:1725` `cpu_reset` = `clear_memory()` + `cpu_reset_keep_memory()`
  (1734): `memset(g_reg, 0, ...)` sets every register of every level to 0, then status gets the ND-100 indicator bit
  and CSR bit 2. So after a new terminal memory, A = 0 and L = 0.
- So on sintranx, A and L at GRAFS's start are what the CPU held after the last program run in that session,
  or 0 if none ran. Not measured: the values in the GRAFS row.

### Where GRAFS uses the start L (static)

- READ, pool from 167273: start A is kept in 167134, start L in 167006.
- READ, 167206-167215 copy loop; 167221 and 167266 `MON 167` (AttachSegment).
- READ, 167240-167243: `A := (167307)`, `T := (167312)`; if equal it goes to 167244, else to 167250.
  - 167244-167246: `L := start L` (from 167006), then `JMP I ,B -175`: an indirect jump through the word at B-175,
    with B as the program got it.
  - 167250-167272: `P := (167312)` path, then the second `MON 167`, then `L := start L` again (167267-167270),
    `LDF`, and `EXIT`: a jump to the start L.
- So GRAFS's set-up ends with a jump to **the L it was started with** (167272 `EXIT`) or through **B-175**
  (167246). Which branch runs depends on the two words compared at 167242. NOT READ: their values at run time.
- READ: 001027 (lane 2's L) disassembles as `AAA -1`, `STA I ,B -162`, `JMP 14`, then words that look like data. That
  it is a real entry is [I], NOT VALIDATED.

Prediction for the mirror test [I]: the start **L** (and, on the other branch, **B**) decide where GRAFS goes after
its set-up. On lane 2 they are 1027 and 201. On sintranx after a fresh memory they are 0 and 0, so the `EXIT` at
167272 would jump to 0 and run the start code again. That GRAFS really depends on a leftover L is unlikely for a
program that works on real machines, so the open question becomes whether SINTRAN gives L a value at a :BPUN
start that this carve has not found yet.

## Who sets level 1's L and B on the way in (static, 2026-12-25)

Block order is P X T A D L STS B, so L is ESCBL+5 (144335) and B is ESCBL+7 (144337).
- READ, MSTUS (S3IMPIT 032640-032643): `JPL I` to XSETU, `LDX` ESCBL, `LRB 1`, `JMP I` to PITEX (032000). The `JPL`
  sets level 2's own L. Level 1's L and B come only from ESCBL+5 and ESCBL+7 through the `LRB`.
- READ, XSETU (resident 013571-013601): `A := BACTP`, `D := X`, `X :=` (013603), `STA ,X 17`, `AND 077777`,
  `TRR PCR`, `X := D`, `STZ I -10`, `EXIT`. It does not write level 1's registers or ESCBL.
- READ, PITEX (032000-032047, the first 40 words): level-2 code (`ION`/`IOF`, queue walk, `MST`/`MCL PID`). No
  write to level 1's registers or ESCBL there. NOT READ: PITEX after 032047.
- So nothing on the path from LOAD to P sets L or B. [V for the code read]
- READ, what is at 001027 in level 1's context: page 0 of page table 7 is frame 0 (the resident area), so
  001027 is resident common code: `LDD I ,B 0` in a copy loop at 001024-001037 that switches the alternative page
  table on and off around each read (`BSET ONE SSPTM` / `BSET ZRO SSPTM`). 001026 is a `BSET`, not a `JPL`, so
  L = 001027 is not the return address of a call made from 001026. Nearest symbol: `GND5P=001016`; no routine name
  found in SYMBOL-1-LIST.
- NOT READ: which code first saved a block with P 105151 and L 001027 (the copy on the pack). No writer of ESCBL+5
  on its own was searched for.

Reading [I]: the L and B that GRAFS sets out with on lane 2 are a leftover from whatever last saved the block
on the pack, not a value SINTRAN sets at the start.

## Side carve: what the :PROG loader does with a page-index hole (KALENDER, 2026-12-25)

KALENDER.PROG (user NO-GA, on `SMD0-L.IMG` and in the test root) has zero page-index entries (holes) at file pages
3, 5, 12, 14; its entry code (137650) is in hole page 5 [V, ndfs-py `get_file_blocks`].

Resident L07 code read:
- READ, 013667-013672: the bank-1 check (`LDD ,X 2`, `SKP IF DD MGRE SA`, else `JMP` 013766, `LDA` 014027 = 325B
  WRONG FORMAT).
- READ, 013673 `JPL I` through 014016 = **002063**, and 013732 the same: the loader's transfer routine.
- READ, 002063-002146 (symbols `EPWDE=002063`, `EPWUP=002064`): it sets PCR, switches the alternative page table on
  around `EXR SD` (002116 and 002134) and off after, and takes the error exit on `JAF`. `EXR SD` runs the instruction
  in D. The pool words at 013625/013626 are `MON 117` (RFILE, read from file) and `MON 120` (WFILE) [V].
  So the pages come in with a **MON 117 read** into the program's page table [I for "D holds the MON 117 word"].
- READ, 013767-013774: after the transfer, `SAT 22` / `SKP IF DA EQL ST`: if the error is 22B (NO SUCH PAGE), A :=
  word 014030 = 000310, and it goes to `MON 64` (013721) to print the message. Other errors go to 013775.
- NOT READ: what MON 117 returns for a hole page (that is in the file system, S3FS); what message 310B is.

Prediction for the SMD0-L row [I, NOT VALIDATED]: if RFILE answers a hole page with error 22B, SINTRAN does not
start KALENDER and prints the message for 310B; sintranx loads the hole as zeros and starts it (ERROR 24 AT
140351). nd100x's own note for an empty :PROG says lane 2 printed NO SUCH PAGE (22B), which does not fit the 22B to
310B swap above, so that branch may be on another path. The SMD0-L boot decides.

## Related pages

- `../CARVE-ANSWER-LOAD-BINARY-START-STATE-2026-12-25.md` (the reader: LOAD, RCOM, the start)
- `PROGRAM-START-REGISTERS-2026-12-25.md`
- `../kernel-carving/TERMINAL-ESCAPE/README.md` (the escape path)

## Follow-up: which read gives warning 310B, and does KALENDER's hole reach it (resident L07)

Read in `../../resident/SINTRAN-DATA_commoncode.dis` and SYMBOL-1-LIST (L07). [V] read, [I] inferred.

- Text of 310B [V, System Supervisor ND-30.003.7, see `PROG-LOADER-2BANK-WARNING.md`]: "NO SUCH PAGE IN DATA BANK,
  PROGRAM STARTS AS 1-BANK". A warning, printed with MON 64.
- Pool cells [V]: 014016 = 002063 (EPWDE, the transfer), 014025 = 004116 (ALTOF/SINAL), 014030 = 000310.
- 004116-004133 (ALTOF) [V]: IOF, saves A and X, sets PCR, restores A and X, ION, EXIT. It keeps A, so after it A is
  still the error number from the transfer.
- **Bank-1 read** [V]: 013673 `JPL I` EPWDE; error return 013674 `JMP 013775`. No 22B test on this path.
- **Bank-2 read** [V]: 013730-013732 (X := header, D := word 4, `JPL I` EPWDE); error return 013733 `JMP 013767`:
  ALTOF, then `SAT 22`, `SKP IF DA EQL ST`: if the error is 22B, A := 310 and `JMP 013721` = `MON 64`, then
  013722 `JMP 013742`: the program goes on without bank 2. Any other error goes to 013775.
- **So INST-ENCRYPT-A01 on lane 2** (`~/mlow-keep/b9b-transcript.txt` lines 129-135: the 310B text, then it ran until
  ESCAPE, "USER BREAK AT 1742B") **is the bank-2 path**: its bank-2 read answered 22B [I: 22B is the only error
  that gives this text].
- **KALENDER is NOT on that path** [V for the hole place]: the hole that matters (page 5, 136231-140230) is in bank 1
  (file offset 512 onward). A bank-1 read error goes to 013775, never to the 310B swap. This withdraws my earlier
  prediction that KALENDER would print 310B.
- NOT READ: what 013775 onward does with a bank-1 error (prints which message, or stops the start); what MON 117
  (RFILE, in S3FS) answers for a hole page (22B, another error, or zeros). The SMD0-L boot of MON lane low decides
  the second one.

For sintranx [I]: the 310B warning belongs only to a failed bank-2 read with error 22B; a failed bank-1 read must not
start the program at all.

### What a first-bank read error does (013775 onward) [V code, symbols from SYMBOL-1-LIST L07]

- 013775 `JPL I` ALTOF (page table back); 013776 D := A (the error number); 013777 A := M[145572]; `JMP 013756`.
- 013756-013762: if A = 2, T := M[145570] (`2BOLD`, the segment number saved at 013653) and `JPL I` 004735: the old
  segment number goes back into the RT description.
- 013763-013765: T := M[145566] (`2BLRE`), A := D, P := T. So the loader **returns to the address saved in 2BLRE
  with the error number in A**. It does not print anything itself and does not start the program.
- NOT READ: the caller behind 2BLRE, which prints the error (with MON 64 or the command processor's own message).
- What M[145572] = 2 means is NOT READ (no symbol for 145572 in SYMBOL-1-LIST; [I] a "segment swapped" flag).

### What the file system answers for a missing page (S3FS) [V in `../file-system-s3fs/routines/074521-GPADR`]

- GPREA (074516B, the read entry of GPADR) answers **error 22B** for a page that is not in the file's index. RINDX
  (051453B) reads a hole's pointer as 0.
- GPREA's callers listed in `../file-system-s3fs/ROUTINE-INDEX.md` are CPFIL, PCRMA and RSSPG. RFILE (102130B) and
  XRFIL (026405B) are 2-word entries there; the path from MON 117 to GPREA is **NOT FOLLOWED** here. So "RFILE
  answers 22B for a hole" is [I], not read.
- If it holds, the order on lane 2 for KALENDER is [I]: the first-bank read fails with 22B, the loader returns 22B
  through 2BLRE, and SINTRAN refuses the start with error 22B (NO SUCH PAGE). That matches what an empty :PROG gave
  on lane 2 (NO SUCH PAGE). MON lane low's SMD0-L boot decides it.

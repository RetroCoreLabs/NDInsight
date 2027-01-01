# The registers a program starts with in SINTRAN L07: the block ESCBL

When SINTRAN L07 starts a program, it loads all eight registers of level 1 from one block, `ESCBL` (144330), and
writes only P and one status bit in it first. The other registers are whatever the block already held. This page
says which code writes the block, how the start runs, and what one program (GRAFS) does with the left-over values.

All numbers octal unless said. [V] read in the bytes, or measured on SINTRAN III L running on the nd100x emulator
("measured"). [I] inferred. [OPEN] not known.
Files read: `../../resident/SINTRAN-DATA_commoncode.bin` and `.dis` (the resident code, word address = file word),
`../003-S3CP.dis`, `026-S3IMPIT`, and the L07 symbol lists in `SINTRAN/NPL-SOURCE/SYMBOLS/L07/`.

The order in the block is P X T A D L STS B, so L is ESCBL+5 (144335) and B is ESCBL+7 (144337).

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

One more copier was caught running: 027104-027106 (`AAX 7` / `LRB 4` / `LDX` / `SRB 40`), with B 144401: it copies
the eight words at B+7 = 144410 into ESCBL [V, measured]. A store at 042357 (`STA ,X 0` with X 144330) writes word 0 only
[V, measured].

`SRB 10` / `SRB 40`: the level field is bits 3-6, so 152412 is level 1 and 152442 is level 4 [V arithmetic];
the disassembler's own text writes these as `SRB 10`, `SRB 40`, `LRB 1`, `LRB 4`.

So ESCBL gets the level-1 registers in two ways:
- **directly** (`ESCOP`/`XEROP`, `XJABO`): the registers level 1 holds at that moment, with word 1 (X) replaced [V].
  `ESCOP` runs on level 1 itself, so its `SRB` saves its own registers. It was seen to run at log-in and at ESCAPE
  [V, measured];
- **by copy** (`EDINB`, `MENTR`, 027104): 8 words from B+7 [V]. If B there is the RT description + 1, B+7 is DPREG..DBREG,
  the RT program's saved registers (RT description words 10-17, `SINTRAN/OS/02-QUEUE-STRUCTURES-DETAILED.md`)
  [I: what B holds there was not traced]. `EDINB` and `MENTR` test word 22 of an X block against 2 before copying
  (013107-013111, 017051-017054) [V]; what that word is [OPEN].

## How a program loaded by LOAD-BINARY starts [V]

`LOAD` (S3CP 071001), after `MON 50` (071016), reads the file in a loop (071051-071107,
the `!` test at 071053 `SAT 41`) and closes it with `MON 43` (071111). Then:

- 071113 `LDA ,B -200`, 071114 `SKP IF DA EQL 0`, 071115 `JMP I 33` through pool 071150 = **014121**
  (`STUSE`, resident), when the word at B-200 is not 0;
- otherwise 071116 `JMP I ,B -36` (back to the caller).

It does not go through `RCOM` (014220); a breakpoint there never stopped [V, measured]. The jump to `RCOM` through pool 070566 at 070556
is another path [OPEN: which command uses it].

| Step | Code |
|---|---|
| `LOAD` writes ESCBL+0 (P) | S3CP 071035-071036 |
| `LOAD` clears ESCBL+6 bit 0 (PTM) | 071037-071041 |
| `STUSE`: `SAA 0`, `MON 4`, `MON 3`; level 2's P := `MSTUS`; level 2 started | 014121-014143 |
| `MSTUS` (S3IMPIT): `JPL I` to `XSETU`, `LDX` ESCBL, `LRB 1`, `JMP I` to `PITEX` (032000) | 032640-032643 |
| `XSETU`: `A := BACTP`, `AND 077777`, `TRR PCR` | resident 013571-013601 |
| X, T, A, D, L, B | nothing on this path writes them |

`XSETU` also does `D := X`, `X :=` (013603), `STA ,X 17`, `X := D`, `STZ I -10`, `EXIT`; it does not write level 1's registers
or ESCBL. `PITEX` was read to 032047: level-2 code (`ION`/`IOF`, queue walk, `MST`/`MCL PID`) with no write to level 1's
registers or ESCBL. `MSTUS` is the common start of level 1, not only of a :BPUN [V, measured].

The stops in one start of GRAFS [V, measured]:

| Stop | PIL | What was read |
|---|---|---|
| 071115 (`LOAD`'s `JMP I` to 014121) | 1 (PVL 2), PCR 045606 | A 1, D 071077, T 101, X 0, L 071110, B 144200 |
| 014121 (`STUSE`) | - | reached next |
| 032640 (`MSTUS`) | - | reached next |
| 013571 (`XSETU`) | 2 | then back to `MSTUS` |
| 032642 (`MSTUS`: `LRB` of level 1, after `LDX` 144330) | 2, PCR 051606 | X 144330 |

At the `LRB` (032642) the eight words were **P 000000, X 000024, T 000001, A 000000, D 000124, L 001027,
status 000044, B 000201**, and GRAFS's first monitor call (167B) had D 000124, L 001027, B 000201.

To see these words in a debugger, read ESCBL through the DATA page table of the running level. A plain virtual
read gave other values.

S3CP's symbol list has `BPUNL` at 030233; the pool words naming it are at 077127, 077614 and 115475, used by
`JPL I` at 077106, 077115, 077567, 077576, 115427 and 115456. None of them is in `LOAD`'s path above [V].

## Where the left-over values come from

- After the log-in, `ESCOP`'s `SRB` (002175, PIL 1, PCR 035606) left P 002176, X 144330, T 1, A 1, D 0, L 001133,
  status 5, B 000560. At an ESCAPE from GRAFS it left P 002176, X 144330, T 1, A 102, D 0, L 064362, status 044,
  B 044315 [V, measured].
- The copier at 027106 left P 176274, X 307, T 1, A 56, D 7, L 016556, status 5, B 473 in one run [V, measured].
- At `LOAD`'s 071036, before `LOAD` writes anything, the block already held X 000024, T 1, A 0, D 000124, L 001027,
  status 044, B 000201, with 105151 in word 0 [V, measured]. None of the writers in the table above ran between the
  command before it (`SET-TERMINAL-TYPE 1,93`) and this point, and no store to virtual address 144334 put the set there [V, measured].
- The same eight words, `105151 000024 000001 000000 000124 001027 000044 000201`, are on the disc of that system: at ESCBL's own
  offset (words 330-337) in page 2814 (decimal) of `(SYSTEM)SEGFIL0:DATA` [V]. No segment in the pack's segment table covers that page.
  That it is swap space, and that the page was swapped in, is [I].

So the D, L and B this program starts with are a left-over from whatever last saved the block on that disc, not values SINTRAN
sets at the start [I]. 001027 is in resident common code: `LDD I ,B 0` in a copy loop at 001024-001037 that switches the
alternative page table on and off around each read (`BSET ONE SSPTM` / `BSET ZRO SSPTM`). 001026 is a `BSET`, not a `JPL`, so
L = 001027 is not the return address of a call made from 001026. Nearest symbol: `GND5P=001016`. Which code first saved the block is [OPEN].

## What GRAFS does with its start registers

`GRAFS.BPUN` (user BPUN-FILES) has a 37-word loader at 0 that reads paper-tape words: X = load address (0), T = count (0, so 65536
words), the data, a checksum. The memory image is the 65536 words after the `!` + 4 bytes, loaded at 0. All read from the file with
`nd100-dis`; nothing in this part was measured.

- GRAFS starts at 0 [I]: the tape has no start word after its checksum, the number before `!` is
  0, and the loader's own `JMP I` goes through word 043.
- From 0: `LDX 12` (X := 070000), `LDT 12` (T := 002000), then a loop 002-006 that reads and writes one word
  per page and adds T to X until X = 0. So **X from the start is overwritten, and X is 0 when the loop ends**.
  Then `LDA I 5` / `STA I 5` copies the word at 167000 to 167127, and `JMP I 5` goes to **167136**.
- 167136: `STA I 135` stores **A as the program got it** (in 167134), then 167137-167140 store **L** (`A := L`, `STA I 134`, in 167006).
  The words after that set up pointers with `,X` stores and sums (167141-167205). B is not read in the first
  40 instructions. 167206-167215 is a copy loop; 167221 and 167266 are `MON 167` (AttachSegment).
- 167240-167243: `A := (167307)`, `T := (167312)`; if equal it goes to 167244, else to 167250.
  - 167244-167246: `L := start L` (from 167006), then `JMP I ,B -175`: an indirect jump through the word at B-175,
    with B as the program got it.
  - 167250-167272: `P := (167312)` path, then the second `MON 167`, then `L := start L` again (167267-167270),
    `LDF`, and `EXIT`: a jump to the start L.
- So GRAFS's set-up ends with a jump to **the L it was started with** (167272 `EXIT`) or through **B-175**
  (167246). Which branch runs depends on the two words compared at 167242; their values at run time are [OPEN].
  001027 disassembles as `AAA -1`, `STA I ,B -162`, `JMP 14`, then words that look like data; whether it is a real entry is [OPEN].

Its stack check:

- The text `" - STACK OVERFLOW -      L="` is in the image three times, at 064140, 065270 and 114706
  (three copies of the same run-time part [I]). The copy at 064140 is named by pool word 064366.
- 064206-064361 is a procedure-entry routine that builds a frame on a B-relative stack
  (`STX ,B -177`, `STA ,B -176`, `STX ,B -174`, `LDX ,X -175` and so on). Nine pool words hold 064206 (047111, 047147,
  047224, 047257, 047344, 047373, 047462, 047530, 047576).
- The test is at 064300 `SKP IF DL MLST SX`. If L is below X (unsigned), it returns normally through
  `JMP I ,B -174`. Otherwise it goes on to 064302 `T := L` and prints the message through `MON 2`/`MON 65`
  (064321-064354). So the number after `L=` is the L register at the test.
- The first instruction, 064206, is `SKP IF DX EQL 0`. With X = 0 on entry it takes 064210-064211
  (`LDX` of a pool address, `B := 0`). With X not 0 it skips that and builds the frame from the B it was given.
  That X = 0 means "first call, set the stack up" is [I].

## What the :PROG loader does when a page of the file is missing

A :PROG file can have holes: pages with no entry in the file's page index. Example: KALENDER.PROG (user NO-GA) has
holes at file pages 3, 5, 12 and 14 (decimal), and its entry code (137650) is in hole page 5 (136231-140230) [V].

The loader, resident code [V]:

- 013667-013672: the bank-1 check (`LDD ,X 2`, `SKP IF DD MGRE SA`, else `JMP` 013766, `LDA` 014027 = 325B
  WRONG FORMAT).
- The transfer routine is `EPWDE` 002063 (`EPWUP=002064`), called at 013673 and 013732 through 014016. 002063-002146 sets PCR, switches
  the alternative page table on around `EXR SD` (002116 and 002134) and off after, and takes the error exit on `JAF`. `EXR SD` runs the
  instruction in D. The pool words at 013625/013626 are `MON 117` (RFILE, read from file) and `MON 120` (WFILE).
  So the pages come in with a **MON 117 read** into the program's page table [I for "D holds the MON 117 word"].
- `ALTOF` 004116-004133 (pool 014025; the same address is `SINAL`): IOF, saves A and X, sets PCR, restores A and X, ION, EXIT. A keeps the error
  number.

**An error on the first bank** (013673, error return 013674 `JMP 013775`): the program is not started. 013775 calls `ALTOF`; 013776 D := A
(the error number); 013777 A := M[145572]; `JMP 013756`. 013756-013762: if A = 2, T := M[145570] (`2BOLD`, the segment number saved at 013653)
and `JPL I` 004735: the old segment number goes back into the RT description. 013763-013765: T := M[145566] (`2BLRE`), A := D, P := T.
So the loader **returns to the address saved in 2BLRE with the error number in A**; the caller prints it. What M[145572] = 2 means,
and the caller behind 2BLRE, were not read.

**An error on the second bank** (013730-013732, error return 013733 `JMP 013767`): after `ALTOF`, `SAT 22` / `SKP IF DA EQL ST`: if the error is
22B (NO SUCH PAGE), A := 310 (pool 014030), `MON 64` (013721) prints the warning, and 013722 `JMP 013742` goes on without bank 2. Any other error goes to
013775. The text of 310B is "NO SUCH PAGE IN DATA BANK, PROGRAM STARTS AS 1-BANK" (System Supervisor ND-30.003.7, see
`PROG-LOADER-2BANK-WARNING.md`). INST-ENCRYPT-A01 was seen to print it and run on, on the nd100x emulator.

**What the file system answers for a hole** [V in `../file-system-s3fs/routines/074521-GPADR`]: GPREA (074516B, the read entry of GPADR) answers
**error 22B** for a page that is not in the file's index; RINDX (051453B) reads a hole's pointer as 0. GPREA's callers in
`../file-system-s3fs/ROUTINE-INDEX.md` are CPFIL, PCRMA and RSSPG. The path from MON 117 (RFILE 102130B, XRFIL 026405B) to GPREA was not followed,
so that MON 117 answers 22B for a hole is [I]. If it does, KALENDER is refused with error 22B (NO SUCH PAGE). An empty :PROG file was seen
to give NO SUCH PAGE on the nd100x emulator.

## Related pages

- `../CARVE-ANSWER-LOAD-BINARY-START-STATE-2026-12-25.md` (LOAD and the page-table setting)
- `PROGRAM-START-REGISTERS-2026-12-25.md` (STUSE and MSTUS word by word)
- `../kernel-carving/TERMINAL-ESCAPE/README.md` (the escape path)

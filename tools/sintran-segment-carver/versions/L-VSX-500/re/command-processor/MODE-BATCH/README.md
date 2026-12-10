# MODE and BATCH in SINTRAN III L07 - the job runner, carved

Carve of how SINTRAN III VSX/500 L runs a job of command lines: the MODE command, the line reader in
a job, the abort, the end of a level, and what is proven so far of BATCH. Base: segment 003-S3CP
(`../../003-S3CP.dis`, base `030000`), segment 041-S3IMED (base `026000`), the resident words named by
label JABOR / TOUS / NWBPA. Marks: **[byte]** read from the carved words in order, **[label]** a symbol
name from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT` (a hint), **[inferred]**,
**[not known]**, **[lane 2]** measured on the emulated SINTRAN (`TEST-VECTORS.md`). All numbers octal.

**State: the MODE part is carved and checked against lane 2; the BATCH part is partial** (see the end).

| File | Routine |
|---|---|
| `MODE-102555.md` | MODE, and the helpers `102523` / `102540` (what TERMINAL and an empty parameter mean) |
| `GCOM-035567.md` | reading one command line in a job: skip CR and spaces, `@` test, TAB, the batch abort check |
| `TCI-027032.md` | one job character: MON 1 on file 1, parity bit cleared, capitals, CR LF written after CR |
| `NWBPA-042452.md` | the end of one MODE level: close its files, go back to the saved ones |
| `ABORT-JABOR-015772.md` | the abort: ILLEGAL COMMAND / MODE STACK OVERFLOW -> JABOR -> `*** BATCH JOB ABORTED ***` -> unwind all |
| `BATCH-103047.md` | BATCH, the batch table, ABORT-BATCH head, the batch end - PARTIAL |
| `APPEND-BATCH-103354.md` | APPEND-BATCH, the queue entry as a byte ring (words 14, 15, 20, 21 of the record), where the batch log-in sits - PARTIAL |
| `TEST-VECTORS.md` | job files with the exact output of lane 2; the 8 COSMOS mode files |

Corrections to the older notes in `..`: `ITEM1` and `ITEM4` read `JAF` the wrong way round in two places.
GCOM calls the line editor at the terminal and its own loop in a job (not the other way), and MODE's empty
parameter is the terminal at the terminal and the current file in a job (not the other way).

## The state

| Cell | Address | Label | Meaning |
|---|---|---|---|
| B-103 | `144075` | BCHFL | 0 none, 2 MODE job, 1 batch job, -1 batch process with no job |
| B-147 | `144031` | TTNO | the own terminal's file number |
| [B-146]+26 | | RIFIL | the file the terminal input (file 1 of every program) comes from |
| [[B-146]+12]+23 | | DFOPP, ROFIL | the file the terminal output (file 1) goes to |
| B-52 | `144126` | | MODE stack depth in words, 2 a level |
| M[B-51] | | | the MODE stack: (input, output) of every level left |
| M[`145444`] | | | the limit on B-52: 20 decimal on lane 2 (10 saved levels, 11 jobs) |
| [B-146]+20 | | | the batch number of a batch process |
| M[B-66] | | | the batch table: count, then 4 words a process, word 4n-3 the state (< 0 aborted) |

The resident uses the same fields for file 1 of a background program: `RP-P2-MONCALLS.NPL` lines
2611-2615 (`IF PBCHFLAG=0 THEN PTTNO ELSE X.RIFIL / X.DFOPP.ROFIL`) [byte in the NPL source].

## The flow of a MODE job

1. **MODE `102555`** (at the terminal or in a job): if B-52 >= M[`145444`]: `$ MODE STACK OVERFLOW`,
   abort. In a job, push (RIFIL, ROFIL). Input parameter: open for read with the first default type,
   on error `056` with the second (lane 2: `:MODE`, then `:SYMB`); TERMINAL is the terminal (in batch: the
   job's input); no name is the terminal (in a job: the job's input). **RIFIL := the new input - now**.
   Output parameter (a question here reads its answer from the new input); open for write, `:SYMB`;
   TERMINAL / no name as above. ROFIL := it. B-103 := 2 unless it was 1.
2. **Each command line**: GCOM `035567` reads characters by TCI `027032` = MON 1 on file 1 = RIFIL.
   The monitor echoes each byte to ROFIL as it is in the file (lane 2); TCI clears the parity bit, makes
   lower case capitals, and after a CR writes CR LF. GCOM skips CRs and spaces, keeps the first other
   character, reads to the CR (TAB -> space), and if the first character was not `@` jumps to ILLEGAL
   COMMAND. The rest of the line goes to SINCO as at the terminal. LF bytes never reach GCOM: the monitor
   drops them [lane 2; resident code not carved].
3. **A question asked by a command in a job** (an AGPAR question: INPUT FILE, OUTPUT FILE, HELP's
   OUTPUT FILE) prints its text and takes the next **command line** of the job through the same reader: it
   must start with `@` or the job aborts (vector Q1) [lane 2; AGPAR `035705` not walked]. The file-system
   commands (CREATE-FILE, LIST-FILES, ...) ask nothing in a job [lane 2, earlier MP vectors].
4. **A program** started from the job reads its terminal (file 1) from RIFIL and writes it to ROFIL by the
   monitor - RT-LOADER, SINTRAN-SERVICE-PROGRAM, LOOK and every other program get the job's next lines,
   with no `@` rule [byte in the NPL for the file 1 switch; lane 2 BRF-LINKER].
5. **A command's own error** (NO SUCH FILE NAME, ...) is printed and the job goes on [lane 2].
6. **Abort** (ILLEGAL COMMAND, MODE STACK OVERFLOW, a MODE file that does not open, an answer without
   `@`): JABOR `015772` -> `\r\n *** BATCH JOB ABORTED ***\r\n` (`067057`) -> TOUS -> restart `050015`: CR
   LF, B-103 := 0, close RIFIL and ROFIL and every saved file of every level. All levels end at once.
7. **End of a level**: NWBPA `042452` closes the level's own input and output (not a file an outer level
   also uses), restores the saved pair and goes on with the outer job's next line. The end of an inner
   level prints nothing; the outermost job ends with one CR LF (MMI) - where that CR LF is written is
   [not carved].

ESCAPE in a job, the end-of-file signal itself (the resident's MON 1 on a job file), and the echo are in
the resident and are **not carved**.

## Differences from ndmonlib (`~/repos/ndmonlib` at `3fa90ea`; NOT edited)

`mon_mode.c`, `mon_command_line.c`, `mon_batch.c` are in `src/support/`; the depth limit is in
`include/ndmon/mon_mode.h`.

| ndmonlib | SINTRAN | Difference |
|---|---|---|
| `mon_mode.h:35` `MON_MODE_DEPTH_MAX 10`; `mon_mode.c:172-176` stops by name | `102560`-`102566`, vector Q5 | real: 11 jobs open, the 12th MODE prints `\r\n MODE STACK OVERFLOW` and aborts the job |
| `mon_command_line.c:1522` (MODE row asks both questions first), `:752-788` | `102640` before `102644`, vector Q1 | real switches the input before the output parameter; a question for the output reads the NEW file |
| `mon_mode.c:252-272` `mon_mode_question` takes the next line as it stands | GCOM `035641`, vector Q1 | real reads an answer in a job as a command line: no `@` -> ILLEGAL COMMAND, abort; the `@` is not part of the answer [inferred from MP3/MP6] |
| `mon_command_line.c:774` an empty output is the terminal (`out_file = 0`), also in a job | `102660`-`102666`, vector Q2 | real, in a job: the job's current output file (the inner job writes into the outer output file) |
| `mon_mode.c:200` and `:314` a CR LF at begin and at end of every level | vector Q2 | real: nested level adds one CR LF in all (after the `@MODE` line), none at its end |
| `mon_mode.c:213`, `:302-307`, `:309-329` abort: a flag, then each level ends by `mon_mode_end` (a CR LF each) | `050057`-`050110` | real: one CR LF, then all levels closed at once |
| `mon_mode.c:229-235` a line of spaces stops by name | GCOM `035613`-`035622`, vector Q3 | real: echoed, passed over |
| `mon_mode.c:246` the line handed on as it stands | GCOM `035625`-`035630`, TCI `027071`-`027077` | real: TAB made a space; `a`-`z` and `{ \| }` made `A`-`Z` and `[ \ ]` |
| `mon_mode.c:190` parity cleared on load, `:318` even parity added to all output | vector Q4 | real echoes each byte as it is in the file (a bare `015` stays `015`); only the command processor's own output gets parity |
| `mon_mode.c:242-245` `@` alone / `@ ` decided in the job reader | GCOM hands the line to SINCO | the rule is SINCO's; same bytes on lane 2 |
| `mon_mode.c:278-281` a program reading a job with an output file stops by name | RIFIL / ROFIL, NPL `RP-P2-MONCALLS.NPL:2611-2615` | real: the program reads RIFIL whatever the output is |
| `mon_command_line.c:757` `MODE ,TERMINAL` / empty input stops by name | `102631`-`102633`, `102523` | real: the input is the terminal (TTNO) |
| `mon_command_line.c:758-761` second type only when the name has no `:` | `102614`-`102622` | real retries on error `056` always (same effect when the type is given) |
| `mon_command_line.c:763-769` other input errors stop by name | `102617`, `102623` | real: any error -> the error exit B-40 (printed, abort in a job) |
| none (no `MODE STACK OVERFLOW`, no `$` texts) | `102510`, `031054`, `031073` | the texts in the segment; ndmonlib writes the CR LF of the abort text inside each error text instead |
| `mon_batch.c:23-51` a batch process is a session record only | `103113`-`103166`, `066663`-`066741` | real: B-103 := -1, B-52 := 0, an RT program started, after a job `$ BATCH USER LOGGED OUT AT` and back to -1; no job runner in ndmonlib |
| `mon_command_line.c:1096` BATCH with a number stops by name | `103061`-`103076` | real: BATCH n starts process n; n = 0 or above the count `$BATCH NOT AVAILABLE`; already running: nothing printed |
| `mon_batch.c:29-31` all running: stops by name | `103106`-`103112` | real: `$NO BATCH AVAILABLE` |
| `mon_command_line.c:1165-1172` ABORT-BATCH other than 1-5, 9: stops by name | `105001`-`105012` | real: n <= 0 or n > count: `$ NO SUCH BATCH` |
| `mon_batch.c:60-66` ABORT-BATCH removes the process at once | GCOM `035603`-`035612` | real: the state word goes negative and the job ends with `*** BATCH JOB ABORTED ***` before its next line [the write itself not walked] |
| `mon_batch.c:19-21` terminal numbers 670 / 672 hard-coded | not carved | where they come from is open |

## Open (what is left for "100 percent")

- The resident parts: MON 1 on a job file (echo, LF dropped, end of file -> NWBPA), ESCAPE in a job,
  where the last CR LF of the outermost job is written.
- AGPAR `035705`: the question in a job (proven in effect on lane 2, not walked).
- BATCH: APPEND-BATCH `103354` in outline (`APPEND-BATCH-103354.md`; its S3FS and resident calls not read), LIST-BATCH-PROCESS `104016`, the rest of ABORT-BATCH
  (`041635`), the batch log-in (`@ENTER` first, B-103 := 1 at `061721`), what a batch process reads, the
  batch processes' terminal numbers. `BATCH-103047.md` lists the pieces.
- INITIAL-COMMAND, NEXT-/LIST-INITIAL-COMMANDS (`074326`, `074327`, `074371`) and the termination
  commands (`076175`-`076452`): not walked.
- Whether a program reading file 1 gets the bare CR of a `\r\r\n` line end (the COSMOS files have them).

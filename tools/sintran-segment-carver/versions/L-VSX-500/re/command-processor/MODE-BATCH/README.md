# MODE and BATCH in SINTRAN III L07: how a job of command lines runs

How SINTRAN III VSX/500 L runs a job of command lines: the MODE command, the line reader in
a job, the abort, the end of a level, and what is known of BATCH. Base: segment 003-S3CP
(`../../003-S3CP.dis`, base `030000`), segment 041-S3IMED (base `026000`), the resident words named by
label JABOR / TOUS / NWBPA. Marks: **[byte]** read from the carved words in order, **[label]** a symbol
name from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT` (a hint), **[inferred]**,
**[not known]**, **[seen]** measured on SINTRAN III L on the nd100x emulator (`TEST-VECTORS.md`). All numbers octal.

The MODE part is read and agrees with what was seen; the BATCH part is partial (see the end).

| File | Routine |
|---|---|
| `MODE-102555.md` | MODE, and the helpers `102523` / `102540` (what TERMINAL and an empty parameter mean) |
| `GCOM-035567.md` | reading one command line in a job: skip CR and spaces, `@` test, TAB, the batch abort check |
| `TCI-027032.md` | one job character: MON 1 on file 1, parity bit cleared, capitals, CR LF written after CR |
| `NWBPA-042452.md` | the end of one MODE level: close its files, go back to the saved ones |
| `ABORT-JABOR-015772.md` | the abort: ILLEGAL COMMAND / MODE STACK OVERFLOW -> JABOR -> `*** BATCH JOB ABORTED ***` -> unwind all |
| `BATCH-103047.md` | BATCH, the batch table, ABORT-BATCH head, the batch end - PARTIAL |
| `APPEND-BATCH-103354.md` | APPEND-BATCH, the queue entry as a byte ring (words 14, 15, 20, 21 of the record), where the batch log-in sits - PARTIAL |
| `TEST-VECTORS.md` | job files with their exact output; the 8 COSMOS mode files |

Two points where `../ITEM1-MAIN-COMMAND-LOOP.md` and `../ITEM4-MODE.md` read the jump `JAF` the wrong way round: GCOM calls the line
editor at the terminal and its own loop in a job, and MODE's empty parameter is the terminal at the terminal and the current file in a job.

## The state

| Cell | Address | Label | Meaning |
|---|---|---|---|
| B-103 | `144075` | BCHFL | 0 none, 2 MODE job, 1 batch job, -1 batch process with no job |
| B-147 | `144031` | TTNO | the own terminal's file number |
| [B-146]+26 | | RIFIL | the file the terminal input (file 1 of every program) comes from |
| [[B-146]+12]+23 | | DFOPP, ROFIL | the file the terminal output (file 1) goes to |
| B-52 | `144126` | | MODE stack depth in words, 2 a level |
| M[B-51] | | | the MODE stack: (input, output) of every level left |
| M[`145444`] | | | the limit on B-52: 20 decimal on the system measured (10 saved levels, 11 jobs) |
| [B-146]+20 | | | the batch number of a batch process |
| M[B-66] | | | the batch table: count, then 4 words a process, word 4n-3 the state (< 0 aborted) |

The resident uses the same fields for file 1 of a background program: `RP-P2-MONCALLS.NPL` lines
2611-2615 (`IF PBCHFLAG=0 THEN PTTNO ELSE X.RIFIL / X.DFOPP.ROFIL`) [byte in the NPL source].

## The flow of a MODE job

1. **MODE `102555`** (at the terminal or in a job): if B-52 >= M[`145444`]: `$ MODE STACK OVERFLOW`,
   abort. In a job, push (RIFIL, ROFIL). Input parameter: open for read with the first default type,
   on error `056` with the second ([seen]: `:MODE`, then `:SYMB`); TERMINAL is the terminal (in batch: the
   job's input); no name is the terminal (in a job: the job's input). **RIFIL := the new input - now**.
   Output parameter (a question here reads its answer from the new input); open for write, `:SYMB`;
   TERMINAL / no name as above. ROFIL := it. B-103 := 2 unless it was 1.
2. **Each command line**: GCOM `035567` reads characters by TCI `027032` = MON 1 on file 1 = RIFIL.
   The monitor echoes each byte to ROFIL as it is in the file [seen]; TCI clears the parity bit, makes
   lower case capitals, and after a CR writes CR LF. GCOM skips CRs and spaces, keeps the first other
   character, reads to the CR (TAB -> space), and if the first character was not `@` jumps to ILLEGAL
   COMMAND. The rest of the line goes to SINCO as at the terminal. LF bytes never reach GCOM: the monitor
   drops them [seen; resident code not carved].
3. **A question asked by a command in a job** (an AGPAR question: INPUT FILE, OUTPUT FILE, HELP's
   OUTPUT FILE) prints its text and takes the next **command line** of the job through the same reader: it
   must start with `@` or the job aborts (vector Q1) [seen; AGPAR `035705` not walked]. The file-system
   commands (CREATE-FILE, LIST-FILES, ...) ask nothing in a job [seen].
4. **A program** started from the job reads its terminal (file 1) from RIFIL and writes it to ROFIL by the
   monitor - RT-LOADER, SINTRAN-SERVICE-PROGRAM, LOOK and every other program get the job's next lines,
   with no `@` rule [byte in the NPL for the file 1 switch; seen with BRF-LINKER].
5. **A command's own error** (NO SUCH FILE NAME, ...) is printed and the job goes on [seen].
6. **Abort** (ILLEGAL COMMAND, MODE STACK OVERFLOW, a MODE file that does not open, an answer without
   `@`): JABOR `015772` -> `\r\n *** BATCH JOB ABORTED ***\r\n` (`067057`) -> TOUS -> restart `050015`: CR
   LF, B-103 := 0, close RIFIL and ROFIL and every saved file of every level. All levels end at once.
7. **End of a level**: NWBPA `042452` closes the level's own input and output (not a file an outer level
   also uses), restores the saved pair and goes on with the outer job's next line. The end of an inner
   level prints nothing; the outermost job ends with one CR LF (MMI) - where that CR LF is written is
   [not carved].

ESCAPE in a job, the end-of-file signal itself (the resident's MON 1 on a job file), and the echo are in
the resident and are **not carved**.

## Rules that are easy to get wrong

For anyone who writes a program that runs MODE jobs the way SINTRAN does:

| Subject | What SINTRAN does | Where |
|---|---|---|
| Depth | 11 jobs open; the 12th MODE prints `\r\n MODE STACK OVERFLOW` and aborts the job | `102560`-`102566`, vector Q5 |
| Order of the two parameters | the input is switched before the output parameter is read, so a question for the output reads the NEW file | `102640` before `102644`, vector Q1 |
| Answer to a question in a job | read as a command line: no `@` -> ILLEGAL COMMAND, abort; the `@` is not part of the answer [inferred] | GCOM `035641`, vector Q1 |
| Empty output parameter in a job | the job's current output file (the inner job writes into the outer output file) | `102660`-`102666`, vector Q2 |
| CR LF around a level | a nested level adds one CR LF in all (after the `@MODE` line), none at its end | vector Q2 |
| Abort | one CR LF, then all levels closed at once | `050057`-`050110` |
| A line of spaces | echoed, passed over | GCOM `035613`-`035622`, vector Q3 |
| Characters | TAB made a space; `a`-`z` and `{ \| }` made `A`-`Z` and `[ \ ]` | GCOM `035625`-`035630`, TCI `027071`-`027077` |
| Parity | each byte is echoed as it is in the file (a bare `015` stays `015`); only the command processor's own output gets parity | vector Q4 |
| `@` alone, or `@ ` | GCOM hands the line to SINCO; the rule is SINCO's | |
| A program in a job | reads RIFIL whatever the output is | RIFIL / ROFIL, NPL `RP-P2-MONCALLS.NPL:2611-2615` |
| `MODE ,TERMINAL` / empty input | the input is the terminal (TTNO) | `102631`-`102633`, `102523` |
| Second default file type | tried on error `056` always, also when the name has a type | `102614`-`102622` |
| Other errors on the input file | the error exit B-40 (printed, abort in a job) | `102617`, `102623` |
| Texts in the segment | `MODE STACK OVERFLOW` and others start with `$` | `102510`, `031054`, `031073` |
| A batch process | B-103 := -1, B-52 := 0, an RT program started; after a job `$ BATCH USER LOGGED OUT AT` and back to -1 | `103113`-`103166`, `066663`-`066741` |
| `BATCH n` | starts process n; n = 0 or above the count `$BATCH NOT AVAILABLE`; already running: nothing printed | `103061`-`103076` |
| `BATCH`, all running | `$NO BATCH AVAILABLE` | `103106`-`103112` |
| `ABORT-BATCH n` | n <= 0 or n > count: `$ NO SUCH BATCH`; else the state word goes negative and the job ends with `*** BATCH JOB ABORTED ***` before its next line [the write itself not walked] | `105001`-`105012`, GCOM `035603`-`035612` |

## Not read or not known

- The resident parts: MON 1 on a job file (echo, LF dropped, end of file -> NWBPA), ESCAPE in a job,
  where the last CR LF of the outermost job is written.
- AGPAR `035705`: the question in a job (its effect was seen, the code not walked).
- BATCH: APPEND-BATCH `103354` in outline (`APPEND-BATCH-103354.md`; its S3FS and resident calls not read), LIST-BATCH-PROCESS `104016`, the rest of ABORT-BATCH
  (`041635`), the batch log-in (`@ENTER` first, B-103 := 1 at `061721`), what a batch process reads, the
  batch processes' terminal numbers. `BATCH-103047.md` lists the pieces.
- INITIAL-COMMAND, NEXT-/LIST-INITIAL-COMMANDS (`074326`, `074327`, `074371`) and the termination
  commands (`076175`-`076452`): not walked.
- Whether a program reading file 1 gets the bare CR of a `\r\r\n` line end (the COSMOS files have them).

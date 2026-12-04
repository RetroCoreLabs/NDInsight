# Item 5 - BATCH, APPEND-BATCH and how batch lines reach the command processor (S3CP, L07)

Carve 2026-12-04. Marks as in `ITEM1-MAIN-COMMAND-LOOP.md`. All numbers octal. **This item is the
least finished**: the stop rule was reached before the BATCH and APPEND-BATCH bodies were read
instruction by instruction.

## 1. Addresses [byte, from 3COMT]

| Command | Routine | Pool word that names it |
|---|---|---|
| BATCH | `103047` | `052331` |
| APPEND-BATCH | `103354` | `052335` |
| MODE | `102555` | `052355` |
| ABORT-BATCH, ABORT-JOB, LIST-BATCH-PROCESS, LIST-BATCH-QUEUE, SCHEDULE | `104745`, `104650`, `104016`, `104144`, `105014` | (from `cmdtable-L07.generated.md`) |

## 2. What is proven about the batch path [byte]

- **B-103 := 1** at `061721`/`061722` (`SAA 1`, `STA ,B -103`). Just before it, at `061701`/`061702`,
  B-141 and B-140 (the class the command processor checks, item 3) are set from A. Then 27 words at
  M[pool]+X are cleared (`061723`-`061731`). Which routine this is (the batch log-in, @ENTER, is the
  candidate) is [inferred, not proven]: no 3COMT record points into `0616xx`-`0617xx`.
- GCOM (item 1) reads lines through S3IMED EDIT `026060` whenever B-103 != 0, so **a batch job's lines
  reach SINCO by the same road as a mode job's lines** [byte for the switch; EDIT not decoded].
- The batch-only end routine `066663` (reached from the abort routine `050040` when B-103 is 1 or -1,
  and from pool words `062414`, `062774`):
  ```
  MON 75 (REABT) on T := [B-146][26] (the job input file) ; result in B-65,B-64
  B-52 := 0                                   ; no MODE levels left
  if B-103 == 1 : print "$ BATCH USER LOGGED OUT AT" (031024), CR LF, ... ; output file check
                  ([[B-146]+12][23] compared with 120 and 121)
  B-103 := -1 ; zero [B-146][26] and [[B-146]+12][23]
  FILSYS calls ... ; JUMP 041554
  ```
- "*** BATCH JOB ABORTED ***" (`031054`) is printed by `067057` (pool `067077`), which GCOM reaches when
  a per-terminal value is negative (`035612`); after the text, if B-103 != 2 it loops on `MON 1` with
  T = 1 (`067072`-`067075`), else it jumps to resident `015503`. The same text is also named by an
  instruction at `030753`. [byte for all of this; why the MON 1 loop is there is not known.]
- BATCH `103047` (head only): reads [B-66]-relative words (the parameter area), calls `103204`,
  `103206`, `103207`, `103211`, `103214` through pool words, MON 124 (PRSRV) twice, MON 100 (RT) once
  at `103161`, prints texts through B-35. [byte for the instruction words; the meaning not read]

## 3. Calls out of the segment seen so far

MON 75, MON 124, MON 100, MON 1, MON 122/123 (in the end paths), FILSYS `016561`, resident `015503`.

## 4. Self-contained?

**NO** for everything here (monitor calls, FILSYS, resident jumps).

## 5. Open (this is most of the item)

- BATCH `103047` and APPEND-BATCH `103354` bodies, instruction by instruction: how a batch processor
  is started (MON 100B at `103161` suggests it starts an RT program), how the queue is kept.
- Who owns `061700`-`061740` (the code that sets B-103 := 1) and how @ENTER is handled.
- EDIT `026060`: how the job line is read.
- The text `$BATCH NOT AVAILABLE`, `$BATCH QUEUE FULL` (`0337xx`) and their printers.

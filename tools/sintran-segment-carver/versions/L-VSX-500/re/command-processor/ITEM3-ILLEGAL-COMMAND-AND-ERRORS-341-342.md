# Item 3 - who prints ILLEGAL COMMAND; errors 341B and 342B (S3CP, L07), carve 2026-12-04

Marks as in `ITEM1-MAIN-COMMAND-LOOP.md`. All numbers octal.

## 1. ILLEGAL COMMAND [byte]

- Text `031073` = `$ILLEGAL COMMAND'`. Only one word in S3CP holds `031073`: pool `066762`, read by
  `066755 LDA 5`.
- Routine `066755` (label BILCM):
  ```
  066755  A := 031073 ("$ILLEGAL COMMAND")
  066760  call the print routine in B-35
  066761  JUMP to resident 015772 (pool 066764; label JABOR)
  ```
  A second entry `066757` (label BILPA) does the same with `033235` = "ILLEGAL PARAMETER".
- Who reaches `066755` [byte]: pool `035651` (GCOM, item 1: the first non-blank character of the line
  is not `@`) and pool `067227` (not read).
- So: **a line that does not start with `@` prints "$ILLEGAL COMMAND" and then jumps to resident
  `015772`.** `$` in these texts is the line-feed marker [inferred from texts like
  "$ *** BATCH JOB ABORTED ***$"]. What `015772` does is not carved here; the main loop also jumps there
  when B-103 != 0 (in a job) at `050301`, and MODE jumps there on "MODE STACK OVERFLOW". That it ends
  (aborts) the job is [inferred] from those three uses and from lane 2 (ILLEGAL COMMAND in a mode job
  aborts it).

## 2. NO SUCH COMMAND [byte]

Text `034655` = `$NO SUCH COMMAND'`. No word in S3CP equals `034655` and no P-relative instruction
points at it (the two hits from the scan, `034536`, `034554`, are inside text). Who prints it: [not
known]. It is not reached by SINCO: an unknown command word goes to RECOVER (item 6), not to a text.

## 3. Errors 341B and 342B [byte for the code]

In SINCO:
- `051637 SKP IF DA EQL 0` / `051640 JMP I 101` -> `052050 LDA 24` (pool `052074` = `000341`) ->
  `051755 MON 64`. Taken when COMAB returns -2: **341B = the command word is ambiguous.**
- `051646 LDA ,B -176` (record word 3, the class) / `051647 LDT ,B -141` / `051650 SKP IF DT GRE SA` /
  `051651 JMP I 71` -> `052054 LDA 22` (pool `052076` = `000342`) -> `051755 MON 64`.
  **342B = B-141 is lower than the command's class.**
- RECOVER uses the same 342B for the reentrant-subsystem class check (`070201`-`070212`, class from
  the table at `045503`), and 343B for an ambiguous subsystem name (`070305`, pool `070335`).
- After MON 64 SINCO returns to the loop (LEAV2); the command does not run.

Where B-141 comes from [byte]: before every command the loop calls OPCFI `050462`, which does
`050466 LDA ,B -140` / `050467 STA ,B -141`. B-140 and B-141 are both written at `061701`/`061702`
and at `102732`/`102733` (in the code after MODE, label EXHEN, both := 2) and in a few other places
(`060666`, `061160`, `065224`). Who writes B-140 at log-in and what values a normal user and SYSTEM
get: [not known]; the class column of 3COMT is 0, 1 or 2.

## 4. The texts of 341B and 342B

MON 64 (ERMSG) prints from SINTRAN's error-text segment, not from S3CP. In `014-S3ERRP.bin` the bytes
`AMBIGUOUS COMMAND'PROTECTED COMMAND'` stand next to each other (word offset `013512` from the start
of that segment) [byte]. **That these are 341B and 342B is NOT proven**: the index from error number
to text in S3ERRP was not decoded. It fits the order (341 then 342) and lane 2's "AMBIGUOUS COMMAND"
[label-level agreement only].

## 5. Self-contained?

- BILCM `066755`: **NO** (jumps into resident `015772`; prints through B-35, whose value is not known).
- The error paths of SINCO: **NO** (MON 64).

## 6. Open

- The error-number -> text index in S3ERRP (to prove 341B/342B/343B texts).
- What resident `015772` (JABOR) does; who calls `066755` from `067227`.
- Who prints "$NO SUCH COMMAND".

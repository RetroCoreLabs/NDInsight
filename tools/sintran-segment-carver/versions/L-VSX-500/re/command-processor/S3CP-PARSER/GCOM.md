# GCOM `035567` - read one command line (S3CP)

Marks and conventions: `FRAMES.md`. All numbers octal.

**Correction to `../ITEM1-MAIN-COMMAND-LOOP.md` section 3:** ITEM1 has the two paths the wrong way
round. `035572 JAF 3` jumps when A is **not** zero. So B-103 = 0 (the terminal) calls EDIT, and
B-103 != 0 (a MODE or batch job) reads the line character by character and wants `@` first.

## Disassembly [byte]

```
035567  146141  COPY SL DD
035570  135741  JPL I ,B -37          ; 3ENTE
035571  044675  LDA ,B -103
035572  131403  JAF 3                 ; B-103 != 0 -> 035575 (job)
035573  135051  JPL I 51              ; terminal: EDIT 026060 (pool 035644)
035574  124046  JMP 46                ; -> 035642
035575  050050  LDT 50                ; T := 144744 (pool 035645)
035576  010635  STT ,B -143           ; line buffer base
035577  000633  STZ ,B -145
035600  171002  SAT 2
035601  142065  SKP IF DA UEQ ST      ; B-103 == 2 (batch) :
035602  124011  JMP 11
035603  054632  LDX ,B -146           ;   per-terminal word: X[20] << 2, minus 3, used as index
035604  046020  LDA ,X 20
035605  156402  SHA ZIN 2
035606  172775  AAA -3
035607  146157  COPY SA DX
035610  047712  LDA I ,B ,X -66
035611  141005  SKP IF DA GRE 0
035612  125034  JMP I 34              ;   value < 0 -> 067057 ("$ *** BATCH JOB ABORTED ***$")
035613  135034  JPL I 34              ; TCI 027032 (pool 035647)
035614..035622                        ; repeat while c == CR or c == ' '
035623  004600  STA ,B -200           ; the first other character, not stored
035624  135023  JPL I 23              ; TCI
035625..035630                        ; TAB (011) -> space
035631  135017  JPL I 17              ; CWRIT 027245 (pool 035650)
035632..035635                        ; until c == CR (the CR is stored)
035636  044600  LDA ,B -200
035637  171100  SAT 100
035640  140065  SKP IF DA EQL ST
035641  125010  JMP I 10              ; first character != '@' -> 066755 ($ILLEGAL COMMAND)
035642  000633  STZ ,B -145
035643  125742  JMP I ,B -36          ; 3LEAV
```

## Pseudo-C

```c
void gcom(void) {
    if (B103 == 0) { edit(); B145 = 0; return; }          /* terminal: EDIT.md */
    B143 = 0144744; B145 = 0;
    if (B103 == 2 && batch_abort_flag() < 0) goto_067057();   /* BATCH JOB ABORTED */
    do c = tci(); while (c == 015 || c == ' ');
    first = c;
    do { c = tci(); if (c == 011) c = ' '; cwrit(c); } while (c != 015);
    if (first != '@') goto_066755();                      /* $ILLEGAL COMMAND, then resident 015772 */
    B145 = 0;
}
```

## What this means [byte unless marked]

- **At the terminal** the whole line is EDIT's: what the user types (leading spaces included) is
  stored as it is, TAB is expanded to spaces up to the next tab stop, the control keys edit it.
- **In a job** (MODE, batch) blank lines and leading spaces before the `@` are passed over, the `@`
  is not stored, TAB becomes one space, there is no editing, and a line whose first other
  character is not `@` prints `$ILLEGAL COMMAND` and goes to resident `015772`. That this ends the job
  is [inferred] in `../ITEM3-ILLEGAL-COMMAND-AND-ERRORS-341-342.md`. In a job, spaces **after** the
  `@` are stored; for what they do see `LOOKUP.md` section 3.
- In a job the characters come from TCI, so MODE files are read in upper case (`TCI-ETCI.md`)
  [inferred: TCI's MON 1 then reads the mode input file; not followed].
- Where B-103 is set: [not read here]; `../ITEM5-BATCH.md` has B-103 = 1 in batch, and the `== 2`
  test above runs the batch-abort check, so which value is MODE and which batch is [not known].

## Inputs and outputs

In: B-103, B-146. Out: the line in 144744 (B-143) ending with CR, B-145 = 0.

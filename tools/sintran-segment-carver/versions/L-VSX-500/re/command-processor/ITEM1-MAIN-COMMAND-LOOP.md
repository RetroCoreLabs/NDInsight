# Item 1 - the main command loop (S3CP, L07), carve 2026-12-04

Segment `003-S3CP` (base `030000B`), helper segment `041-S3IMED` (base `026000B`).
Disassembly used: `re/003-S3CP.dis`, `re/segments-ref/041-S3IMED/041-S3IMED.asm`.
Marks: **[byte]** read from the carved words in order; **[label]** a name from a symbol file
(names only, the S3CP symbol file mixes overlays); **[inferred]** my reading, not run.
All numbers octal.

## 0. The calling convention every routine here uses [byte]

S3CP code is compiled NPL. Every routine starts `COPY SL DD` (D := return address) then
`JPL I ,B -37`, and ends with `JMP I ,B -36`. In S3IMED the matching routines are:

| Address | Label | What the bytes do |
|---|---|---|
| `027346` | 3ENTE | save T,A,D in B-153.., X in B-150; push a frame of 11 words at the pointer in **B-116**: word 0 = caller's X, word 1 = return address, words 2-10 = cells **B-200 .. B-170**; B-116 += 13 (11 words). Stack overflow (B-116 past a limit) goes to `027452` (message + jump to resident `004735`). |
| `027430` | 3LEAV | pop the frame: restore B-200..B-170 and X (= caller's X), return to word 1. T, A, D are returned as they are at the leave. |
| `027417` | LEAV2 | same, return address + 1 (skip return) |
| `027404` | LEAVX | same, return + 1, and the returned X is the T at the leave |
| `027371` | L3EAV | same, return + 2 |

So **B-200 .. B-170 are the local variables of each routine** (saved and restored per call), X is kept
across a call, and the result comes back in A (sometimes T). That B-37 holds `027346` and B-36 holds
`027430` is [inferred] from this use: no store to B-36, B-37 or B-75 exists in S3CP, S3IMED or
S3FS [byte: scan of all three for STZ/STA/STT/STX/STD/STF on those cells], and the carve's frame page
`144000`-`144177` is all zero [byte], so they are set at run time by code outside these segments.
B-35 is used as "print the text whose address is in A" everywhere [inferred from use; its value is
not in the carve].

## 1. The frame base [byte]

`050350`: `LDA 67` (pool `050437` = `144200`), `COPY SA DB` -> **B := 144200**. Also at `050462`
(OPCFI): `LDA 51` (pool `050533` = `144200`), `COPY SA DB`. So B-n means address `144200 - n`.

## 2. The loop, step by step

Entry `050316` (label OPCOM) [byte; referred to by pool words `047725 050272 050446 050532 051372
060564 071425`]. A second entry `050273` (label OPCOR, pool words `050013 050634 105156 110605
111137`) runs a few extra checks first; `050413` (pool `051466`) is a third, "reset stack and
re-enter after the CR LF".

```
050273 OPCOR:                                   [byte]
  if bit 6 of M[145462] : call S3CP 050544
  if B-103 != 0 : JUMP to resident 015772  (label JABOR)   ; a return to command level
                                                           ; inside a mode/batch job ends there
  MON 43 (CLOSE) with T = -1
  MON 64 (ERMSG) with the A that CLOSE returned            ; [inferred: prints CLOSE's error]
  MON 200 (XMSG) with T = 1
  call FILSYS 016561 with inline word 035451 (an S3FS routine)
  call resident 010000
  X := B-146 ; if bit 13 of X[42] : JUMP to S3CP 067101 (label LOGOU)
  ... falls into OPCOM
050316 OPCOM:
  X := B-146 ; if X[22] == 0 : JUMP to S3CP 047460
  B-116 := 144566                                 ; reset the 3ENTE stack
  M[147421] := 146440
  if M[004007] == 012145 or == 012117 : MON 105 (ABORT) with A = 004550
  if bit 6 of M[145462] : call 050544
  M[146273] := 1
  call S3IMED 026750 (CRLF)
050347:
  call S3CP 050462 (OPCFI): B := 144200 ; B-141 := B-140 ; ...
  B := 144200 ; B-76 := 0
  if B-103 == 0 :                                 ; interactive only: print the prompt
      X := B-146
      if bit 13 of X[42] : (if B-46 < 0 call resident 016427 (label SMCAL)) else B-46 := 0
      if bit 4 of X[3] :  MON 261 with T=1, A=12 ; print text at 040530 ("R@")
      else              : A := M[040527] read with the PTM bit flipped (= 040526, text "@")
                          ; print it
  call resident 004414   (label ESCOF)
  call S3CP 035567       (GCOM: read one command line, section 3)
  call S3CP 051611       (SINCO: look the word up and run it, section 4)
  (either return) JUMP 050316
```

What the texts are [byte]: `040526` = `@'` (the prompt), `040530` = `R@'`. When bit 4 of X[3] is set
the prompt is `R@`; what that bit means is [not known]. M[040527] holds the address of the prompt
text and is read through the other page table, so it can be changed at run time [inferred].

## 3. GCOM `035567` - read one line [byte]

```
if B-103 != 0 :                     ; a mode or batch job
    call S3IMED 026060 (EDIT) ; B-145 := 0 ; return      [what EDIT does inside: not decoded here]
B-143 := 144744                     ; the line buffer (byte buffer, base address)
B-145 := 0                          ; byte index into it
repeat: A := TCI (S3IMED 027032)    ; one character from the terminal
until A is neither CR (015) nor space (040)     ; blank lines and leading spaces are passed over
B-200 := A                          ; the first character, NOT stored in the buffer
repeat:
    A := TCI ; if A == TAB (011) : A := space
    CWRIT (027245): buffer[B-145++] := A
until A == CR                       ; the CR is stored
if B-200 != '@' : JUMP to S3CP 066755  -> prints "$ILLEGAL COMMAND", then resident 015772 (item 3)
B-145 := 0 ; return
```

A dead branch at `035600`-`035612` (taken only when B-103 == 2 on the non-job path, which cannot
happen there) reads a per-terminal value; if it is negative it jumps to `067057`, which prints
"$ *** BATCH JOB ABORTED ***$" (item 5).

CREAD (`027222`) reads `buffer[B-145++]` (base B-143) with LBYT; at index 150 (104 characters) it
prints a message and stores a CR [byte, `027257`-`027313`]. BACK (`027314`) does B-145 -= 1 if not 0.
SCAB (`027321`) reads with CREAD until a non-space and backs one place.

## 4. SINCO `051611` - one command [byte]

```
SINCO:
  A := SCAB()                                   ; first non-space character
  if A == CR : return +1                        ; empty line after '@': nothing runs
  B-145 := 0
  if A == '(' : call S3CP 070130                [not read]
  X := B-75 (table address) ; call COMAB 035344 (item 2)
  X := T (the record) ; B-174 := T
  if A == -1 (no command of that name):
      B-145 := 0 ; X := 144744 (the line buffer) ; call RECOVER 070134 (item 6) ; return +1
  if A != 0 (ambiguous): MON 64 with A = 341 ; return +1
  read record words 1..3 with the PTM bit flipped: B-200 := kind, B-177 := routine, B-176 := class
  if B-141 < class (signed): MON 64 with A = 342 ; return +1
  if routine == 0 : print "$COMMAND NOT IMPLEMENTED" (051574) ; return +0
  if 0 < kind < 177000 (unsigned):              ; parameter list, MON-type command
      for X = 0 .. while X <= 5 and list[X] != 0 (list read with PTM flipped):
          A := list[X] (prompt text) ; call 035700 (label SGPAR) ; on +0 return +1 (gave up)
          B-137+X := A
  if routine < 400 (routine AND 177400 == 0):   ; MON-type
      T := 153000 + routine  (the word MON routine) ; A := 144047 ; EXR T ; return +1
  if kind == 0 : call routine (JPL I ,B -177) ; return +1
  if kind == 177777 : X := routine ; call FILSYS 016561 with inline 046135 (CMMON)
        +0 return -> call resident 016352 (label ERSYS) ... ; +1 return -> return +2 (L3EAV)
  else return +1
```

Correction to `COMMAND-PROCESSOR-CARVE-2026-12-03.md`: the parameter reader the dispatcher calls is
at `035700` [byte, pool `051746`]; the symbol file names `035700` SGPAR and `035720` GPAR. They share
code (`035723`..): SGPAR sets B-166 := 1, GPAR sets B-166 := 0.

The loop does not use the +0 / +1 / +2 difference: all three land on `050412 JMP I 34` -> `050316`.

## 5. Calls out of the segment, with targets

| From | Target | Kind |
|---|---|---|
| OPCOR `050301` | `015772` (label JABOR) | jump, resident |
| OPCOR `050307` | `016561` FILSYS, inline `035451` | call, resident -> S3FS |
| OPCOR `050311` | `010000` | call, resident |
| OPCOR `050303/050304/050306` | MON 43, MON 64, MON 200 | monitor calls |
| OPCOM `050337` | MON 105 | monitor call |
| `050375` | MON 261 | monitor call |
| `050363` | `016427` (label SMCAL) | call, resident |
| `050406` | `004414` (label ESCOF) | call, resident |
| `050346` | S3IMED `026750` CRLF | S3IMED |
| GCOM | S3IMED EDIT `026060`, TCI `027032`, CWRIT `027245` | S3IMED (TCI uses MON 1) |
| SINCO | S3IMED SCAB `027321`; MON 64; EXR of MON n; FILSYS `016561`; `016352` | mixed |

## 6. Self-contained?

- **OPCOR / OPCOM loop: NO** (resident jumps and calls, MON 43/64/200/105/261, reads resident
  cells `004007`, `145462`).
- **GCOM: NO** for the terminal path (TCI reads by MON 1 and S3IMED calls resident code); the
  buffer part (CWRIT, the '@' test) is plain memory work.
- **SINCO: NO** (MON 64, EXR of a MON word, FILSYS, RECOVER).

## 7. Open

- What EDIT `026060` does when B-103 != 0 (how a job line is read) - not decoded.
- Lane 2 says "a space after @ prints an empty line and runs nothing" inside a MODE job; on the
  terminal path the bytes say SINCO skips spaces with SCAB first. The job path (EDIT) is not decoded,
  so this is not settled.
- Lower case: the character class test (item 2) accepts only `A-Z`; lane 2 says lower case runs, so
  something before (TCI or EDIT) must change case - not found.
- Meaning of X[3] bit 4, X[42] bit 13, X[22] of the record in B-146, and of M[004007].

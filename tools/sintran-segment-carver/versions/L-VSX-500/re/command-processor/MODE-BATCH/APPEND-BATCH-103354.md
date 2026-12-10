# APPEND-BATCH `103354`, the batch queue, and where the batch log-in sits (SINTRAN III L07)

Read 2026-12-10 from `segments/003-S3CP.bin` (base 030000, byte-swapped, `nd100-dis -a -o -b 030000`).
All numbers octal. Marks: **[byte]** read from the words in order (every `I` mode resolved one more
level: "pool P = V" means the word at P holds V), **[label]** a name from `SYMBOL-1-LIST` /
`SYMBOL-2-LIST` L07 (a hint), **[inferred]**, **[not read]**, **[lane 2]** (nd-lang
`tests/bak-corpus/batch1.corpus`). 3COMT record 39 (`052333`) names APPEND-BATCH with routine `103354`,
kind 0 [byte, `../cmdtable-L07.generated.md`]. The label APPBA is on `103354`; another list gives the
same value as SGCLO, so the name is not proof.

## 1. The outer body `103354`-`103417` [byte]

```
103354  3ENTE (COPY SL DD ; JPL I ,B -37)
103356  A := pool 103424 = 034131 ; call GPAR 035720 (pool 103421)      the batch number
103360  call 105001 (pool 103425)                                       the number check of ABORT-BATCH
103361  D := A (the number) ; A := A*4 - 3 ; X := A
103365  A := M[ M[B-66] + X ]                                          the batch process's table word
103366  A == 0 : A := pool 103426 = 034004 ; print through B-35 ; 3LEAV
103372  A := pool 103427 = 114444 ; A == 0 : X := X+3, A := M[M[B-66]+X]   (see note)
        else    : X := D ; A := M[ M[103427] + X ] = M[114444 + number]
103401  B-200 := A ; B-54 := A
103403  T := -2 ; A := 1 ; B-175 := 1 ; B-172 := 0
103407  A := pool 103430 = 146031 ; MON 122 (reserve)
103411  A := B-200 ; call 103432 (pool 103431)                          the queue entry, section 2
103413  A := 146031 ; MON 123 (release)
103415  3LEAV
103416  MON 64 (error text in A) ; 3LEAV                                 the error exit of section 2
```

- `105001` is the routine `../MODE-BATCH/README.md` names for ABORT-BATCH's range check (`n <= 0` or
  `n >` count prints `NO SUCH BATCH`). APPEND-BATCH calls the same one [byte for the call]. Lane 2:
  `APPEND-BATCH 6 ...` prints an empty line and ` NO SUCH BATCH` [lane 2, batch1 04.out].
- Pool `103427` holds `114444`, not zero, so the `JAZ` at `103373` is never taken with the bytes as
  carved; the X+3 path `103377` is reached only if that word is changed at run time [byte for the
  value; inferred that the path is dead].
- The queue is changed between MON 122 and MON 123 on the same word `146031` [byte]; that `146031` is
  a semaphore for the batch queue is [inferred] from the pair.
- A refused class does not reach this code: as user LANE2, APPEND-BATCH is allowed (class 0 in 3COMT),
  BATCH and ABORT-BATCH give `PROTECTED COMMAND` [lane 2, batch1 11.out, 12.out].

## 2. The queue entry `103432`-`104003` [byte, in outline]

```
103432  3ENTE ; B-176 := 0 ; B-177 := T ; B-165 := T ; B-200 := A
103440  call resident 010376 (pool 103517) ; X := A (the record it gives)
103442  B-174 := X[20] ; B-173 := B-172 := X[21] ; B-175 := X
103450  A := pool 103520 = 033706 ; call GPAR 035720                     the input file name
103452  first character == '(' : -> 103526 (no directory call)
103461  else three calls of FILSYS 016561 (pool 103522), each with its inline word
        (053174, 047653, 055111); their error returns -> 103416 (MON 64)
103473  '(' into the ring (A = 050, call 103627); then the bytes of the text at 145172 from X = 0,
        each into the ring, until X > 17 or the byte 047 ("'", the string end); then ')' (A = 051)
        - so a name without '(' gets "(" + the text at 145172 + ")" in front [byte]; that 145172
        holds the user's name is [inferred] (lane 2 prints (LANE2)NOSUCH:BATC)
103526  copy loop: bytes of the name from B-176 on, each through 103622 (pool, = 103627)
103627  one byte into the ring: B-174 == 0 : EXIT (no room) ; B-174 := B-174 - 1 ;
        position B-173 compared with X[14] / X[15] of the record B-175: at the end it starts again
        at 0 (a ring buffer) ; the byte is stored with SBYT through resident 005660 / 005672
        (pools 104004, 104005)
103715  the end: B-174 := D ; if B-165 == -1 and B-176 != 0 and the last byte AND 177 == '"' :
        X := 145116 (pool 104006), A := M[104010] = 145370 (the default-type word MODE uses for an
        output), T := 1 ; MON 50 ; error -> 103762 ; A != 0 after it : A := 127, -> 103762 ;
        else MON 43 on the file (close it again)
103745  the bytes at 145116 from X = 0 up to B-174 written with MON 2 to file B-200 [not followed
        further]
103762  error 056 (NO SUCH FILE NAME): a text through B-35 and the name through 036621, then on to
        103745; other errors: MON 64 [byte for the branch; which text is printed: not decoded]
```

What this proves [byte]: an APPEND-BATCH entry is a string of bytes put into a **ring buffer** whose
limits are words 14 and 15 of the batch process's record (the record from resident `010376`), with the
free count in word 20 and the write position in word 21; a full ring ends the copy (EXIT with
B-174 = 0); the queue is held by MON 122/123 on `146031` while it is written.

What lane 2 shows for the same command [lane 2, batch1]: a job file that does not exist is taken
anyway, with `WARNING, FILE DOES NOT EXIST: (LANE2)NOSUCH:BATC` at once and an error-device report
`Batch input error / No such file name` from BCH01 when the batch process reaches it (05.out); an output
name in quotes is made as `NAME:SYMB` (LOG1..LOG6); the questions are `BATCH NUMBER: `, `INPUT FILE: `,
`OUTPUT FILE: ` (06-09.out). Which instruction prints the WARNING line is [not read].

**Not read in this pass:** the three FILSYS inline routines (`053174`, `047653`, `055111` are inline
words, their S3FS targets not followed), resident `010376`, `005660`, `005672`, the print loop from
`103745`, the texts at `034131`, `034004`, `033706` (not decoded here), and LIST-BATCH-QUEUE `104144`,
DELETE-BATCH-QUEUE-ENTRY `104322`, CLEAR-BATCH-QUEUE `105161`, LIST-BATCH-PROCESS `104016`.

## 3. Where the batch log-in sits [byte for the addresses]

- `060616` carries the label LOGIN [label]. It starts as an S3CP routine (`COPY SL DD ; JPL I ,B -37`)
  and is called from `047647` (pool `047726` = `060616`) [byte], in the code that tests word 42 bit 13
  of the terminal's record (B-146) [byte].
- `061721`-`061722` is `B-103 := 1` [byte]. It is reached only as the normal return of the FILSYS call
  at `061716` (inline word `072161`); the word before it, `061720`, is that call's error return
  `JMP 061642` [byte]. After it: 24 words cleared through pool `062012` (`061723`-`061731`), call
  `042623`, then MON 74 at `061745` with T = terminal record word 26 and A D = B-67 / B-65 [byte].
- That `061721` belongs to LOGIN (`060616`) and is the batch process's log-in (the `@ENTER` line of a
  job, as the job output files show `USER LANE2 ENTERED AT ...`) is [inferred]: no entry point between
  `060616` and `061721` was looked for in this pass.
- At the terminal, `ENTER` is a comment: 3COMT record 67 (`052513`) points ENTER at `073527`, the same
  routine as CC [byte, `../cmdtable-L07.generated.md`].
- Who takes the next queue entry for a batch process (reads the ring of section 2): [not read].

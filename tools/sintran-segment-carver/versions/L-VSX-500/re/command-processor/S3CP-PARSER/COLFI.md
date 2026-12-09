# COLFI `033571` - the OUTPUT FILE: parameter (S3FS)

Marks and conventions: `FRAMES.md`. All numbers octal. Label from the S3FS symbol file [label]; the
entry is [byte]: 13 pool words in S3FS hold `033571`.

## Disassembly [byte]

```
033571  021040  STD I 40            ; M[147417], M[147420] := A, D (pool 033631)
033572..033575                      ; COPY SL DA ; COPY SB DD ; SAB 44 ; JPL I -> 003752  (frame of 44)
033576  044035  LDA 35              ; A := 043775 (pool 033633) = "SFOUTPUT FILE: '"
033577  054035  LDX 35              ; X := 6 (pool 033634)
033600  146037  RADD SB DX          ; X := B + 6                 (output buffer in the frame)
033601  171074  SAT 74              ; T := 74 (60 characters)
033602  135033  JPL I 33            ; CLPAR 044777
033603  124022  JMP 22              ; +0 (error) -> 033625: B[2] := A ; -> 033623 exit +0, A = error
033604  146106  COPY 0 DT           ; +1:
033605  135031  JPL I 31            ; A := byte 0 of the buffer (030062)
033606..033610                      ; A == '\'' (empty) -> 033620
033611  045026  LDA I 26            ; A := M[146302]
033612  135026  JPL I 26            ; call resident 010500 (pool 033640)
033613  044026  LDA 26              ; A := 007772 (pool 033641)
033614  146106  COPY 0 DT           ; T := 0
033615  135025  JPL I 25            ; call S3FS 067432 (pool 033642)
033616  124011  JMP 11              ; -> 033627: B[2] := A ; -> 033621
033620  040404  MIN ,B 4            ; empty: skip return
033621  045016  LDA I 16            ; A := M[146302]
033622  135022  JPL I 22            ; call resident 010506 (pool 033644)
033623  170734  SAA -44
033624  125021  JMP I 21            ; exit 003776
```

## What it does

- Reads one parameter with CLPAR, descriptor `SF` (file-name characters, `CLPAR.md` section 5),
  question `OUTPUT FILE: `, at most 60 characters [byte].
- Missing at the terminal: the question `OUTPUT FILE: ` is asked (CLPAR section 4); missing in a job:
  empty [byte].
- **Empty** (also an empty answer): returns +1 with nothing opened [byte]. That +1 means "the
  terminal" is [inferred] from lane 2 (an empty output file lists on the terminal, nd-lang
  `docs/measurements/` command-parameter note of 2026-12-09).
- **Not empty**: calls `067432` with A = `007772`, T = 0 and returns +0 with A = what it returned
  [byte]. What `067432` does (open the named file for writing is the obvious reading) [not read];
  how it gets the name from the frame buffer [not known].
- Before and after, resident `010500` / `010506` are called with A = M[146302] [byte]; what they are
  [not read]. M[146273] is the output file number TCO writes to (`026777`, `TCI-ETCI.md`) [byte];
  that COLFI's result ends up there is [not known].

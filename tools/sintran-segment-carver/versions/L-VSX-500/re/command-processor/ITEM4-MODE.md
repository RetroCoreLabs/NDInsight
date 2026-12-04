# Item 4 - the MODE command (S3CP, L07), carve 2026-12-04

Marks as in `ITEM1-MAIN-COMMAND-LOOP.md`. All numbers octal. MODE is 3COMT record with routine
`102555` (kind 0) [byte, `cmdtable-L07.generated.md`].

## 1. The cells MODE uses [byte for the reads and writes; names are mine]

| Cell | Use seen in the bytes |
|---|---|
| **B-103** | job kind: 0 none, **2 set by MODE** (`102677`, `103001`), **1 set at `061722`** (batch, item 5), -1 set at `066725`, `067010`. GCOM reads lines through EDIT when it is not 0; RSIO (`051430`, MON 143B) reads it. The manual's RSIO answer 0 interactive / 1 batch / 2 mode matches [label-level agreement]. |
| **[B-146] + 26** | the command input file number (B-146 = a per-program record; MODE stores the input file here, `102640`) |
| **[[B-146]+12] + 23** | the command output file number (`102671`) |
| [B-146]+27, [[B-146]+12]+24 | set to 1 next to the two above |
| **B-52** | depth of the MODE stack, in words (2 per level) |
| **M[B-51]** | base address of the MODE stack |
| M[145444] | the stack limit (compared with B-52) |

## 2. MODE `102555`, step by step [byte]

```
MODE:
  B-22 := 0
  if B-52 >= M[145444] :                               ; nesting too deep
      print "$ MODE STACK OVERFLOW" (102510) ; JUMP resident 015772 (label JABOR)
  if B-103 != 0 :                                      ; already in a job: push the current files
      R := [[B-146]+12]
      D := R[23]                                       ; current output file
      A := [R[12]] [26]                                ; current input file [inferred: R[12] points
                                                       ;  back to the B-146 record]
      M[ M[B-51] + B-52 ] := A, D ; B-52 += 2
  -- first parameter --
  A := 033706 ("S INPUT FILE: ") ; call AGPAR 035705
  +1 (a name was given):
      X := name ; A := M[145376] default type ; T := 1 ; MON 50 (OPEN for read)
      error 56B: retry with A := M[145370] ; any other error, or a second error: JUMP I ,B -40
      file number 0 : A := 127 ; JUMP I ,B -40
      call 102523 ; +0 -> keep A ; +1 -> as "no name"
  +0 (no name): A := (B-103 != 0) ? B-147 : [B-146][26]
  [B-146][26] := A ; [B-146][27] := 1                 ; the new command input
  -- second parameter --
  A := 033326 ("S OUTPUT FILE: ") ; call AGPAR 035705
  +1: X := name ; A := M[145370] ; T := 0 ; MON 50 (OPEN for write)
      error: CLOSE [B-146][26] (MON 43) ; JUMP I ,B -40
      call FILSYS 016561 inline 072465 ; +0 -> JUMP I ,B -40
      call 102540 ; +0 -> keep A ; +1 -> as "no name"
  +0: A := (B-103 != 0) ? B-147 : [[B-146]+12][23]
  [[B-146]+12][23] := A ; [[B-146]+12][24] := 1       ; the new command output
  if B-103 == 0 : B-103 := 2                          ; a MODE inside batch keeps 1
  A := B-177 ; call FILSYS 016561 inline 072465 ; +0 -> JUMP I ,B -40
  return
```

- The default file types are the words at `145376` and `145370`; both are zero in the carve, so they
  are set at run time [byte]. Their text: [not known].
- B-40 is used as "error exit with the error number in A" [inferred from use; value not in the carve].
- The prompt texts start with two characters `S ` that are not printed as such on lane 2 (lane 2
  prints "INPUT FILE:"); they look like a parameter-type code [inferred].
- MODE itself does not read a single job line: it only plugs the two file numbers into the program's
  record and sets B-103. **The lines then come through GCOM -> S3IMED EDIT `026060` (because
  B-103 != 0)** [byte for the switch in GCOM; what EDIT does with the file number is not decoded].

## 3. End of a mode file: one level popped [byte, `042470`-`042543`]

```
if B-52 > 0 :
    B-52 -= 2
    (loop over the stack: an entry equal to the current input or output file is zeroed so it is not
     closed twice - 042476..042522)
    CLOSE [B-146][26] (MON 43) ; CLOSE [[B-146]+12][23] (MON 43)
    A, D := M[ M[B-51] + B-52 ]
    [B-146][26] := A ; [[B-146]+12][23] := D            ; back to the outer job's files
    JUMP 042716
else (outermost level): 042544 ...                     ; MON 122, then a MON 1 loop on file B-102
                                                        ; [not decoded]
```

Who calls `042452`/`042470`: the entry `042452` (label NWBPA) has no P-relative reference found;
[not known]. That this is the "end of input file" path is [inferred] from what it does.

## 4. What aborts a mode job [byte for the code; meaning inferred]

Routine at `050040`..`050116` (reached through pool words `037641 065573 070045 072261 100165 112274
122662`):

```
if B-103 == 1 or B-103 == -1 : JUMP 066663              ; batch: see item 5
if B-103 == 2 :                                         ; mode job
    CRLF ; B-103 := 0
    CLOSE and zero [B-146][26] and [[B-146]+12][23]
    while B-52 > 0 : B-52 -= 2 ; A,D := stack ; CLOSE A ; CLOSE D   ; ALL outer levels too
    call 050544 ...
else : 050117 ... (MON 13 CIBUF, MON 14 COBUF on B-147, messages)
```

So an abort of a mode job closes **every** level of the MODE stack, not only the inner one - matching
lane 2 ("all jobs around it end"). Which errors reach `050040`: the main loop's OPCOR entry jumps to
resident `015772` when B-103 != 0, and ILLEGAL COMMAND and MODE STACK OVERFLOW also jump to `015772`;
that `015772` ends at `050040` is [inferred, not traced]. A command's own error (MON 64 from inside a
command, then return to the loop through OPCOM) does not pass OPCOR, which fits lane 2 ("an error of a
command does not stop the job") [inferred].

## 5. Calls out of the segment

MON 50 (OPEN) x2-3, MON 43 (CLOSE), FILSYS `016561` (inline `072465`, an S3FS routine), resident
`015772`, S3IMED via AGPAR, B-35 (print), B-40 (error exit).

## 6. Self-contained?

**NO** - MON 50/43, FILSYS, resident `015772`, per-program record through B-146.

## 7. Open

- EDIT `026060`: how it reads the job file (which unit or file number, end of file handling).
- The caller of the one-level pop `042452`; the outermost-level path `042544`.
- The defaults at `145376`/`145370`, the limit at `145444`, the stack base M[B-51].
- S3FS routine `072465` (called twice by MODE through FILSYS).

# The two calling conventions (S3CP / S3IMED, and S3FS)

All numbers octal except bit numbers, which are decimal (the disassembler's `BSKP/BSET ... 130`
is bit 013 octal = bit 11). Marks: **[byte]** read from the carved words in order; **[label]** a name from a
symbol file (a hint only; the S3FS symbol file does not fit this image everywhere); **[inferred]** a
reading of byte-proven code that was not run; **[measured]** seen on lane 2; **[not known]**.

Sources: `re/003-S3CP.dis` (base 030000), `re/006-S3FS.dis` (base 026000),
`re/segments-ref/041-S3IMED/041-S3IMED.asm` (base 026000), `resident/SINTRAN-DATA_commoncode.dis` (base 0).

## 1. S3CP and S3IMED: the 3ENTE frame (B = 144200) [byte]

Described in `../ITEM1-MAIN-COMMAND-LOOP.md` section 0. In short: the routine starts
`COPY SL DD ; JPL I ,B -37` (3ENTE, S3IMED `027346`) and ends `JMP I ,B -36` (3LEAV `027430`),
`LEAV2` `027417` (+1), `LEAVX` `027404`, `L3EAV` `027371` (+2). Locals are **B-200 .. B-170**, saved
per call on a stack at B-116. X comes back as it was; the result is in A (T for some).

Cells of the command processor used in this folder (B = 144200, so B-n = 144200-n):

| Cell | Address | What it is | Evidence |
|---|---|---|---|
| B-143 | 144035 | base of the line being read (normally 144744) | GCOM `035575`-`035576` [byte] |
| B-145 | 144033 | read position in it (byte index) | CREAD `027222`-`027224` [byte] |
| B-142 | 144036 | base of the second buffer (old line / string out) | EDIT `026066`-`026067` [byte] |
| B-144 | 144034 | position in the second buffer | OREAD `027227`-`027231` [byte] |
| B-146 | 144032 | pointer to the terminal's record | TCI `027034` [byte]; meaning [inferred] |
| B-103 | 144075 | 0 at the terminal, not 0 in a MODE/batch job | GCOM `035571`, CLPAR `046026` [byte]; value 1 = batch from `../ITEM5-BATCH.md` |
| B-32  | 144146 | EDIT insert mode on/off | EDIT `026216`-`026225` [byte] |
| 144744 | - | the command line buffer | GCOM pool `035645` [byte] |
| 145116 | - | the old line buffer, also the string output buffer of GPAR and CLPAR | EDIT pool `026153`, GPAR pool `036262`, CLPAR pool `045216` [byte] |

## 2. S3FS: the resident stack frame (entry 003752, exit 003776) [byte]

Every S3FS routine read here starts like CLPAR `044777`:

```
044777  021121  STD I 121        ; M[147417] := A, M[147420] := D   (pool 045120 = 147417)
045000  146145  COPY SL DA       ; A := return address
045001  146131  COPY SB DD       ; D := caller's B
045002  170017  SAB 17           ; B := frame size (17 words here)
045003  135116  JPL I 116        ; resident 003752 (pool 045121)
```

Resident `003752`-`003771` [byte]:

```
M[147422] := X ; X := M[147421]          (stack top)
X[4] := A (return address) ; X[5] := D (caller's B)
X[0] := caller's X
B := B + X ; if M[147410] < B : JMP 0 (stops there for good)    ; stack overflow
M[147422] := X ; swap X and B ; M[147421] := X (new top)
A, D := M[147417], M[147420]   (the A and D the routine was entered with)
B[1] := T ; B[2] := A ; B[3] := D ; X := B[0] ; EXIT
```

So inside an S3FS routine: **B[0] = X, B[1] = T, B[2] = A, B[3] = D at entry, B[4] = return
address, B[5] = caller's B, locals from B[6]**.

Exit `003776`-`004006` [byte], entered with A = minus the frame size:

```
M[147421] := A + M[147421]                (pop)
X := B ; A := B[4] ; D := B[5] ; L := A ; B := D
T, A, D := X[1], X[2], X[3] ; X := X[0] ; EXIT
```

So **an S3FS routine returns T, A, D, X from B[1], B[2], B[3], B[0]**, and returns to B[4]; a routine
gives a skip return with `MIN ,B 4`.

Cross-segment calls from S3FS: `JPL I` to resident `016262` with the target address in the word after
the call (CLPAR `046047`/`046050` calls S3IMED TCI `027032`; `046065`/`046066` calls S3CP GCOM
`035567`) [byte for the inline words]. What `016262` does besides calling: [not read].

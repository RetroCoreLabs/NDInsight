# LIST-FILES (LIFIL 155476B): when it asks for a parameter, read 2026-12-25

Why LIST-FILES waits at the terminal in some forms and not in others, read in the L07 carve. All values are
octal. "Read" means read in `../segments-ref/006-S3FS/006-S3FS.asm`; "measured" means seen on lane 2; anything
else is marked NOT RESOLVED. The parameter readers are carved in `S3CP-PARSER/CLPAR.md` and
`S3CP-PARSER/COLFI.md`.

The entry comes from the command table: row 166, `053327`, `LIST-FILES`, routine `155476`, LIFIL
(`cmdtable-L07.generated.md`).

## 1. One body for LIST-FILES and FILE-STATISTICS

```
155476  BSET ZRO SSK ; JMP 2      LIFIL: status bit SSK := 0
155500  BSET ONE SSK              FILST (FILE-STATISTICS): SSK := 1
155501  ... JPL I 60              frame (003752)
155506  BSKP ONE SSK              FILST: B174 := 1 ; LIFIL: B174 := 0 (155510-155513)
155514  STZ ,B 147
155515  LDA 51 ; LDX 51 ; ...     A := DFSNA 043474 "SS" "FILE NAME: " ; X := B+46 ; T := 74
155521  JPL I 47                  CLPAR 044777
155522  JMP I 47                  +0: -> 156070 (error exit)
155523  LDA ,B 174 ; JAN 13       (B174 is 0 or 1 here, so no jump)
155525  JPL I 45                  COLFI 033571: the OUTPUT FILE parameter
155526  JMP I 43                  +0: -> 156070
155527  LDX 40 ; ... JPL I 42     REMCH 061451 with X := B+46
155532  JMP 51                    REMCH +0
155533  SAA 1 ; STA ,B 147 ; JMP I 37   REMCH +1: B147 := 1 ; -> 156675
155536  JMP 45
155537  JPL I 36                  TUSSY 053047
155540  JMP 2         -> 155542   TUSSY +0
155541  JMP 13        -> 155554   TUSSY +1
155542  LDA 34 ; SAT 3 ; ...      A := MNCHK 044163 "SA" "MANUAL CHECK? "
155546  JPL I 22                  CLPAR
155550  ... COMPS 041552 twice    the answer compared with the texts at 010740 and 010742
```

**Read**, `155476`-`155563`. Which path reaches `155537` (TUSSY and the MANUAL CHECK? question) is NOT RESOLVED:
the jumps at `155532` and `155536` were not followed. TUSSY (`053047`) returns +1 when its check passes, else +0
with A = 25 (`053072`); that its check is "the user is SYSTEM" is inferred from its callers (CRUSE, DLUSE and
other user commands), NOT RESOLVED.

## 2. When a parameter is asked for

By `CLPAR.md` sections 3 and 4 and `COLFI.md`:

- A parameter that **starts at a comma is empty**: the comma is taken, nothing is asked. **Read.**
- A parameter that is **missing because the line ends (CR)** is asked for, unless the command runs in a job
  (B-103 != 0): CLPAR prints the question and reads a whole new line through GCOM `035567`. **Read.**
- An empty OUTPUT FILE returns +1 with nothing opened, which lane 2 shows as a listing on the terminal. **Read**
  (the +1), **measured** (the terminal).

## 3. The forms measured from an ND-100 program, and what the carve says about each

Lane-2 results are from nd-lang `docs/measurements/s85-command-lines-70b-lane2-2026-12-13.md`,
`set-temporary-file-lane2-2026-12-13.md` section 5 and `moncall-70b-list-files-find-file-lane2-2026-12-22.md`.

| Form (through 70B) | Lane 2 | The carve |
|---|---|---|
| `LIST-FILES MOY` (MOYL) | waits for a key | OUTPUT FILE is missing at CR: `OUTPUT FILE: ` is asked and a line read |
| `LIST-FILES MOY,` (MOYN) | waits for a key | the comma ends MOY; OUTPUT FILE is then missing at CR: asked |
| `LIST-FILES MOY,TERMINAL` (MOYP) | lists at once | OUTPUT FILE given |
| `LIST-FILE ()GREP,,` (M70LF) | lists at once | OUTPUT FILE empty by a comma: nothing asked |

So the wait is CLPAR asking `OUTPUT FILE: ` and reading the answer line. **Derived** from the read code and the
measured results. Why the program's earlier output was missing from the screen once RETURN was typed (MOYN) is
NOT RESOLVED.

## 4. `LIST-FILE,,,,` (the UE C03 installer, through 317B)

FILE NAME, OUTPUT FILE and, if that path is taken, MANUAL CHECK? each start at a comma, so by section 2 none is
asked; the listing goes to the terminal. **Derived, NOT MEASURED.** Also NOT RESOLVED:

- what an empty FILE NAME lists;
- what REMCH (`061451`) does with the commas left on the line after OUTPUT FILE;
- whether 317B (ExecuteCommand) runs the line as 70B does.

nd-lang probe MLF1 (MON lane low's boot 8a) measures case 2 `LIST-FILE,,,,` and case 3 `LIST-FILES ZQLF,,,`.

# DEFINE-ESCAPE-CHARACTER (DEFES 075506B), read 2026-12-25

How the S3CP command DEFINE-ESCAPE-CHARACTER sets a terminal's escape character, read in the L07 carve. All
values are octal. "Read" means read in `../segments-ref/003-S3CP/003-S3CP.asm`; "measured" means seen on lane 2;
anything else is marked NOT RESOLVED.

The entry address comes from the command table: `052727`, `DEFINE-ESCAPE-CHARACTER`, routine `075506`, DEFES
(`cmdtable-L07.generated.md`). The parameter reader AGPAR and its returns are carved in `S3CP-PARSER/GPAR.md`.

## 1. Words the routine reaches through its pool `075570`-`075601`

| Pool word | Holds | Symbol (L07 SYMBOL-1-LIST) | Used as |
|---|---|---|---|
| `075570` | `033336` | X130S | prompt text `ID` `TERMINAL NUMBER: ` (an integer, decimal) |
| `075571` | `035705` | AGPAR | the parameter reader |
| `075572` | `010376` | LOGPH | logical device number to its datafield (resident) |
| `075573` | `031726` | X073P | prompt text `IO` `VALUE OF "ESCAPE" CHAR. (O` (an integer, octal) |
| `075574` | `177762` | - | datafield displacement -16 |
| `075575` | `004475` | XGTDF (also DFXER) | read a datafield word (resident) |
| `075576` | `177400` | - | mask: the left byte |
| `075577` | `004515` | XSTDF | write a datafield word (resident) |
| `075600` | `020101` | RCSDA | send the changed escape character on to a TAD (resident; `CC-P2-COMMON.NPL` line 320: "ROUTINE CALLED FROM DEFESC (SPIT) TO SEND CHANGED ESCAPE CHARACTER") |
| `075601` | `033235` | X124I | error text `ILLEGAL PARAMETER` |

The pool words are read from the segment; the symbols are looked up by value in
`SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`. **Read.**

## 2. The code

```
075506  RADD CLD SL DD ; JPL I ,B -37      entry (frame)
075510  LDA 60 ; JPL I 60                  AGPAR(X130S): the terminal number
075512  JMP 26        -> 075540            +0: empty: the own terminal
075513  STA ,B -177                        +1: the number given
075514  JPL I 56                           LOGPH: A := its datafield
075515  JAZ 50        -> 075565            no datafield: ILLEGAL PARAMETER
075516  COPY SA DX ; LDA ,X 3              X := datafield ; A := its word 3
075520  BSKP ZRO 50 DA ; JMP 3             word 3 field 50 set: -> 075524
075522  BSKP ONE 40 DA ; JMP 42            else field 40 set: -> 075524 ; else -> 075565 ILLEGAL PARAMETER
075524  LDA ,B -177 ; LDT ,B -147
075526  SKP IF DA UEQ ST ; JMP 10          the number = B-147: -> 075537 (allowed)
075530  LDA ,B -141 ; SAT 2
075532  SKP IF DA UEQ ST ; JMP 4          B-141 = 2: -> 075537 (allowed)
075534  SAA 25 ; MON 64                    else error 25: YOU ARE NOT AUTHORIZED TO DO THIS
075536  JMP I ,B -36                       the command ends
075537  JMP 6         -> 075545
075540  LDX ,B -146 ; LDA ,X 3             empty: X := B-146 (a datafield) ; A := its word 3
075542  BSKP ONE 130 DA ; JMP 2            field 130 set: X := word 0 of that datafield
075544  LDX ,X 0
075545  LDA 26 ; JPL I 23                  AGPAR(X073P): the character, octal
075547  SAA 33                             +0: empty: 33
075550  STA ,B -200                        +1 (and the empty case): B-200 := the character
075551  LDT 23 ; JPL I 23                  XGTDF: A := datafield word -16
075553  AND 23 ; ORA ,B -200               keep the left byte ; the right byte := the character
075555  LDT 17 ; JPL I 21                  XSTDF: datafield word -16 := A
075557  LDA ,X 3
075560  BSKP ONE 40 DA ; JMP 3             word 3 field 40 set: call RCSDA ; else -> 075564
075562  JPL I 16 ; (075563 RAND 0 0)       RCSDA
075564  JMP I ,B -36                       the command ends
075565  LDA 14 ; JPL I ,B -35              ILLEGAL PARAMETER, printed through B-35
075567  JMP I ,B -36                       the command ends
```

**Read**, every instruction from `075506` to `075567`.

## 3. What it does

- **Two parameters, both read by AGPAR.** By `S3CP-PARSER/GPAR.md` sections 1 and 3, AGPAR returns +1 with a
  value, +0 for an empty parameter (CR or comma), and on a bad parameter prints the error and ends the calling
  command itself. So in `DEF-ESC-CHAR ,200B` the first parameter is empty (the space is the separator, the
  comma then makes it empty) and the second is the number 200 (octal by its `IO` descriptor; the `B` suffix is
  taken, GPAR.md section 4). **Read.**
- **No terminal given: the user's own terminal.** X := the datafield in B-146; if word 3 field 130 is set, X :=
  word 0 of that datafield. **Read.** That B-146 is the own terminal's datafield, and what field 130 and the
  datafield it links to are, is NOT RESOLVED.
- **A terminal given:** LOGPH turns the number into its datafield; none, or one whose word 3 has neither field 50
  nor field 40 set, gives ILLEGAL PARAMETER. The number is allowed when it equals B-147, or when B-141 = 2;
  otherwise error 25 (YOU ARE NOT AUTHORIZED TO DO THIS, text measured by nd-lang probe MONPB) and nothing is
  changed. **Read.** That B-147 is the own terminal's number fits another AGPAR caller, `076522`, which loads
  B-147 as the default for an empty terminal number. **Read, meaning inferred.** What B-141 = 2 means is NOT
  RESOLVED: it is not the user index, which is 0 for SYSTEM in this root's USERS.JSON; the same `LDA ,B -141`,
  `SAT 2` test appears at 12 places in S3CP.
- **No character given: 33** (ESC). **Read.**
- **The store:** datafield word -16: the left byte is kept, the right byte becomes the character. Any value
  0-177777 read by AGPAR goes through `ORA`, so a number above 377 would also set bits in the left byte. **Read.**
  That word -16 is the escape and local character word (the earlier carve calls it ZCESCP, set at start in
  `PH-P2-OPPSTART.NPL` lines 2674 and 2825) is from nd-lang `docs/measurements/escape-local-other-terminal-lane2-2026-12-10.md`.
- **A terminal whose word 3 field 40 is set** also gets RCSDA, which sends the change to its TAD. **Read**; that
  field 40 marks a TAD terminal is NOT RESOLVED.
- **The command prints nothing** on success. **Read**: no output call on that path.

## 4. NOT RESOLVED

- The bit numbers behind the BSKP fields 50, 40, 130, and what those bits of datafield word 3 mean.
- What B-141 = 2 tests (so who may set another terminal's escape character).
- Whether the escape test in the terminal driver compares a typed byte with the full right byte, so what an
  escape character of 200 does (a character with bit 7 set; the OEC and OE installers give `DEF-ESC-CHAR ,200B`,
  then put back `DEFINE-ESCAPE-CHARACTER,1D,,` by their own text). nd-lang probe MDEC (MON lane low's boot 8a)
  measures it.

# GPAR family `035673`-`036271` - the parameter reader of the command processor (S3CP)

Marks and conventions: `FRAMES.md`. All numbers octal. Labels from `003-S3CP.ghidra-symbols.txt`
[label]; the S3CP symbol file mixes overlays, so only the five entry names below fit their code.

Used by SINCO for MON-type commands (SGPAR, `GPAR.md` is ITEM1's "SGPAR `035700`") and by command
bodies in S3CP (RECOVER calls GPAR `035720`). The S3FS file commands use a different reader,
CLPAR (`CLPAR.md`).

## 1. Five entries [byte]

| Entry | Label | B-166 | B-167 | Returns: value / empty / error |
|---|---|---|---|---|
| `035673` | SAGPA | 1 | 1 | +2 / +1 / +0 |
| `035700` | SGPAR | 1 | 0 | +1 / (no empty test) / +0 |
| `035705` | AGPAR | 0 | 1 | +1 / +0 / +0 and also leaves the caller (see 6) |
| `035713` | XGPAR | 2 | 0 | +1 / - / +0, **no message** |
| `035720` | GPAR  | 0 | 0 | +0 / - / leaves the caller (see 6) |

The returns come from `036170`-`036202` (value), `035762`-`035765` (empty) and `036242`-`036257`
(error) [byte]. A = the prompt text address on entry. The text's first word holds two descriptor
characters; the question printed is the text from the next word [byte, `035743 AAA 1`].

## 2. Separators: SRCHI `036667` [byte]

`SRCHI` takes A = character and an inline word after the call = address of a range table (one word
per range: left byte = low end, right byte = high end, both included; ended by a negative word;
`036700`-`036716`). It returns the
index of the first range holding the character, or the index of the end word. Table `035652`:
`040040` space = 0, `026054` comma = 1, `006415` CR = 2, end -> 3 = anything else.

## 3. Common start `035724` [byte]

```
035724  B-142 := A (prompt text) ; B-144 := 0 ; B-170 := 0
035727  c := CREAD() ; k := SRCHI(c, 035652)
        k = 0 (space), 1 (comma): -> 035750
        k = 2 (CR): print the question: X := A ; A := A+1 ; call B-35 (print) ;
                    call GCOM 035567 (a new line, read as any command line) ;
                    B-142 := X ; B-144 := 0 ; -> 035750
        k = 3 (other): B-145 := 0 ; -> 035750                   ; read again from the line's start
035750  c := SCAB()                                                ; spaces passed over
035751  if B-167 != 0 and (c == CR or c == ','):                   ; empty parameter (A-entries only)
            B-166 == 0 : return +0 ;  else return +1
035766  t := O1READ() (first descriptor char) ; k := SRCHI(t, 035656)
        table 035656: 'I' 0, 'S' 1, 'R' 2, 'N' 3, 'G' 4, other 5   ; jump table 035772-035777
        I -> 036012 number ; S -> 036212 string ; R -> 036116 ; N -> 036236 ; G -> 036272 ; other -> 036242 (174)
```

So the **one** character after the command word (or after the previous parameter) is taken: a space
or a comma is a separator; then **SCAB passes over any further spaces only**. A comma after spaces is
therefore **not** part of the separator: it is the start of the next parameter (see 4 and 5: an
`I` or `S` parameter that starts at a comma is empty, and the comma stays for the next one)
[derived from `035727`-`035750` and `036157`-`036166`].

The question at CR is printed and a whole new line is read with GCOM (so at the terminal the answer
is edited with EDIT), and the parameter is read from that line [byte]. In a job (B-103 != 0) GCOM
then wants `@` first (`GCOM.md`) [byte; what this does to a MODE file that answers a question is
derived, not measured].

## 4. `I` - a number `036012` [byte]

```
036012  B-174 := O1READ()        ; second descriptor char: the default radix letter
036014  B-200 := 0 (octal) ; B-177 := 0 (decimal) ; B-170 := 0 (count of digits 8, 9)
036017  c := CREAD() ; c == '-' : neg := 1 ; else BACK, neg := 0
036030  loop: c := CREAD() ; B-175 := c ; d := c - '0'
              if d < 0 or d > 9 : break
              if d > 7 : B-170 += 1
              B-200 := B-200*8 + d ; B-177 := B-177*10 + d     ; 16 bits, overflow not checked (MPY)
036055  if c == 'D' or c == 'B' : B-174 := c (the suffix is taken)  ; else BACK (the end character stays)
036067  B-174 == 'D' : v := B-177
        else : B-170 != 0 : error 337 (NOT OCTAL NUMBER) ; v := B-200
036100  neg : v := -v
036157  B-200 := v ; c := CREAD() ; SRCHI(c, 035652) == other : error 174 (ILLEGAL PARAMETER)
036166  BACK ; A := v ; return (section 1)
```

- **No digits is not an error: the value is 0** (`-` alone too) [byte].
- Any radix letter other than `D` means octal (`B`, `O`, or anything else) [byte, `036067`-`036077`].
- A number must end at a space, comma or CR (after an optional `B`/`D`), else 174 [byte].

## 5. `S` - a string `036212` [byte]

```
036212  B-142 := 145116 (pool 036262) ; B-200 := 145116 ; B-144 := 0
036216  loop: c := CREAD() ; B-175 := c ; SRCHI(c, 035652) < 3 : break ; OWRIT(c)
036230  BACK ; OWRIT('\'') ; B-144 := 0 ; A := 145116 ; -> 036157 (end check, return)
```

Any character other than space, comma, CR is taken, no length test of its own (OWRIT's index-150
limit applies, `EDIT.md` section 4) [byte]. Result: A = 145116, the string ended by `'`.

## 6. Errors `036240`-`036261` [byte]

```
036240  A := 337 (pool 036267) ; -> 036243        ; NOT OCTAL NUMBER
036242  A := 174                                  ; ILLEGAL PARAMETER
036260  A := 336 (pool 036271) ; -> 036243        ; ILLEGAL SEGMENT NAME
036243  B-166 == 2 (XGPAR) : return +0, nothing printed
        MON 64 (the error text, ERROR-TEXTS.md)
        B-166 != 0 : return +0
        B-166 == 0 : frame on the 3ENTE stack (B-116 - 13) word 1 := 036257 ; return
                     -> 036257 is JMP I ,B -36, so the CALLER returns too (+0)
```

So GPAR and AGPAR end the calling command on a bad parameter; SGPAR/SAGPA hand +0 back
(SINCO then gives up, `LOOKUP.md` section 4).

## 7. `R`, `N`, `G` [byte, summary]

- `R` `036116`: if the parameter is digits only (table `035664`: letter 0, digit 1, other 2) it is
  read as a number with radix letter `O` (octal; `036137 SAA 117` = the letter `O`, not error 117).
  Else letters, digits and `_` (table `035667`) are packed 6 bits each into B-173..B-171 and looked up
  by `037720` [not read]; not found: 174.
- `N` `036236`: reads nothing; A := B-145 (the read position) [byte].
- `G` `036272` (segment): digits only (with a `B`/`D` suffix) and second descriptor char `G`: octal
  number. Else a name of at most 7 characters (letters, digits, `_`; not starting with a digit),
  copied to 145116 and packed; second descriptor char `S`: A := 145116, or -1 when empty; otherwise
  looked up by `037711` [not read]. Any error: 336 ILLEGAL SEGMENT NAME.

## Inputs and outputs

In: A = prompt text (2 descriptor chars + question), B-143/B-145 the line. Out: A = value or string
address (145116), the read position on the character after the parameter's end mark (which is given
back), returns as in section 1.

# TCI `027032` and ETCI `027127` - one character from the terminal (S3IMED)

Marks and conventions: `FRAMES.md`. All numbers octal. Labels from `041-S3IMED.symbols.txt` [label].

## TCI `027032` (3ENTE frame) [byte]

```
027032  COPY SL DD ; JPL I ,B -37                 ; 3ENTE
027034  LDX ,B -146 ; LDX ,X 42                   ; X := flags word 42 of the terminal record
027036  BSKP ZRO 10 DX ; JMP 4                    ; bit 1 set:
027040  LDA I 66 ; JAN 2 ; JPL I 56               ;   if M[146274] >= 0 : call resident 004273
027043  BSKP ONE 160 DX ; JMP 16                  ; bit 14 clear -> 027062 (terminal)
027045  LDX 54                                    ; bit 14 set: X := 111544 (pool word 027121)
027046  LDA ,X 31 ; LDT ,X 33                     ;   A := X[31] (read index), T := X[33] (end)
027050  SKP IF DA UEQ ST ; JMP 13                 ;   index == end -> 027064
027052  COPY SX DT ; COPY SA DX ; LBYT            ;   A := byte X[31] of the block
027055  LDX 54 ; MIN ,X 31                        ;   index += 1
027057  LDX ,B -146 ; LDX ,X 42 ; JMP 5           ;   -> 027066
027062  SAT 1 ; MON 1                             ; INBT from file 1 (the terminal)
027064  JPL I 36                                  ; error return: resident... pool 027122 = 067101
027065  AND 36                                    ; A := A AND 177 (pool 027123)
027066  BSKP ZRO 10 DX ; JPL I 34                 ; bit 1 set: call 004414 (pool 027124)
027071  if 141 <= A <= 175 : A := A - 40          ; 027071-027077
027100  if A == 015 : call CRLF 026750 ; A := 015 ; 027100-027104
027105  JMP I ,B -36                              ; 3LEAV, A = the character
```

- `067101` is the S3CP routine of 3COMT record 6 (LOGOUT) [byte: `../cmdtable-L07.generated.md`].
  So **an error from MON 1 here, and the end of the bit-14 block, both go to LOGOUT** [byte]. When the
  bit-14 block is used (a command passed from a program is one guess) [not known].
- **TCI changes `a`-`z` and also `{ | }` (173-175) to `A`-`Z`, `[ \ ]`** [byte, `027071`-`027077`;
  the range ends with `SKP IF DT GRE SA`, T = 175, so 175 is included].
- **TCI itself prints CR LF when it reads CR** (`027103`, pool `027125` = `026750` CRLF) [byte].
  Other characters are echoed by the terminal driver below MON 1 [inferred: TCI prints nothing else].

## ETCI `027127` (no frame of its own; returns through D) [byte]

EDIT's character reader. `027127 COPY SL DD` keeps the return address in D; there is no 3ENTE.

```
027130  X := B-146 ; if bit 11 of X[3] : X := X[0]          ; 027130-027134 (BSKP ONE 130)
027135  A := X[4] ; if A >= 0 and B-175 != 0 : JUMP TCI 027032  ; 027135-027141 (pool 027214)
027142  X := B-146's word 42 ; if bit 1 : (if M[146274] >= 0 call 004273)
027151  SAT 1 ; MON 1 ; JMP 33 (error -> 027206)
027154  bit 1 of word 42 : call 004414
027157  A := A AND 177
027160  T := word 3 of the terminal record
027162  if bit 5 of word 3 is 0 -> uppercase
        else T := word -22 of the record ; if bit 7 of it is 0 -> uppercase ; else keep the case
027170  uppercase: if 141 <= A <= 175 : A := A - 40
027177  X := D (the return address)
027200  if A == 015 : call CRLF 026750 ; A := 015
027205  COPY SX DP                                   ; return to the caller
027206  error: swap A and D ; if D == 3 : A := 0 ; JMP I 6 -> LEAV2 027417
```

- In EDIT, B-175 is EDIT's entry value of T (0 for EDIT, 1 for MONED `026056`) [byte, `026063`].
- **Lower case is kept only when bit 5 of terminal word 3 and bit 7 of terminal word -22 are both
  set**; otherwise it is changed to upper case exactly as in TCI [byte]. What sets those bits (a
  terminal-mode command) [not known].
- The MON 1 error path leaves through LEAV2 with EDIT's frame (ETCI has none), so it returns from
  EDIT +1 [byte for the jump; the effect is inferred]. Error 3 gives A = 0. What error 3 of MON 1 is
  [not known].

## Inputs and outputs

| | TCI | ETCI |
|---|---|---|
| In | B-146 (terminal record) | B-146, B-175 (MONED flag) |
| Out | A = character, 7 bits, upper case; CR also prints CR LF | same; lower case kept in the case above |
| Exits | 3LEAV; MON 1 error -> LOGOUT `067101` | to D; MON 1 error -> LEAV2 out of EDIT |

## Pseudo-C

```c
int tci(void) {
    unsigned flags = term->w[042];
    int c;
    if (flags & BIT(1) && mem[0146274] >= 0) resident_004273();
    if (flags & BIT(14)) {                       /* block at 111544 */
        if (blk[031] == blk[033]) logout_067101();
        c = byte_at(blk, blk[031]++);
    } else if (!mon1_inbt(1, &c)) logout_067101();
    if (flags & BIT(1)) resident_004414();
    c &= 0177;
    if (c >= 0141 && c <= 0175) c -= 040;
    if (c == 015) crlf();
    return c;
}
```

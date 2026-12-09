# SINCO `051611`, COMAB `035344`, ABL1 `035457` - from the line to the command body (S3CP)

Marks and conventions: `FRAMES.md`. All numbers octal. ABL1 and COMAB are read word by word in
`../ITEM2-NAME-COMPARE-COMAB.md`; SINCO in `../ITEM1-MAIN-COMMAND-LOOP.md` section 4. This file
gives the parts that matter for a port, with one correction and one new finding.

## 1. SINCO's first steps [byte]

```
051611  COPY SL DD ; JPL I ,B -37      ; 3ENTE
051613  JPL I 117                      ; SCAB 027321 (pool 051732): skip spaces, A = first other char
051614  SAT 15 ; SKP IF DA UEQ ST
051616  JMP I 115                      ; CR -> 051731 -> LEAV2: an empty or all-space line runs nothing
051617  STZ ,B -145                    ; **read position back to 0**
051620  SAT 50 ; SKP IF DA EQL ST ; JMP 2
051623  JPL I 111                      ; first non-space char == '(' : call 070130 (pool 051734) [not read]
051624  LDX ,B -75 ; JPL I 110         ; COMAB 035344 (pool 051735), X = table (3COMT 052077 [inferred: B-75])
051626  COPY ST DX ; STT ,B -174       ; X := the record
051630  A == -1 : B-145 := 0 ; X := 144744 ; call RECOVER 070134 ; LEAV2    (RECOVER.md)
051637  A != 0  : -> 052050: MON 64 with A = 341 (AMBIGUOUS COMMAND) ; LEAV2
051641  read record words 1..3 with the PTM bit cleared into B-200, B-177, B-176
        ... class check (342 PROTECTED COMMAND), kind, parameters, call: ITEM1 section 4
```

**Correction:** ITEM1 writes `A := SCAB()` and then the lookup as if it started after the spaces.
It does not: `051617 STZ ,B -145` puts the read position back to **0**, so COMAB compares the line
from its first character, leading spaces included.

## 2. The rule COMAB/ABL1 apply (summary of ITEM2, all [byte])

- CLASS `035434`: 1 for `A`-`Z`, `0`-`9`, `*`; 0 for everything else (lower case never reaches here:
  TCI/ETCI changed it).
- The typed word ends at the first character of class 0 that is not `-`. That character is given
  back (BACK) and is the first thing the command body reads.
- Part by part (parts cut at `-`), each typed part must be the start of the name's part; a typed
  `*` stands for one letter or digit; fewer typed parts is a shortening; more is no match.
- One walk over the table in order: the **first exact match returns at once**; shortenings are
  counted; none -> -1; one -> 0 and that record; two or more -> -2 (ambiguous). An exact match later in
  the table wins over shortenings before it.
- COMAB skips records whose class word has bit 15 set; ABLOO (`035351`, used by RECOVER) does not.

## 3. New: the record with the empty name, and what a line that starts with a non-word character does

3COMT record 255 at `054073` has an **empty name** (the name text is only the `'` end mark) and its
routine is `073527` [byte, `../cmdtable-L07.generated.md` line 258]. `073527` is a single `EXIT`
[byte], the same routine as CC (record 57) and ENTER (record 67).

ABL1 with an empty name: the first name character is `'` (class 0). If the first typed character is
also class 0 and not `-` (a space, `@`, `,`, `.`, `/`, `(`...), case 0 is taken with B-175 = 0 and
neither character a `-`: **result 0, exact** [byte, ABL1 `035457`-`035563` as read in ITEM2]. Every
other record gives a shortening against such a word (typed part empty), but the exact match on the
empty name returns at once (`035344` walk).

So [derived from the code, then measured on lane 2, `TEST-VECTORS.md` V5, V6]:

- **A terminal line whose first character is not a letter, digit, `*` or `-` runs the empty-name
  record: nothing happens, the next `@` comes.** `@CC` typed at the terminal and a lone `@` do this
  [measured]. Leading spaces do the same, because of `051617` (see V20-V23).
- In a job, GCOM has removed the `@` but not the spaces after it, so `@ LIST-FILES` in a MODE file
  runs nothing - the lane-2 result in ITEM1 section 7 ("a space after @ runs nothing"), now explained.
- A first character `(` calls `070130` first; what it does [not read].
- A first character `-` is class 0 but is the part separator; ABL1 case 0 with c = `-` [not followed].

## 4. After the lookup [byte, ITEM1 section 4]

| Record word | Meaning |
|---|---|
| 0 | name address |
| 1 (kind) | 0: call the routine (`JPL I ,B -177`); 177777: an S3FS command, through FILSYS `016561` with inline `046135`; 1..176777: address of a list of up to 6 prompt texts for a MON-type command |
| 2 (routine) | routine address; < 400: a MON number |
| 3 (class) | compared with B-141 (342 when B-141 is lower) |

MON-type commands: for each prompt text in the list SINCO calls SGPAR `035700` (`GPAR.md`) and
stores the value in B-137+n; on SGPAR's +0 (error, already printed) the command does not run. Then
`EXR` of the MON instruction with A = 144047 (the parameter block) [byte].

Routine 0: `$COMMAND NOT IMPLEMENTED` (`051574`) [byte].

## 5. How control comes back to `@` [byte, ITEM1 section 2]

Whatever SINCO returns (+0, +1, +2), the loop at `050412` jumps to OPCOM `050316`, which prints CR LF
(`026750` at `050346`), then the prompt. That is the empty line every command ends with.

## Pseudo-C

```c
void sinco(void) {
    int c = scab();
    if (c == 015) return;
    B145 = 0;
    if (c == '(') recfi_070130();
    int r = comab(B75, &rec);              /* exact 0, none -1, ambiguous -2 */
    if (r == -1) { B145 = 0; recover(0144744); return; }
    if (r != 0) { ermsg(0341); return; }
    if (B141 < rec.cls) { ermsg(0342); return; }
    if (rec.routine == 0) { print("$COMMAND NOT IMPLEMENTED"); return; }
    ...                                      /* ITEM1 section 4 */
}
```

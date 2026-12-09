# CLPAR `044777` - the parameter reader of the file system commands (S3FS)

Marks and conventions: `FRAMES.md` (S3FS frame: B[0] = X, B[1] = T, B[2] = A at entry, B[4] = return,
locals B[6]..). All numbers octal; `GRE` is greater-or-equal. Disassembly `re/006-S3FS.dis`. The
label CLPAR is from `006-S3FS.ghidra-symbols.txt` [label]; that `044777` is a routine entry is
[byte]: COLFI calls it (`033602 JPL I 33`, pool `033635` = `044777`) and 60 pool words in S3FS hold
`044777`.

Byte helpers it calls [not read; use from the call pattern, X = base, T = index]: `030062` read a
byte, `030070` read a byte of the descriptor, `030100` store a byte. `040730` prints the text that
follows the call [inferred: text at `045100` follows `045077`].

## 1. Inputs and outputs [byte]

| | |
|---|---|
| A (B[2]) | address of the descriptor: word 0 = two type characters, the question from word 1 on |
| X (B[0]) | output buffer for a string |
| T (B[1]) | output buffer size in characters for a string |
| the line | 144744, read position B-145 (M[144033]) |
| +0 return | A = error number (21, 23, 24, 44), or A = descriptor when the descriptor was bad |
| +1 return | number types: A:D = 32-bit value; string types: the buffer filled, A = descriptor |
| side effect | the parameter text, ended by `'`, is left in 145116; B-145 moved past it |

## 2. The descriptor `045004`-`045076` [byte]

B[7] := first char, B[10] := second char. Accepted:

| First | Second | Meaning (from the code that follows) |
|---|---|---|
| `P` | any | password: no echo at the question; `PP` keeps the text, else a hash |
| `S` | `A`, `U`, `F`, `S` | string, with a character set (section 5) |
| `I` | `D`, `B` | integer, default decimal / octal |
| `A` | `L`, `O` | access letters (section 7) |
| `X` | any | the rest of the line as it is |

Anything else: prints `$ILLEGAL DESCRIPTOR STRING.$` (`045077`-`045116`) and returns +0.

## 3. Reading the parameter text `045125`-`045217` [byte]

```
045125  c := line[B-145]
        c == CR : -> 046026 (missing parameter, section 4)
        type != 'X' and c == ' ' : B-145 += 1 ; again          ; leading spaces passed over
045145  n := 0
045147  loop while n <= 120:                                     ; up to 81 characters (index 0..120)
            c == CR : -> 045205                                 ; the CR stays to be read
            type != 'X' and (c == ' ' or c == ',') : -> 045204   ; the separator is taken
            param[n] := c (145116) ; B-145 += 1 ; c := line[B-145] ; n += 1
045204  B-145 += 1                                               ; after 81 characters this throws one away
045205  param[n] := '\''
045220  -> by type (sections 5-8)
```

So for every type except `X` [byte]:

- spaces before the parameter are passed over; **one** space or comma after it ends it and is taken;
- a comma right where the parameter starts is an empty parameter, and is taken;
- so `A ,B` gives A, an empty parameter, then B; `A,,B` gives A, empty, B; `A  B` gives A then B;
- at most 81 characters are kept; when 81 are kept the next character is passed over whatever it
  is - **also a CR**, so the read position then goes past the end of the line [derived from
  `045147`-`045204`; not measured];
- what follows the parameters a command reads is never looked at.

For `X` the parameter is the line from the read position up to CR (spaces and commas kept), at most 81
characters.

## 4. A missing parameter `046026`-`046103` [byte]

```
046026  if B-103 != 0 :                                     ; a MODE or batch job
            param[0] := '\'' ; -> 045220                     ; empty parameter, nothing asked
046035  print the question: text at A+1 (call 041071)
046040  type == 'P' :
            MON 3 (ECHOM) with A = -1 ; B-145 := 0
            repeat c := TCI() ; CWRIT(c) until c == CR        ; no editing, no echo
            B-145 := 0
        else :
            terminal word 42 bit 12 := 1 ; call S3CP GCOM 035567 ; bit 12 := 0
                                          ; the answer is a whole line, edited with EDIT (GCOM.md)
046072  skip spaces at B-145 ; -> 045145 (read the parameter from the answer)
```

- The answer is read from the start of the new line; anything after the first parameter in it is
  read by the command's next CLPAR calls (one answer line can hold several parameters) [byte:
  B-145 is not reset between calls].
- An empty answer (RETURN) gives an empty parameter: after the spaces the CR goes to `045205`
  [byte]. (Not "asked again".)
- The `P` path turns echo off and does not turn it back on; the next EDIT sets echo again
  (`EDIT.md` `026104`) [byte].
- What bit 12 of terminal word 42 does while GCOM runs [not known].

## 5. `S?` strings `045220`-`045347` [byte]

```
for i = 0 .. T-1:                          ; T = B[1]
    c := param[i] ; out[i] := c (after the test)
    c == '\'' : return +1                   ; ended inside the buffer (terminator copied)
    ok if c is A-Z, 0-9, '-', or '\''
    else SA: error 21
         c == ':' ok ; else SU: error 21
         c in ( ) ; " . ok ; else SF: error 21
         c == '*' ok (SS) ; else error 21
param[T] == '\'' : return +1 (exactly T characters, buffer full, no terminator)
else error 44 (TOO LONG PARAMETER)
```

On error 21 the bad character and a `'` are stored at `out[i]`, `out[i+1]` (`045635`-`045645`).

| Type | Characters allowed besides `A-Z 0-9 -` |
|---|---|
| SA | none |
| SU | `:` |
| SF | `:` `(` `)` `;` `"` `.` |
| SS | as SF and `*` |

So in a file name parameter (`SF`) a `'` ends the name early, `_` is error 21 (ILLEGAL CHARACTER IN
PARAMETER), and an empty parameter is the empty string [byte]. Lower case never arrives (TCI/ETCI).

## 6. `I?` numbers `045361`-`045656` [byte]

```
len == 0 : value := 0 ; return +1                         ; an empty number is 0
last char 'B' : len -= 1 ; octal                           ; 045367-045401
last char 'D' : len -= 1 ; decimal
else: second descriptor char 'B' : octal ; else decimal
decimal 045467: first char '-' : neg, skip it ; each char must be '0'..'9' else error 23 ;
                v := v*10 + d (32 bits, A:D; no overflow test)
octal   045550: first char '-' : neg ; each char '0'..'7' else error 24 ; v := v*8 + d
neg : v := -v (32-bit) ; return +1 with A:D = v
```

`+` is not accepted (error 23/24). A lone `-` is 0. `B`/`D` must be the last character.

## 7. `A?` access letters `045714`-`046025` [byte]

Each character sets one bit of the value: `R` bit 0, `W` bit 1, `A` bit 2, `C` bit 3; `AL` also `D`
bit 4 and `N` bit 5; `AO` also `X` bit 4. Any other character: error 21. Empty: 0.

## 8. `P?` and `X` `045657`, `045430` [byte]

- `PP` and `X`: copy the text to the output buffer as in section 5 with no character test
  (`045430`-`045461`); error 44 when longer than T.
- `P` with another second character: value := hash, for each character h := (h rotated left 3) + c
  (`045673`-`045705`), returned in A; D is the uninitialised B[14] [byte: B[14] is not cleared on
  this path].

## 9. Return `045615`-`045656` [byte]

`045633` X := 0 (string) / `045631` X := -1 (number); `045652 MIN ,B 4` (skip return); a number
stores A:D in B[2], B[3]. Errors: `045647 STA ,B 2` and the plain return. Exit through resident
`003776` with A = -17.

## Pseudo-C

```c
int clpar(const char *desc, char *out, int size, int32_t *value) {
    char t0 = desc[0], t1 = desc[1];
    if (!valid(t0, t1)) { print("$ILLEGAL DESCRIPTOR STRING.$"); return 0; }
    if (!(t0 == 'X')) while (line[pos] == ' ') pos++;
    if (line[pos] == '\r') {
        if (B103) { param[0] = '\''; goto typed; }
        ask(desc + 2);                      /* question text, word 1 on */
        if (t0 == 'P') read_noecho_line(); else gcom();
        while (line[pos] == ' ') pos++;
    }
    int n = 0;
    for (char c = line[pos]; n <= 0120; c = line[++pos], n++) {
        if (c == '\r') goto end;
        if (t0 != 'X' && (c == ' ' || c == ',')) break;
        param[n] = c;
    }
    pos++;                                  /* the separator, or the 82nd character */
end:
    param[n] = '\'';
typed:
    return by_type(t0, t1, out, size, value);   /* sections 5-8 */
}
```

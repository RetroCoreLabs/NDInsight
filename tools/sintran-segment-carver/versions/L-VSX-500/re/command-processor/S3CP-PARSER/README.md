# S3CP-PARSER - from the `@` prompt to a command body, SINTRAN III L07

The command processor's parsing, read instruction by instruction from the L07 carve, for a
step-by-step port into ndmonlib. Carve 2026-12-09. All numbers octal; bit numbers decimal.

Segments: `003-S3CP` (base 030000), `041-S3IMED` (base 026000), `006-S3FS` (base 026000),
`014-S3ERRP` (base 030000), resident `SINTRAN-DATA` (base 0). Marks in every file: **[byte]**,
**[label]**, **[inferred]**, **[measured]** (lane 2, `TEST-VECTORS.md`), **[not known]**.
Addresses are proven by bytes; labels are hints.

## The flow

```
OPCOM 050316 (ITEM1)
  CR LF (050346), prompt "@" or "R@" (050375-050405)
  GCOM 035567 ................................. GCOM.md
     terminal (B-103 = 0): EDIT 026060 ........ EDIT.md   characters from ETCI 027127 (TCI-ETCI.md)
                                                old-line editing, 32 control keys, TAB stops, 104 chars
     job (B-103 != 0): TCI 027032, skip CR/space, '@' required else $ILLEGAL COMMAND
  SINCO 051611 ................................ LOOKUP.md
     SCAB: only CR -> nothing
     B-145 := 0 (!), '(' -> 070130
     COMAB 035344 / ABL1 035457 over 3COMT 052077 (ITEM2): parts at '-', '*', first exact wins
        empty-name record 255: a line starting with a non-word character runs nothing
     -1 -> RECOVER 070134 ...................... RECOVER-AND-CC.md
           name by GPAR 'S', subsystem table 044002, then one MON 50 OPEN, "NAME" + MON 64 text
     -2 -> MON 64 341 AMBIGUOUS COMMAND ........ ERROR-TEXTS.md
     class > B-141 -> MON 64 342 PROTECTED COMMAND
     kind 0: call the routine (it reads its own parameters)
        S3CP bodies: GPAR family 035673-035720 .. GPAR.md  (I, S, R, N, G descriptors)
     kind 1..176777: MON-type command, SGPAR per prompt, EXR of the MON
     kind 177777: S3FS command through FILSYS 016561
        S3FS bodies: CLPAR 044777 .............. CLPAR.md (P, S?, I?, A?, X descriptors)
                     COLFI 033571 ............... COLFI.md (OUTPUT FILE:)
  back to OPCOM (any return)
```

The two conventions (S3CP 3ENTE frame, S3FS resident stack frame) are in `FRAMES.md`.

## The rules in plain words (each one cited in its file)

1. **At the terminal the line is EDIT's.** Characters are made upper case as they are read (`a`-`}`
   -> `A`-`]`) unless the terminal is set for lower case. DEL = CTRL-A. CTRL-Q kills the line,
   CTRL-D copies the rest of the last line and ends it, CTRL-W deletes a word, TAB goes to the next
   of the stops 8, 14, 30, 40, 50, 60, 70, 80. At most 104 characters.
2. **In a job** each line must start with `@` (after blanks), else `$ILLEGAL COMMAND`.
3. **The command word starts at the first character of the line** and ends at the first character
   that is not a letter, digit, `*` or `-`. A line that starts with anything else (a space, `@`,
   `,`, `.`) matches the empty-named table entry and runs nothing. A line that is empty or only
   spaces runs nothing.
4. **Abbreviations**: part by part at `-`; `*` stands for one letter or digit; fewer parts is a
   shortening; the first exact name wins at once; two shortenings are AMBIGUOUS COMMAND.
5. **Not a command**: a reentrant subsystem name, else a program file opened by name;
   failure prints `"NAME"` and the open's error text.
6. **Parameters are read by the command body**, with one of two readers:
   - S3CP's GPAR (MON-type and S3CP commands): one space or comma after the previous item, further
     spaces passed over; numbers octal unless `D`; empty number = 0; a missing parameter (CR)
     prints the question and reads a new line (also in a job).
   - S3FS's CLPAR (file commands): spaces before, one space or comma after; 81 characters at most;
     strings checked by type; numbers with `B`/`D`, empty = 0; a missing parameter is asked at the
     terminal and empty in a job; one answer line can hold several parameters.
   In both, a comma after spaces starts a new (empty) parameter, and the rest of the line after the
   parameters a command reads is never looked at.
7. **Errors** are MON 64 texts from the table at S3ERRP `034253`.

## Files

| File | Contents |
|---|---|
| `FRAMES.md` | the two calling conventions, the cells (B-103, B-143, B-145, 144744, 145116) |
| `TCI-ETCI.md` | one character from the terminal, case change, CR LF echo |
| `EDIT.md` | the line editor and its key table |
| `GCOM.md` | read one line; the terminal/job split (corrects ITEM1) |
| `LOOKUP.md` | SINCO, COMAB/ABL1 summary, the empty-name record (corrects ITEM1) |
| `GPAR.md` | S3CP parameter reader, five entries, separators, number, string, segment |
| `CLPAR.md` | S3FS parameter reader: descriptors, 81 characters, missing parameter, types |
| `COLFI.md` | OUTPUT FILE: |
| `RECOVER-AND-CC.md` | unknown word -> program file; the comment command |
| `ERROR-TEXTS.md` | error number -> text table (proves 341/342), PARAMETER NO. n IS ILLEGAL is the RT loader's |
| `TEST-VECTORS.md` | typed lines and what SINTRAN does, measured or derived with the address |
| `NDMONLIB-DIFFERENCES.md` | ndmonlib / sintranx code against the addresses, file:line |

## Not read yet (left for the next session)

- `070130` (a line starting with `(`); RECOVER's subsystem start `070213` and the program start
  after `070414`; the default type text put at `145707` at run time.
- `067432` (COLFI's open of a named output file), resident `010500`/`010506`, `016262` (S3FS
  cross-segment call), `041071` (S3FS question printer), the byte helpers `030062`/`030070`/`030100`.
- The file-name parser for `(DIR:USER)NAME:TYPE;VER` with quotes: CLPAR only checks the
  characters (`SF`); the splitting is done later by the file system (MON 50 path), which is outside
  S3CP/S3FS's parameter code and was not reached. OCTAL `040336` in S3FS was not read.
- Which S3CP command bodies call which GPAR entry, and which descriptor each S3FS command passes to
  CLPAR (needed to know per command whether `NAME,` asks); the bit-15 flags of 3COMT's class words.
- Who sets B-103 (MODE vs batch values), B-140/B-141, terminal word 42 bit 12, word 3 bit 5 and word
  -22 bit 7 (lower case).
- EDIT's MONED path with A != 0, the index-150 overflow message text, MON 64's framing.

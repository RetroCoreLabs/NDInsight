# RECOVER `070134` (a word that is no command) and CC `073527` (S3CP)

Marks and conventions: `FRAMES.md`. All numbers octal. The first part of RECOVER is in
`../ITEM6-PROGRAM-START-RECOVER.md`; this file adds the program-file step `070374`.

## 1. The order [byte]

1. SINCO: COMAB finds no command (-1): B-145 := 0, call RECOVER (`LOOKUP.md`).
2. RECOVER `070136`: B-174 := 1; `GPAR 035720` with the text `031303` = `S` `S` + `SUBSYSTEM NAME: `
   - an `S` string: the word from the line start up to a space, comma or CR, any characters, into
   145116; B-143 := 145116 (`GPAR.md` section 5).
3. Not starting with `(`: the reentrant subsystem table at `044002` with ABLOO (same name rule, no
   records skipped), class from `045503` -> 342; ambiguous -> 343 (AMBIGUOUS SUBSYSTEM); found -> start
   it (`070213`, not read).
4. Not a subsystem, or starting with `(`: **`070374`, one MON 50 OPEN**.

## 2. The program file `070374`-`070504` [byte]

```
070374  X := B-143 (the name, 145116) ; A := M[070507] = 145707 (a default-type text) ; T := 3
070377  MON 50 (OPEN)
070400  error -> 070467
070401  B-100 := file number ; call resident 010376 (pool 070510) ; A != 0 -> error 133
070406  word 3 of the file's record AND M[070511] != 0 -> error 133
070414  MON 167 (REENT) with T = file ; MON 117 (RFILE) ; ... start the program   [not read further]
070467  error: X := error ; print '"' ; print the text at 145116 (AOUTT 036621) ; print '"'
070476  B-174 == 3 : -> 070527
070502  A := X ; MON 64 (the error text) ; 3LEAV
```

- The name is opened **once**, with OPEN's own name rules: which users are tried and in which order
  is OPEN's (MON 50) choice, not the command processor's [byte: there is only one OPEN].
- The default type is the text at `145707`; in the carve that page is zero (`003-S3CP.dis`
  `145700`-`145720`), so the text is put there at run time [byte]. That it is `PROG` is [not known
  from the bytes]; lane 2 starts `:PROG` files by name [measured earlier, not re-checked here].
- A file that does not open prints `"NAME"` (the name as read, upper case because TCI/ETCI changed
  it), then MON 64's text, e.g. NO SUCH FILE NAME [byte; measured V9, V18].
- T = 3 for the open [byte]; what access 3 is [not looked up here].

## 3. CC `073527` [byte]

3COMT record 57 `CC` (`052443`), kind 0, routine `073527`. `073527 146142 EXIT` - the routine
returns at once. Nothing reads the rest of the line. The same routine is used by record 67 `ENTER`
and by record 255 (empty name, `LOOKUP.md` section 3).

What the user sees: the loop's CR LF and the next prompt (`LOOKUP.md` section 5). Since the word ends
at any non-word character, `CC(X)`, `CC.X`, `CC/X` are all CC [byte; `CC(X)` measured V13].

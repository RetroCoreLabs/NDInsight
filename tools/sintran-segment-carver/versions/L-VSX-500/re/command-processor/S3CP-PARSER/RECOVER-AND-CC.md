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
070414  MON 167 with T = file ; MON 117 ; ... start the program   (section 2a)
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

## 2a. After the open: `070414`-`070466`, and the exits `070336` / `070350` [byte]

Read 2026-12-10 from `003-S3CP.bin` (base 030000, byte-swapped, `nd100-dis -a -o -b 030000`). Pool
words are given with their contents (one more level on every `I` mode). Labels from
`SYMBOL-1-LIST`/`SYMBOL-2-LIST` L07 are hints only.

```
070414  T := B-100 (the file) ; A := M[070512] = 145702 [label PAREE]
070416  MON 167
070417  JPL I 74  -> pool 070513 = 021140 (resident; LAMDI in REENTRANT-START)
070420  A := M[070514] = 145774 [label RC2PL] ; MON 117 (RFILE)
070422  A != 0 -> 070350 (error exit)
070423  A := B-113 ; B-200 := A ; JPL I 70 -> pool 070515 = 015435 [label CHKAD]
070426  A := B-112 ;              JPL I 66 -> pool 070515 = 015435 again
070430  M[145462] [label UEFLG] := M[145462] with bits 6 and 2 cleared   (pool 070516)
070434  M[145602] [label 1XUST] := M[145602] with bit 0 cleared         (pool 070517)
070437  B-174 == 3 : JPL I 55 -> pool 070520 = 070372 [label XMLGR]
070444  T := B-100 ; X := M[070521] = 144063
070446  B-174 == 2 : T := B-100, X := 144063, call 013641 [label 2BREC] (pool 070522), then JMP 070336
070457  else:        T := B-100, X := 144063, call 013637 [label 2BSRE] (pool 070523), then JMP 070336
070463  T := B-100 ; MON 43 (CLOSE) ; JMP 070336
```

- The four parts in order: MON 167 on the open file, MON 117 (read) into `145774`, two calls of
  resident `015435` with B-113 and B-112, two flag words cleared, then one of two resident routines
  `013641` / `013637` chosen by B-174 (2 or not 2) with T = the file and X = `144063` [byte].
- `070456`/`070463`-`070465` (CLOSE) follow a `JMP 070336` in both branches, so they are reached only
  if `013641`/`013637` return one word after their link [inferred; those routines are not read].
- Exit `070336`: B-174 == 3 -> A := -1, call `070505`'s routine (pool contents `042027`) and jump
  through pool `070506`; else A := 0 and return through B-40 (`3LEAV` path as in section 2) [byte for
  the order; the pool targets not read].
- Error exit `070350`: B-174 == 3 -> the same as `070343`; else MON 64 with the error number in A
  (the text), MON 43 on B-100, return through B-36 [byte].
- **Still not read:** what MON 167 and MON 117 do with these arguments here (the MON-call side),
  resident `021140`, `015435`, `013641`, `013637`, and what B-174 = 2 / 3 mean (who sets B-174).
  Lane-2 bytes for this path: nd-lang `tests/bak-corpus/start1.corpus` (a program started by a
  shortened file name, files that do not open, lines that start with `(`, `,`, `.`, `@`).

## 3. CC `073527` [byte]

3COMT record 57 `CC` (`052443`), kind 0, routine `073527`. `073527 146142 EXIT` - the routine
returns at once. Nothing reads the rest of the line. The same routine is used by record 67 `ENTER`
and by record 255 (empty name, `LOOKUP.md` section 3).

What the user sees: the loop's CR LF and the next prompt (`LOOKUP.md` section 5). Since the word ends
at any non-word character, `CC(X)`, `CC.X`, `CC/X` are all CC [byte; `CC(X)` measured V13].

# Item 6 - a word that is not a command: RECOVER, the reentrant table, program files (S3CP, L07)

Carve 2026-12-04. Marks as in `ITEM1-MAIN-COMMAND-LOOP.md`. All numbers octal.

## 1. From SINCO to RECOVER [byte]

SINCO `051630`-`051636`: COMAB returned -1 -> `B-145 := 0` ; `X := 144744` (pool `051736`, the line
buffer that GCOM fills) ; `JPL I 102` -> pool `051737` = **`070134`** ; then return. `070134` is also
3COMT record 0 (`RECOVER`, kind 0) [byte]. So **an unknown word runs exactly the RECOVER command
body, with the line read again from its start.**

## 2. RECOVER `070134`, as far as read [byte]

```
RECOVER:
  B-174 := 1
  A := 031303 ("S SUBSYSTEM NAME: ") ; call GPAR 035720 ; B-143 := A
  call S3CP 042243 ; +0 -> JUMP 070557 ; +1 -> continue
  if B-50 != 0 : call resident 013244 (label RSATE)
  if B-174 == 0 : JUMP 070374
  if first byte of the word == '(' : JUMP 070374
  B-175 := B-145 ; B-145 := 0
  X := 044002 ; call ABLOO 035351 (item 2, no records skipped)    ; the reentrant table
  B-172 := T (record) ; B-145 := B-175
  if A != 0 : goto notfound
  index := (record - 044002) / 4
  class := M[045503 + index]   (read with the PTM bit cleared)
  if B-141 < class :
      if B-174 == 3 : JUMP 070343  else  MON 64 with A = 342 ; return
  070213 ... start the reentrant subsystem (calls 070326 = resident 021140 (label LAMDI),
             070327 = S3CP 070372, ...)                                   [not read further]
notfound (070276):
  if A == -2 :                           ; ambiguous subsystem name
      if B-174 == 3 : JUMP 070343  else  MON 64 with A = 343 ; return
  JUMP 070374                            ; none: the program-file path    [not read]
```

So the order is [byte]: **3COMT command -> reentrant table `044002` (ABLOO, same abbreviation rule,
class check from `045503`) -> `070374`** (program file, not read). The duplicate code at
`051160`-`051350` (item of the 2026-12-03 carve, also `X := 044002`, `ABLOO`, class table `045503`,
"AMBIGUOUS SUBSYSTEM", then `SRCHI 036667` and MON 50) has no P-relative reference into its start
found; it is a second copy of the same steps, owner [not known].

## 3. The reentrant table

- 4-word records from `044002`, name pointer in word 0, read with the PTM bit cleared (ABLOO), end
  marker word 0 = `177777` (same walk as 3COMT) [byte for the walk].
- One class word per record in a parallel table from `045503` [byte].
- `044002` is inside S3CP's address range, but it is read with the PTM bit cleared, i.e. through the
  other page table, so its contents are not the S3CP carve's words at `044002` [byte: the carve at
  `044002` is S3CP code]. Where that table lives in memory and on disc
  [not known].

## 4. The program-file path (user :PROG, then SYSTEM :PROG)

Not reached in this session. Start points to read next: `070374` (RECOVER's "not found" target),
and in the duplicate code `SRCHI 036667` then `MON 50` (OPEN) at `051243`. Which user is tried first
and whether SYSTEM's file is tried second: [not known].

## 5. Calls out of the segment seen

GPAR (S3IMED inside), resident `013244`, MON 64, resident `021140`, and whatever `070374` does.

## 6. Self-contained?

**NO** (MON 64, resident calls, table read through the other page table). The lookup inside it
(ABLOO) is self-contained apart from one resident word (item 2).

## 7. Open

- `070374` onwards: opening `<word>:PROG` (which directories, which order, the error texts).
- `070213` onwards: starting a reentrant subsystem (read as far as MON 167 in `REENTRANT-START/`).
- `042243` (called at the start of RECOVER), and what B-174 = 3 means.
- Where the reentrant table `044002` lives (which page table, which physical pages).

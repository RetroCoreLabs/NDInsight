# Item 2 - the name lookup COMAB and the abbreviation rule (S3CP, L07), carve 2026-12-04

Marks as in `ITEM1-MAIN-COMMAND-LOOP.md`. All numbers octal. Every step below was read from the
words in order (`re/003-S3CP.dis`, `035344`-`035566`); the meaning of the cells is from the code.

## 1. Inputs and outputs

- Typed word: byte buffer whose base is in **B-143**, read position **B-145** (CREAD reads
  `buffer[B-145++]`, BACK steps back one).
- Table: X = address of the first 4-word record. Record word 0 = address of the name (a word address,
  2 characters per word, ended by `'`), word 3 = class word.
- Name characters are read by O1REA (`027235`): base **B-142**, position **B-144**, read with the PTM
  status bit cleared around the LBYT (`BSET ZRO SSPTM` / `BSET ONE SSPTM`).

## 2. CLASS(c) - `035434`..`035456` [byte]

Returns 1 when c is `A`-`Z` (101-132), `0`-`9` (060-071) or `*` (052); otherwise 0. Signed compares;
no lower case.

## 3. ABL1 `035457` - compare the typed word with one name [byte]

```
ABL1(A = name address, X = record):
  B-142 := A ; B-144 := 0          ; name read position
  B-175 := 0                        ; count of name parts that were shortened
part:
  B-200 := B-145                    ; (saved, not used again in this routine)
next:
  c := CREAD() ; B-177 := c
  n := O1READ() ; B-176 := n
  case 2*CLASS(c) + CLASS(n) of     ; jump table at 035500 (RADD SX DP + four JMPs)
   3 (both letter/digit/*):
        if c == n or c == '*' : goto next          ; typed '*' matches any one letter/digit
        else goto nomatch
   2 (typed letter, name not):  goto nomatch       ; typed part is longer than the name part
   1 (typed ended, name not):                      ; typed part is a shortening
        repeat n := O1READ() ; B-176 := n until CLASS(n) == 0
        B-175 += 1
        fall into 0
   0 (both ended):
        case 2*(c == '-') + (n == '-') of          ; jump table at 035536
         0: result := (B-175 == 0) ? 0 : 1 ; goto done     ; word ended, name ended
         1: result := 1 ; goto done                         ; word ended, name has more parts
         2: goto nomatch                                    ; word has more parts than the name
         3: goto part                                       ; next hyphen part
nomatch:
  result := 2
  repeat c := CREAD() until c != '-' and CLASS(c) == 0      ; eat the rest of the typed word
done:
  BACK()                            ; give back the character that ended the word
  return A := result                ; 0 exact, 1 shortened, 2 no match
```

The rule in plain words [byte for every step]:

- The typed word and the name are cut at `-` into parts. Part by part, the typed part must be the
  start of the name part (a typed part may be empty: `-FILES` against `LIST-FILES` is a shortening).
- A typed `*` stands for any one letter or digit of the name.
- The typed word may have fewer parts than the name (that counts as shortened); it may not have more.
- Any character that is not a letter, digit, `*` or `-` ends the typed word (space, comma, CR, ...).
  The ending character is given back (BACK) for the command to read.
- **Exact** (0) only when no part was shortened and the part counts are equal.

## 4. COMAB `035344` / ABLOO `035351` - walk the table [byte]

```
COMAB:  B-175 := 1 (skip flagged records) ; goto walk
ABLOO:  M[144167] := M[004325] (resident cell, label GNSRE) ; B-175 := 0
walk:
  B-200 := -1 (none found) ; B-176 := B-145 (start of the typed word)
  loop over records, X += 4:
     read word 3 into D and word 0 into A, PTM bit cleared around the two reads
     if A == 177777 : break                          ; end of table
     if B-175 != 0 and bit 15 of word 3 : next record
     B-145 := B-176 ; A := ABL1(A, X)
     if A == 0 : return A = 0, D = 0, T = X           ; exact: first exact wins at once
     if A == 1 :
        if B-200 == -1 : B-200 := 0 ; B-177 := X      ; first shortening remembered
        else if B-200 == 0 : B-200 := -2              ; second shortening: ambiguous
  return A = B-200, T = B-177, D = 177777            ; -1 none, 0 one shortening, -2 ambiguous
```

X itself comes back unchanged (3LEAV restores the caller's X); the record is in T. SINCO takes it
with `COPY ST DX`. Note: an exact match later in the table beats earlier shortenings, and an exact
match also wins when shortenings before it were ambiguous [byte: exact returns before B-200 is
looked at].

Which records have bit 15 in the class word: [not read]; SINCO calls the COMAB entry (skip them),
RECOVER calls ABLOO (does not skip).

## 5. Ambiguous and unknown names (what the caller does)

- In SINCO [byte, `051630`-`051640`]: -1 -> RECOVER `070134` (item 6); -2 -> MON 64 with A = 341.
- In RECOVER [byte, `070165`-`070310`]: lookup in the reentrant table `044002` with ABLOO; -2 -> MON 64
  with A = 343 (unless B-174 == 3); -1 -> `070374` (file path, item 6).

## 6. Self-contained?

| Routine | Address | Self-contained? | What it needs |
|---|---|---|---|
| CLASS | `035434`-`035456` | **YES** | nothing (registers only, ends with EXIT) |
| ABL1 | `035457`-`035563` | **YES** | S3IMED at `026000` (3ENTE `027346`, 3LEAV `027430`, CREAD `027222`, O1REA `027235`, BACK `027314`); frame at B = `144200` with B-37 = `027346`, B-36 = `027430` [values inferred], B-116 = stack pointer, B-143/B-145 typed buffer, name text readable through the page table O1REA selects |
| COMAB | `035344` | **YES** | as ABL1, plus the table at X |
| ABLOO | `035351` | **nearly** | as COMAB, plus it reads resident word `004325` and writes `144167` (plain memory, no call) |
| S3IMED CREAD / O1REA / BACK / SCAB / CWRIT / 3ENTE / 3LEAV | `026000` segment | **YES** | memory only |

None of these has a privileged I/O instruction, a monitor call or a call into resident code [byte].
Only `BSET ZRO/ONE SSPTM` (the PTM status bit, which selects the page table used for data reads) is
there; in a test with both page tables mapping the same memory it changes nothing. Whether a ring-0
program may change that bit on the real machine: I have not verified it.

Minimum test set-up for running COMAB as real code [inferred from the above]: load S3IMED at
`026000` and S3CP at `030000`; B = `144200`; B-37 := `027346`, B-36 := `027430`, B-116 := `144566`
(the value OPCOM uses); B-143 := buffer address, B-145 := 0; X := `052077` (3COMT); call `035344`;
read A (status) and T (record).

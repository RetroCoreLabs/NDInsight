# MON 315B (octal) - LAMUFunction, worker MLAMU

Performs the LAMU functions (logically addressed memory units). This folder holds the
**entry, the parameter checks and the dispatch** only; the twelve function bodies are not carved.
All values octal. SINTRAN III VSX/500 **L07**.

- Listing: [`315B-LAMUFunction.ASM`](315B-LAMUFunction.ASM)
- Model: [`315B-LAMUFunction.pseudo.c`](315B-LAMUFunction.pseudo.c)

## Where the code is (byte-proven)

| Role | Segment | Address | Byte offset | Value |
|------|---------|---------|-------------|-------|
| GOTAB[315B] | `026-S3IMPIT` | `071550B` | | `072114B` = MFELL |
| MCTAB[315B] | `044-S3IDPIT` | `006135B` | 2234 | `064224B` |
| MLAMU | `025-S3IRPIT` (load 032000B) | `064224B-064443B` | 26920 | `144037B` (`SWAP SB DX`) |

The index listed this worker as `GETSY` in `030-S3SM5`. `GETSY` and `MLAMU` have the same value;
the RPIT code is the LAMU call (GET4, a 1-13B function switch), so the worker is `MLAMU` in RPIT.

## What it does

1. `GET4`: D0 = function, D1-D3 = parameters 2-4 (frame words B+20B-B+23B).
2. Function 0 or above 14B: error **174B**. 14B reaches the table and gets 174B too.
3. A check before every function except 10B (get information); for 3 (connect) and 4
   (disconnect) only when parameter 3 (D2) is nonzero: frame word B+17B bits 0-1 nonzero gives
   error **25B**, unless `BACKG` (004004B) is nonzero and the word at 144037B is 1 or more.
   What B+17B and 144037B are is **not resolved**.
4. Dispatch by `P := P + D0` into a one-word-per-function jump table (targets in the listing).
5. Exits: error = A := code, no skip; success = A := 0 and a skip return (064334B). Both leave
   through `BRELE` (010610B) and `RETST` (010331B).

The manual's function list (create, delete, connect, disconnect, protect, get info, create
system LAMU, create temporary system LAMU, and 13B added in L) is in
`Developer/MON/calls/315B_LAMUFunction.yaml`. Functions 5 and 6 share one body (065153B).

## Open (this folder is thin for building the functions)

- Every function body (064444B ... 065610B).
- Which success path each body takes back to 064334B, and the result write-back at 064340B-064410B.

## Function 12B (create temporary system LAMU), body 065554B-065601B [byte, read 2026-12-13]

Read from `segments-ref/025-S3IRPIT/025-S3IRPIT.asm`. Measured with nd-lang probe MPAR on lane 2 (Func 12B, Para2 0,
Para3 6, Para4 272B): skip return, A 0, Para2 177774B, Para3 6, Para4 500B (nd-lang
`docs/measurements/round24-lane2-2026-12-13.md`).

```
065554  B+37 := B+23 (Para4) ; B+23 := 0
065557  call RCRS 065331      ; the create routine; function 11B (065324) enters it after its own check
065560  call 066065           ; not read
065561  LDATX 2 ; BSET ONE 0 DA ; STATX 2      ; bit 0 of word 2 of the entry at X set
065564  swap B+23 and B+37    ; B+23 := 272 (the given Para4), B+37 := what RCRS left in B+23
065570  B+22 := 0 ; call 064537 (inside the body of function 3, connect, 064532)
065572  A = 0: B+23 := B+37 ; -> 064334 (ok exit, skip, A := 0)
        else:  B+40 := A ; call 065044 (inside function 2, delete) ; A := B+40 ; -> 064332 (error exit)
```

RCRS 065331B, the parts read:
- Para2 (B+21) 0: B+21 := -2, then a loop (065347-065360): 066065 is called for each number, B+21 counted down,
  until it gives 0; so Para2 comes back as the LAMU number (177774B = -4 measured). What 066065 tests: not read.
- Para4 (B+23) 0 (as function 12B gives it): 065427-065431 word -170 := 0, word -171 := Para3; MON 61 at 065436;
  its normal return at 065440 calls ALTOF and stores A in B+23 and T in B+34, then the entry: word 0 B+23, word 1
  B+22 (Para3, the pages), word 2 the constant 140000B, word 3 B+34. Whether ALTOF keeps A was not read, so that
  B+23 (500B measured) is MON 61's answer is a reading, not proven.
- Write-back 064367-064404 for functions 1, 11B, 12B: Para2 := B+21, Para4 := B+23 (through the local copies of the
  parameter addresses at 064220 and 064222); Para3 is not written.

Open: 066065, 064537 (connect), 065044, what MON 61 here gives, and what connecting at 272B does to the page table.

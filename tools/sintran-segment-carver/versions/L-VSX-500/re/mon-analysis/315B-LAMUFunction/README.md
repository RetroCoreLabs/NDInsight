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

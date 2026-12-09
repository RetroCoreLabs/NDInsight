# Does the client side ever read the disc addresses or the 10-byte head of a remote 244B entry?

**Date:** 2026-12-09
**Question:** a COSMOS file server (`*FA-SERVER`) answers a remote MON 244B (GetDirEntry) with the
42-byte directory entry (manual ND-860228.2 Appendix C). Bytes 0-9 are a head
(`D0 01 02 40 00 00 05 40 00 00` in the captures), bytes 26-37 are the object file, user file and
bit file pointers. Does any code on the CLIENT machine use those bytes?
**Short answer:** in every piece of client code that handles the reply - the File-User segment
(segment 22), the kernel's GetDirEntry worker and the ND-500 monitor's 244B pass-through - the 42
bytes are moved as one block and no single byte of them is read. What a user program does with the
buffer after the MON call returns is NOT covered here (see section 5).

All addresses and values are octal. Code read from the L-VSX-500 carve
(`tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/`, nd100-dis listings of the
carved segments).

---

## 1. Segment 22 IS the COSMOS File-User program

`COS-FAU-VSX-E03:MODE` (user COSMOS-BASIC on the SMD0 pack) does `ABORT RTRFA`, then
`READ-BINARY ... COS-FAU-VSX-E:BPUN 22` and `SEGMENT-WRITE-PROTECT 22`.
`COS-FAU-VSX-E03:BPUN` loaded (ENNS0 `bpun2raw.py`) gives 45056 words at 26000-155777. Compared word
by word with the carved `segments/022-S3RFAC.bin`: **45056 of 45056 words equal.** So the carved
segment `022-S3RFAC` is the File-User code, and its `022-S3RFAC.symbols.txt` (names from
SYMBOL-1-LIST, e.g. `EDIT`, `MONED`) does NOT describe it - ignore those names in this segment.
The RT program is `RTRFA` (RT description 12733, start address 27235 in segment 22,
`inputs/list-rt-programs.txt`).

## 2. File-User: the 244B arms (segment 22)

The File-User forwards a MON call as an `SIII-special` request and switches on the MON number. The
number 244 sits in literal pools; the only P-relative loads of those literals in the whole segment
that are followed by `SKP IF DA EQL ST` are these two (found by decoding every word of the segment,
not by searching text):

**Request side, `056507`** - `LDT 106` (-> literal `056615 = 000244`), `SKP IF DA EQL ST`.
On 244: `056512 LDA I ,B -170` takes ONE word (the directory index) and `056517 JPL I 67`
(-> `056606`) puts it into the request. Nothing of a directory entry exists at this point.

**Reply side, `062244`** - `LDT 106` (-> literal `062352 = 000244`), `SKP IF DA EQL ST`.

```
062247  SAA 51          ; 51B = 41 = length minus one -> 42 bytes
062250  SWAP CLD SA DD
062251  LDT ,B -164     ; destination address (the caller's entry buffer)
062252  STF ,B -152
062253  LDF ,B -152
062254  STF ,X 7       ; byte descriptor (length, address) into the call block
062255  LDF ,B -170
062256  STF ,X 12      ; reply cursor into the call block
062257  JPL I -115     ; -> cell 062142 = 067106, take the next reply parameter into it
062260  JPL I -115     ; -> cell 062143, error exit
062261  LDX ,B -176
062262  LDA ,X 6       ; status word of the getter
062264  LDF ,X 7       ; descriptor back
062266  LDF ,X 12      ; cursor back
062270  LDA ,B -160
062271  SAT 3
062272  SKP IF DA UEQ ST
062274  STZ ,B -145
062275  JMP I -127     ; -> cell 062146 = 062744, common exit
```

The 244 arm builds a 42-byte descriptor, lets the getter fill it, checks the getter's status and
leaves. **No load from the 42 bytes anywhere in the arm.** The getter at `067106` is the same one the
214B (GetUserName) arm uses at `062225` (same cell `062142`) with a 16-byte descriptor (`062215
SAA 17`); its only inputs are the descriptor and the reply cursor in the call block (X+7, X+12) - the
MON number is not passed to it, so it cannot treat a directory entry differently from a user name.
Its first part (`067106-067240`) reads the parameter's type and length bytes from the reply and
stores bytes with `SBYT` into the descriptor's area.

## 3. Kernel: GetDirEntry worker GDIEN, remote branch (segment 006-S3FS)

`GDIEN = 107111` is reached only through the MON worker table: the word `107111` occurs as data only
at `006064` in `044-S3IDPIT` / `053-S3SDPIT` (the MON 244 slot). The remote branch:

```
107143  BSKP ONE 170 DT   ; bit 15 of T set -> remote
107160  LDT ,B 1 / BSET ZRO 170 DT / STT ,B 103   ; index without bit 15
107163-107174  three addresses into the File-User call block:
               X+24 = B+103 (index), X+25 = B+6, X+26 = B+51 (entry buffer)
107176  JPL I 44     ; -> cell 107242 = 020274 FILUS (SYMBOL-2-LIST), hand over to the File-User
107177  JMP 165      ; error return -> 107364 store status
107200  LDA ,B 0     ; caller's buffer address
107201  LDX 40 / RADD SB DX   ; X = B+51 (literal 107241 = 000051)
107203  SAT 25       ; 25B = 21 words = 42 bytes
107204  JPL I 37     ; -> cell 107243 = 031064 SUCPB, copy system -> user
107206  LDA ,B 101 / STA ,B 2  ; returned A register
```

The 21 words at B+51 go to the user's buffer in one copy. **GDIEN reads none of B+51..B+75.**

## 4. ND-500 monitor pass-through (segment 030-S3SM5, copy in 062-S3SSM5)

The only `MON 244` instruction in the whole carve is at `123115` in `030-S3SM5` (and the same bytes in
`062-S3SSM5`), inside the ND-500 monitor's GDIEN (`123037`, N500-SYMBOLS). It issues the call on
behalf of an ND-500 program into a local buffer, then:

```
123126  SAA 25 / RADD CLD SA DL   ; 25B words = 42 bytes
123130  MOVEW                     ; to the ND-500 caller
```

No byte of the entry is read in between.

## 5. Table

| Bytes | Read by client code? | Where | What for |
|---|---|---|---|
| 0-9 (head `D0 01 02 40 00 00 05 40 00 00`) | **No** | File-User 062244-062275; GDIEN 107200-107204; ND-500 monitor 123126-123130 | only moved as part of the 42-byte block |
| 10-25 (directory name) | No | same | same |
| 26-29 object file pointer | **No** | same | same |
| 30-33 user file pointer | **No** | same | same |
| 34-37 bit file pointer | **No** | same | same |
| 38-41 unreserved pages | No | same | same |

## 6. What is NOT proven (GUESS until checked)

- **GUESS, NOT VALIDATED:** that the File-User's destination `B -164` in the reply routine is the
  kernel's `B+51` (handed over as X+26 by GDIEN). The FILUS -> RTRFA handover was not followed byte
  by byte. The conclusion "not read" holds for both pieces of code either way, but the chain between
  them is not read.
- **GUESS, NOT VALIDATED:** the rest of the getter `067106` past `067240` was not read; it is
  generic by its inputs (section 2), not by a full read.
- **Not answered:** which user programs call 244B with bit 15 set, and what they do with the entry
  after the call returns (LIST-FILES, FILE-STATISTICS, LIST-DIRECTORIES-ENTERED). The command
  processor segments `003-S3CP` / `013-S3SCP` contain no `MON 244` instruction (they do contain `EXR`
  sites, not followed). The capture `fa_stat_d102_d100.h` shows a FILE-STATISTICS on D102 sending an
  SIII-special whose word parameter is `00A4` (= 244 octal), but which client program made that call
  was not traced. A user program is free to read any word of the buffer; that is the remaining open
  question for "does anything on the client use bytes 26-37".
- The 42-byte reply in that capture (2.551872 s) carries the head, `PACK-ONE'` and the pointers
  `400048FC 400048FE 00004824` plus `00003FD2` unreserved pages, followed by `A2 0001` (A = 1).

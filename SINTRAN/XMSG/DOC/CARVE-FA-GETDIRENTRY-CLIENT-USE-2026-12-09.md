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
- **Answered in section 7 (follow-up carve):** which client code asks for a remote 244B entry and
  which bytes it reads. Original text: which user programs call 244B with bit 15 set, and what they do with the entry
  after the call returns (LIST-FILES, FILE-STATISTICS, LIST-DIRECTORIES-ENTERED). The command
  processor segments `003-S3CP` / `013-S3SCP` contain no `MON 244` instruction (they do contain `EXR`
  sites, not followed). The capture `fa_stat_d102_d100.h` shows a FILE-STATISTICS on D102 sending an
  SIII-special whose word parameter is `00A4` (= 244 octal), but which client program made that call
  was not traced. A user program is free to read any word of the buffer; that is the remaining open
  question for "does anything on the client use bytes 26-37".
- The 42-byte reply in that capture (2.551872 s) carries the head, `PACK-ONE'` and the pointers
  `400048FC 400048FE 00004824` plus `00003FD2` unreserved pages, followed by `A2 0001` (A = 1).

---

## 7. Follow-up: the client code that asks for the entry and reads it (2026-12-09)

**Short answer:** the File-User (segment 22) has its own "full remote file name" routine at
`034540`. It sends `170` (wire `0x0078`, a file entry for a name), then `244` (wire `0x00A4`)
with the directory index, then `214` (wire `0x008C`) with the user index, into its own frame.
From the 42-byte entry it reads **only the directory name**: bytes from byte 10 onwards, one at a
time, until the first `'` or 16 bytes. **Bytes 0-9 (the head) are never loaded. Bytes 27-41 are
never loaded. Byte 26 is loaded only when the name is 16 characters with no `'`, and then only
compared with `'`; the result is the same either way.** This routine is reached from the
LIST-FILES / FILE-STATISTICS command body and from MON 327B function 9. No other code in the carve
was found that asks for a remote entry and then reads it (see 7.6 for what was not followed).

Same carve as above (L-VSX-500, `segments-ref/022-S3RFAC/022-S3RFAC.asm`,
`re/006-S3FS.dis`). All numbers octal unless written `0x`.

### 7.1 How the kernel reaches the File-User: FILUS and its function number

The kernel hands over to the File-User through `FILUS` (`020274`) with a function number in X.
GDIEN does `107175 SAX 33` before `107176 JPL I 44 (-> FILUS)`. In segment 22 the dispatcher at
`026003-026016` does `AAX -50 / ... / AAX 50 / LDX I ,X 62 / JPL ,X 0`: the cell at `026076`
holds `026026`, so the routine is `table[X]` with the table at `026026`:

| X | cell | routine | what it is |
|---|---|---|---|
| 33 | `026061` | `033167` | MON 244 forwarder used by GDIEN (sections 2-3) |
| 44 | `026072` | `034540` | the full-remote-name routine of this section |

Every `JPL I` to a cell holding `020274` in 006-S3FS was listed by decoding every word (51
sites). X = 44 is set at exactly two of them:

- `156733 SAX 44 / 156734 JPL I 57`, inside the shared LIST-FILES / FILE-STATISTICS body (entries
  `155476` LIST-FILES with SSK = 0, `155500` FILE-STATISTICS with SSK = 1; the next command entry
  is `157245`). Eight addresses go into the call block at X+24 ... X+33 (`156702-156732`).
- `113067 SAX 44 / 113070 JPL I 131`, in the routine at `113031`. That routine is entered only
  from `112252 JMP I 155` (cell `112427` = `113031`) in the routine at `112240`, which is entered
  only from `111610 JMP I 146` (cell `111756` = `112240`) in the jump table of `MFFSC` (`111563`,
  MON 327B FileSystemFunction): `111577 RADD ST DP` after `AAT -1`, so table slot `111600 + T - 1`;
  `111610` is **function T = 9**.

### 7.2 GDIEN's other two entries never go remote

`107106` (`WDIEN`, MON 311B slot `006131`), `107111` (`GDIEN`, MON 244B slot `006064`) and `107114`
(`GNAEN`, MON 245B slot `006065`) share one body. `107123-107136` turn SSM into `B+104` and SSK
into `B+105`; `107137 LDA ,B 105 / JAF -> 107211` and `107141 LDA ,B 104 / JAF -> 107211` skip the
remote branch at `107143` when either is set. Only the `107111` entry clears both. So a remote
entry comes **only** from a real MON 244 with bit 15 set. In the whole carve the only `MON 244`
instruction is the ND-500 monitor's (`030-S3SM5` / `062-S3SSM5` `123115`); `003-S3CP`, `013-S3SCP`,
`006-S3FS`, `012-S3SFS` and `022-S3RFAC` have none, and their `EXR` sites (S3CP/S3SCP `037764`,
`051713`, `111514`, `112757`, `113040`; S3FS/S3SFS `050760`, `051073`, `051405`, `051417`, `121240`,
`121524`, `133135`, `141763`) execute bit or table words, not a MON 244 (each was read). The
listing commands do not issue MON 244; they call File-User entry 44, which builds the 244 request
itself.

### 7.3 The routine at 034540, step by step

The File-User calls a routine by filling the callee's frame through X = `B-176`: caller's `X+6`
becomes callee `B-172`, `X+7` -> `B-171`, `X+10` -> `B-170`, `X+11` -> `B-167`, `X+14` -> `B-164`,
`X+15` -> `B-163`, `X+16` -> `B-162`, `X+17` -> `B-161`. (This offset rule was read off the code, not off
the ENTR description: it is the only one under which `041145` uses its parameters consistently -
source descriptor with `LBYT`, output descriptor with `SBYT` - and under which the 244 arm's
`LDA I ,B -170` takes the index from `X+10`.) The request sender is the cell `034745` =
`055540`; its routine switches on `B-171` (the MON number, `055674 LDA ,B -171`) and the 244 arm
(`056507`, section 2) takes one word through `B-170`.

| Address | What it does |
|---|---|
| `034677-034707` | `SAA 170 / STA ,X 7`: request **170** (`0x78`). Name buffer `B-124` in (`X+10`) and the reply into `B-124` (`X+11`). |
| `034711-034714` | `LDA I ,B -167 / SAT 1 / SKP IF DA EQL ST`: only goes on to the directory when the caller's flag word is 1. |
| `034715-034723` | `LDA ,X 0` with X = `B-124+37` (frame word `B-65`), `SHA 4`, `SHA ZIN SHR 14`, into `B-156`: the directory index, taken from the 170 reply. |
| `034730-034751` | `LDA 16` (cell `034746` = `000244`) -> `X+7`; `X+10` = address of `B-156` (the index); `X+11` = address of `B-155` (the reply buffer); `JPL I -4` -> `055540`. Request **244**. The 42 bytes land in `B-155 .. B-131` (21 words). |
| `034753-034775` | `SAA 11 / STA ,B -127` (= 9), `STZ ,B -125`; descriptor (`SAA 51` = 42 bytes, address `B-155`) -> `X+6`; output descriptor `B-164` -> `X+11`; `X+14` = 9, `X+15` = 0, `X+16` = `047` (`'`), `X+17` = `020` (16); `JPL I -31` -> cell `034744` = `041145`. |
| `034777-035003` | `X+14`, `X+15` back into `B-127`, `B-125` (the two indexes, not entry bytes). |
| `035004-035024` | `LDA ,X 0` with X = `B-65` again, into `B-157`; `LDA 52` (cell `035067` = `000214`) -> `X+7`; request **214**, index `B-157`, reply to the caller's address in `B-165`. |
| `035026-035064` | builds two 16-byte descriptors (`B-161`, `B-166`) and calls cell `035072`; copies words from `B-63` upwards to the caller (`B-170`); return. Not read in detail; none of it addresses `B-155 .. B-131`. |

### 7.4 What 041145 reads: the byte loop

```
041150  LDA ,B -164 / AAA 1 / STA ,B -164   ; source index + 1 first  -> 9 + 1 = 10
041153  STZ ,B -160                         ; count = 0
041154  LDX ,B -164 / LDT ,B -172 / LBYT    ; A = entry byte [index]
041157  LDT ,B -162 / SKP IF DA UEQ ST      ; byte = "'" ?  -> 041204 end
041162  LDA ,B -160 / LDT ,B -161 / SKP IF DA LST ST   ; count >= 16 ? -> 041204 end
041166  LDT ,B -172 / LBYT                  ; same byte again
041170  LDX ,B -163 / LDT ,B -167 / SBYT    ; into the output name
041173  source index + 1, output index + 1, count + 1, JMP 041154
041204  count < 16 ? -> 041210 SAA 47 / SBYT  ; close the output with "'"
```

`B-172` is the first word of the descriptor the caller put in `X+6` (address `B-155` of the
entry buffer), `B-164` is the source index. The first byte loaded is byte 10. The loop stops at
the first `'` or after 16 copied bytes. A 16-character name with no `'` makes it load byte 26
once more, compare it with `'` and stop; the same thing happens whether it matches or not.

### 7.5 Every read of the 42-byte buffer, followed by address

The buffer is frame words `B-155 .. B-131` of the routine at `034540` (`034540`-`035064`). Every
instruction in that routine with a B-relative operand from `B-160` to `B-120` was listed by
decoding each word: `B-127`, `B-125` (the two indexes), `B-156`, `B-157` (index words), `B-160`.
**None touches `B-155 .. B-131`.** The buffer's address is formed twice, by register arithmetic
(`034746-034747`: `RADD CLD SB DA / AAA -155` for the request, `034760-034763` for the
descriptor), and handed on twice: to the request sender (which writes it) and to `041145` (which
reads it as in 7.4). The word loop at `035046-035056` copies from `B-63` upwards, outside the
buffer.

| Bytes | Read by the client? | Where | What for |
|---|---|---|---|
| 0-9 (head) | **No** | - | never loaded |
| 10-25 (directory name) | **Yes**, up to the first `'` | `041154`, `041166` (`LBYT`) | copied into the output name (descriptor `B-164`) |
| 26 | only when 10-25 hold 16 characters and no `'` | `041154` | compared with `'`, no effect |
| 27-29, 30-33, 34-37 (object, user, bit file pointers) | **No** | - | never loaded |
| 38-41 (unreserved pages) | **No** | - | never loaded |

So for the D102 -> D100 capture: `PACK-ONE'` is bytes 10-18; the client loads bytes 10-18 and
nothing else of the entry.

### 7.6 The D102 FILE-STATISTICS capture, frame by frame

`libxmsg extras/tests/vectors/fa_stat_d102_d100.h` (read only). `C` client D102, `S` server D100.
Wire values are hex.

| Time | Dir | What it is |
|---|---|---|
| 0.000 | C | connect letter to `*FA-SERVER` (`2A46412D534552564552`), system `D100` |
| 0.076 | S | confirmation |
| 0.340 | C | `92 0002 92 0001 F2 0001 A2 07D0 ...`: carries `BAK05  SYSTEM` and `SYSTEM'` (session set-up; not decoded further) |
| 0.418 | S | short ack |
| 0.631 | S | reply to it, no values |
| 0.771 | C | short ack |
| 1.036 | C | `92 000C 92 0002 F2 0001 92 0078 F2 0002 8C 80 46 B0 3E "(SYSTEM)SINTRAN:DATA'SINTRAN:DATA'" ... A2 0000 A2 FFFF`: **request 170 (0x78)**, the name and file number 0 |
| 1.112 | S | short ack |
| 1.519 | S | reply: `A2 0000 A2 0000 A2 0001 B0 40` + the 64-byte object entry (`SINTRAN'`, `DATA`) |
| 2.168 | C | short ack |
| 2.213 | C | `92 000C 92 0003 F2 0001 92 00A4 F2 0002 8C 80 03 A2 0000`: **request 244 (0xA4)**, directory index 0 |
| 2.288 | S | short ack |
| 2.552 | S | reply: `B0 2A` + the 42-byte entry (`D0 01 02 40 00 00 05 40 00 00 PACK-ONE' ...`), `A2 0001` |
| 2.644 | C | short ack |
| 2.674 | C | `... 92 008C ... A2 0000`: **request 214 (0x8C)**, user index 0 |
| 2.721 | S | short ack |
| 2.814 | S | reply: `B0 10` + 16 bytes `SYSTEM'` and what follows it |
| 2.950 | C | short ack |
| 3.816 | C | request 170 (0x78) again, same name, file number 1 |
| 3.878 | S | short ack |
| 16.160 | S | reply `A2 00C5` (not decoded here) |
| 17.125 | C | short ack |
| 43.266 | C | `92 0003 92 0006`, no parameters |
| 43.328 | S | short ack and reply |
| 43.469 | C | short ack, then letter `0782 0046 0002 8000 0000` (not decoded) |
| 43.609 | S | `07C0 0002 0046 0000` (not decoded) |

**`00A4` is MON 244**: the File-User puts the MON number in the request's first parameter, and
the 244 in the request comes from cell `034746` = `000244` (7.3). The request just before it is
**170 (`0x78`)** with the file name, and the request just after it is 214 for the user name -
the order `034540` sends them in. The 244 index (0) and the 214 index (0) both come from the same
word of the 170 reply (`B-65`).

### 7.7 What is NOT proven (GUESS until checked)

- **GUESS, NOT VALIDATED:** that D102 runs this same File-User. The code read is L-VSX-500 /
  `COS-FAU-VSX-E03`; the File-User version on D102 was not checked. The request order on the
  wire matches `034540` exactly.
- **Not resolved:** what MON 170 is. `MON-CALL-INDEX.md` lists 170B as UserDef0 with worker
  `113321`, its folder says there is no handler. The File-User sends 170 as the "file entry for a
  name" request; RetroIO's `FaSpecialFunction` calls `0x0078` NextFileEntry.
- **Not followed:** which programs or commands call MON 327B with function 9, and the meaning of
  the flag word tested at `034711` (whether FILE-STATISTICS and LIST-FILES both set it).
- **Not followed:** the layout of the 170 reply in `B-124`, so which object-entry field gives the
  directory and user index (`B-65`, bits from `SHA 4 / SHA ZIN SHR 14`) is not named.
- **LIST-DIRECTORIES-ENTERED** (`141527`) and **COPY-FILE** (`126312`) have no FILUS call site
  between their entry and the next command entry; the routines they call were not followed.
- A user program (ND-100 `MON 244`, or ND-500 through the monitor at `123115`) can still read any
  byte of what it gets back. No such program was found in the carve, and no program outside it
  was looked at.

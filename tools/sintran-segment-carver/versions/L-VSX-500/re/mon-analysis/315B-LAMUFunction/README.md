# MON 315B (octal) - LAMUFunction, worker MLAMU

Performs the LAMU functions (logically addressed memory units). This page has the entry, the parameter checks and the
dispatch, the create function 12B with the connect it makes, how the pages get into the page table, and why one value of Para4 can
stop the calling program with a PERMIT VIOLATION.
All values octal. SINTRAN III VSX/500 **L07**.

Marks: [V] read in the bytes or measured, [V source] read in the NPL source, [I] inferred, [OPEN] not known. "Seen" means
measured on SINTRAN III L on the nd100x emulator.

- Listing: [`315B-LAMUFunction.ASM`](315B-LAMUFunction.ASM)
- Model: [`315B-LAMUFunction.pseudo.c`](315B-LAMUFunction.pseudo.c)

## Where the code is (byte-proven)

| Role | Segment | Address | Byte offset | Value |
|------|---------|---------|-------------|-------|
| GOTAB[315B] | `026-S3IMPIT` | `071550B` | | `072114B` = MFELL |
| MCTAB[315B] | `044-S3IDPIT` | `006135B` | 2234 | `064224B` |
| MLAMU | `025-S3IRPIT` (load 032000B) | `064224B-064443B` | 26920 | `144037B` (`SWAP SB DX`) |

`GETSY` (030-S3SM5) and `MLAMU` have the same value in the symbol lists;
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

## Function 12B (create temporary system LAMU), body 065554B-065601B [V]

Read from `segments-ref/025-S3IRPIT/025-S3IRPIT.asm`.

```
065554  B+37 := B+23 (Para4) ; B+23 := 0
065557  call RCRS 065331      ; the create routine; function 11B (065324) enters it after its own check
065560  call 066065           ; GLAPP, see below
065561  LDATX 2 ; BSET ONE 0 DA ; STATX 2      ; bit 0 of word 2 of the entry at X set
065564  swap B+23 and B+37    ; B+23 := the given Para4, B+37 := what RCRS left in B+23
065570  B+22 := 0 ; call 064537 (inside the body of function 3, connect, 064532)
065572  A = 0: B+23 := B+37 ; -> 064334 (ok exit, skip, A := 0)
        else:  B+40 := A ; call 065044 (inside function 2, delete) ; A := B+40 ; -> 064332 (error exit)
```

Seen, with Func 12B and Para2 0 (programs run in the background as user SYSTEM):

| Para3 (pages) | Para4 in | Return | Para2, Para3, Para4 after |
|---|---|---|---|
| 6 | 272B | skip, A 0 | 177774B, 6, 500B |
| 1 | 200B | skip, A 0, D T X as loaded | 177774B, 1, 577B |
| 1 | 272B | skip, A 0, D T X as loaded | 177774B, 1, 577B |
| 1 | 100B | skip, A 0, D T X as loaded | the program is stopped at once: `ERROR 31 AT     13; PERMIT VIOLATION` (see below) |

Para2 comes back as the LAMU number (177774B = -4) and Para4 as the first physical page. Para3 is not written.

RCRS 065331B, the parts read:
- Para2 (B+21) 0: B+21 := -2, then a loop (065347-065360): 066065 is called for each number, B+21 counted down,
  until it finds a free entry; so Para2 comes back as the LAMU number.
- First check (065333-065342): Para3 (B+22) must be above 0 and below 200B (the word at 065476), else error 277B
  (the word at 065477). Para3 0 giving 277B was seen; 200B and above was read, not measured.
- MON 61 parameter list: A at the call holds 065243B, a list of six addresses 065235B-065242B (the six cells);
  D 2000B. Cell 065235 := 5 (FuncCode, 065374), cell 065236 := Para3 (the pages, 065376). Then
  - Para4 (B+23) 0, as function 12B gives it (065400-065406): cell 065237 := 100B, cell 065240 := 177777B;
  - Para4 177777B (065407-065425): the word at X+60B of the entry the word 074 points at, if not -1 (not read
    further);
  - any other Para4 (065427-065431): cell 065237 := Para4, cell 065240 := Para4 + Para3.
  MON 61 at 065436 (FIXC5 = 076540B in this segment, MON-CALL-INDEX.md); its P+1 return (065437) is the error path
  (065456-065472: error 12B/26B/25B words chosen by T = 3 and Para4, not followed further); the skip return
  (065440) calls ALTOF and stores A in B+23 and T in B+34, then the entry: word 0 B+23, word 1 B+22 (Para3, the
  pages), word 2 the constant 140000B, word 3 B+34. In a trace, MON 61 gave A = 577B and T = 11B, and 577B came back as Para4.
- 066065 (GLAPP) / 066066 (GAPP): the LAMU table entry of the number in B+21 (GLAPP) or A (GAPP): a negative number
  (system LAMU) n gives (-n-1) * 4 + the word 004377, a positive n gives n * 3 + the word 004245 (constants at
  066160-066163); X := the entry, A := its word 0 (the load at 066077 goes through the word 004244). Word 0 = 0
  means the entry is free. So the count-down loop takes the first number from -2 down whose entry is free (on the system
  measured -2 and -3 were in use, and -4 was taken). After the loop 066102 (CHLID: the number is in the table's range, else error 271B,
  word 066165) and GLAPP again: an entry in use is error 272B (word at 065505).
- Write-back 064367-064404 for functions 1, 11B, 12B: Para2 := B+21, Para4 := B+23 (through the local copies of the
  parameter addresses at 064220 and 064222); Para3 is not written.

## MON 61 function 5: which physical pages it gives (S3IRPIT 100652) [V]

The path: FIXC5 076540 checks the function code (,B 20) and then goes on through 076603 to 077557. At 077575 `RADD SA DP` adds the
function number (,B 26) to P, so function 5 lands on 077603, `JMP I` 077660 = **100652**.

The parameters are the four cells RCRS fills: ,B 21 the pages (Para3), ,B 22 the lowest page (100B for function 12B), ,B 23 the
highest (177777B).

- Pages 0 gives error 3. If lowest + pages - 1 is above the highest, error 3. There is a call at 101034 that was not read.
- 100670-100701: it finds a free two-word slot in a table (word 0 = 0). With none free, error 2. The slot goes to ,B 40.
- A lowest page of 0 is treated as 1. The top is min(highest, the word the pointer at 101040 names, 004162) [I: the last physical page of memory]. If the run does not fit below the top, error 1.
- 100740-101002: first fit. It walks physical pages from the lowest page upward, 4 words per page in a table read with LDATX (T from the pointer at 101042). A page is in use when word 2 AND 76B is not 0. It counts free pages in a row and starts again after each page in use. When the count reaches the number of pages asked for, it records the run in the slot (101015-101024) and returns the **first page of the run** in A (,B 12 := ,B 32), with a skip return. Running past the top gives A = 0 [I: an error of 0, not checked].

## The connect routine RCOL 064537B-064647B [V]

Function 12B calls it with B+21 the LAMU number, B+22 0, B+23 the given Para4 (the logical page).

```
064537  B+42 := L ; call CHLID 066102 ; call GLAPP 066065
064543  entry free (A = 0): error 300B (word 064655)                     ; no such LAMU
064546  MAIL: B+30 := entry word 1 (pages) + B+23 - 1                    ; the last logical page
064552  B+30 >= 300B, or B+23 < 100B: error 301B (word 064656)           ; logical pages 100B-277B only
064563  call SACLE 066126: B+22 0 -> the calling program; B+25 := the
        base of that RT program's access table (from the RT description:
        (RT address - word 004020) / 26B, times the word 004250, times 2,
        plus the word 004246; a remainder gives error 274B, word 066173;
        B+22 0 takes the RT address from the word 004007)
064564  B+26 := 0 ; B+31 := 177777B
064567  loop B+26 = 0 .. (word 004250) - 1:
          GLCAC 066056: X := entry B+26 of the access table (2 words), A := word 0 (LAMU), D := word 1 (page)
          A = B+21 (this LAMU already connected): A := 0, return           (064646)
          A = 0 (free slot): B+31 := B+26 if it is still 177777B
          else GAPP for that LAMU: if its pages overlap B+23..B+30: error 302B (word 064663)
064632  B+31 = 177777B (no free slot): error 275B (word 064665)
064636  GAAC 066057 with B+31: word 0 := B+21 (LAMU), word 1 := B+23 (logical page) ; A := 0 ; return
```

So connecting writes one two-word entry {LAMU number, first logical page} into the calling RT program's access
table. RCOL itself does not touch a page table.

## Who fills the page table: SLAMU

NPL source `SINTRAN/NPL-SOURCE/NPL/IP-P2-SEGADM.NPL` 035072B-035231B; the L07 code is in
`segments-ref/066-S3IIPIT/066-S3IIPIT.asm`, 035072-035231, and word for word the same in `065-S3SIPIT` (SYMBOL-2-LIST
`SLAMU=035103`; the resident code at 035103 is something else, IOX code).

SLAMU is called at the end of setting up a program's segments (034307B,
after `RTREF=:SEGPROG`), CLAMU when the segments are cleared (036105B, 036245B), 1CLAM "started from MON LAMU".
For the program SEGPROG (RT number (SEGPROG - RTSTART) / 5RTSIZE; skipped when LAMIH says LAMU inhibited) it walks
the GNLPRT access entries at LAMACT + number * GNLPRT * ALMSZ (bank LAMBANK); for each with a LAMU number it takes the
LAMU's entry (positive: LAMDT + n * LDTSZ; negative: SYLDT with SDTSZ, written `A- *SDTSZ+SYLDT`; the L07 GAPP gives (-n-1) * 4 + the word 004377)
and writes one page-table double word {protection, physical page} per page [V source]. CLAMU writes 0 there instead (only if LAPRF says
the previous program set them).

The entry's fields, from SYMBOL-1-LIST: LMPP = 0, LMNP = 10B, LMPR = 20B. These are the displacement codes of LDATX/LDXTX (bits 3-5
hold the displacement), so **word 0 = first physical page, word 1 = pages, word 2 = protection**. That matches what RCRS writes [V].

The index, from the L07 code [V]:

1. 035151-035152: `LDT I 64; LDDTX`, so A = the LAMU number and D = the first logical page (Para4) from the access slot.
2. 035164-035171: X = the LAMU entry; `LDATX 1` gives A = LMNP (pages); then L := D, L := L+A, L := L-1, L := L+L. So **L = 2 * (Para4 + pages - 1)**.
3. 035172-035200: `LDATX` gives A = LMPP; `LDXTX 2` gives X = LMPR; T := X; **X := D; X := X+X**; D := A; A := T. So **X = 2 * Para4**. The NPL text `X:=D+X` is assembled as X := D followed by X := X+X. It is not D + protection.
4. 035212-035217: while X <= L, it does `STD I ,X -122` and then D+1 and X+2. The pointer at 035072 holds **174000B** (PTBG0). So the double word goes to **174000B + 2 * logical page**.

In extended mode each page table takes 200B shadow words, 64 pages of 2 words each (ND-06.014.2A section 2.3.4, figure 2.11) [V manual].
With the base at 174000B (16 tables; the manual's figure shows only 4 tables, from 177000B), table n starts at 174000B + n*200B [I]. So
**logical page p is page p MOD 100B of page table p / 100B**:

| Para4 | Shadow word | Page table, page |
|---|---|---|
| 100B | 174200B | table 1, page 0 (addresses 000000-001777) |
| 200B | 174400B | table 2, page 0 |
| 272B | 174564B | table 2, page 72B |

So the pages are entered every time the program's segments are set up, not by the connect itself. In 025-S3IRPIT the only
pointer to these routines is a pointer to 1CLAM (035077) at 064767, and no JPL to it was found; no pointer to SLAMU is in the 315B code [V for the
search].

## Why Para4 100B can stop the program with ERROR 31, PERMIT VIOLATION

- Function 12B has no user, ring or RT-bit check of its own; its errors are 277B (pages), 271B/272B (number), 300B-302B and 275B
  (connect), and 12B/26B/25B (MON 61). None of them is 31 [V].
- The protection RCRS writes is 140000B, and function 12B sets bit 0: **140001B**. Bits 15/14/13 are WPM/RPM/FPM, write, read and
  fetch permitted (ND-06.014.2A, page-table entry). So the LAMU page may be read and written but **not fetched from**, ring 0 [V].
- Logical page 100B is page 0 of page table 1. A program that runs through page table 1 with its code in page 0 gets its own code page
  replaced by the LAMU page, and its next instruction fetch faults [I]. In the case seen the call stood at 000011-000012 and the
  fault came at P = 13, the return address, which is inside page 0.
- With 200B and 272B the entries go into page table 2, and the program ran on.
- So Para4 100B is only safe when the caller's code is not in page 0 of page table 1. The outcome depends on where the caller's code lies, not on
  who the caller is [I].

## What is not known

- The bodies of the other functions (064444B ... 065610B), and 065044.
- Which success path each body takes back to 064334B, and the result write-back at 064340B-064410B.
- What sets the program's segments up again after 315B, before the program goes on, and that the program seen ran on page table 1
  (the PCR was not read).
- Whether ALTOF keeps A was not read.
- Which LAMUs -2 and -3 are.

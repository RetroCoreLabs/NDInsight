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
- First check (065333-065342): Para3 (B+22) must be above 0 and below 200B (the word at 065476), else error 277B
  (the word at 065477). Para3 0 giving 277B is what lane 2 measured (MPAR); 200B and above was read, not measured.
- MON 61 parameter list: A at the call holds 065243B, a list of six addresses 065235B-065242B (the six cells);
  D 2000B. Cell 065235 := 5 (FuncCode, 065374), cell 065236 := Para3 (the pages, 065376). Then
  [corrected 2026-12-13, round 26: the earlier text here gave the wrong branch]:
  - Para4 (B+23) 0, as function 12B gives it (065400-065406): cell 065237 := 100B, cell 065240 := 177777B;
  - Para4 177777B (065407-065425): the word at X+60B of the entry the word 074 points at, if not -1 (not read
    further);
  - any other Para4 (065427-065431): cell 065237 := Para4, cell 065240 := Para4 + Para3.
  MON 61 at 065436 (FIXC5 = 076540B in this segment, MON-CALL-INDEX.md); its P+1 return (065437) is the error path
  (065456-065472: error 12B/26B/25B words chosen by T = 3 and Para4, not followed further); the skip return
  (065440) calls ALTOF and stores A in B+23 and T in B+34, then the entry: word 0 B+23, word 1 B+22 (Para3, the
  pages), word 2 the constant 140000B, word 3 B+34. Whether ALTOF keeps A was not read, so that B+23 (500B
  measured) is MON 61's answer is a reading, not proven. What MON 61 function 5 does with 100B and 177777B: not
  read (its function table at 077557B was not followed).
- 066065 (GLAPP) / 066066 (GAPP): the LAMU table entry of the number in B+21 (GLAPP) or A (GAPP): a negative number
  (system LAMU) n gives (-n-1) * 4 + the word 004377, a positive n gives n * 3 + the word 004245 (constants at
  066160-066163); X := the entry, A := its word 0 (the load at 066077 goes through the word 004244). Word 0 = 0
  means the entry is free. So the count-down loop takes the first number from -2 down whose entry is free (lane 2:
  -2 and -3 in use, -4 taken). After the loop 066102 (CHLID: the number is in the table's range, else error 271B,
  word 066165) and GLAPP again: an entry in use is error 272B (word at 065505).
- Write-back 064367-064404 for functions 1, 11B, 12B: Para2 := B+21, Para4 := B+23 (through the local copies of the
  parameter addresses at 064220 and 064222); Para3 is not written.

## The connect routine RCOL 064537B-064647B [byte, read 2026-12-13, round 26]

Function 12B calls it with B+21 the LAMU number, B+22 0, B+23 the given Para4 (the logical page, 272B).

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

## Who fills the page table: SLAMU (NPL source, IP-P2-SEGADM.NPL 035072B-035231B)

From the NPL source (NDInsight `SINTRAN/NPL-SOURCE/NPL/IP-P2-SEGADM.NPL`; the addresses are the source's, not
checked against the L07 carve here). SLAMU is called at the end of setting up a program's segments (034307B,
after `RTREF=:SEGPROG`), CLAMU when the segments are cleared (036105B, 036245B), 1CLAM "started from MON LAMU".
For the program SEGPROG (RT number (SEGPROG - RTSTART) / 5RTSIZE; skipped when LAMIH says LAMU inhibited) it walks
the GNLPRT access entries at LAMACT + number * GNLPRT * ALMSZ (bank LAMBANK); for each with a LAMU number: the
LAMU's entry (positive: LAMDT + n * LDTSZ; negative: SYLDT with SDTSZ, written `A- *SDTSZ+SYLDT`; the carve's GAPP gives (-n-1) * 4 + the word 004377), LMNP pages, first physical page LMPP,
protection LMPR, and for logical pages D (the connect's first logical page) to D + LMNP - 1 writes the page table
double word {LMPR, LMPP + i} into PTBG0 (174000B, the page tables seen as one array, so a logical page number
indexes across tables: 100B-177B is table 1, 200B-277B table 2). CLAMU writes 0 there instead (only if LAPRF says
the previous program set them).

So the pages are entered every time the program's segments are set up, not by the connect itself; a connect
becomes visible when the program next has its segments set up. Not read: the offsets LMNP / LMPP / LMPR in the
entry (RCRS writes word 0 MON 61's answer, word 1 the pages, word 2 140000B, word 3 B+34; that word 0 is LMPP,
making 500B the first physical page, is a reading, NOT VALIDATED), and whether the path from MON 315B back to the
program sets the segments up again.

Open: 065044, MON 61 function 5 (FIXC5 076540B, function table 077557B), the field offsets above, and which LAMUs
-2 and -3 are on lane 2.

## Prediction: XBU0001R's call, function 12B with Para2 0, Para3 1, Para4 100B (P=027526), boot 21 M2LB (added 2026-12-25)

Built from the reading above. Nothing new was measured.

- [V code] Para3 = 1 passes the range check (above 0, below 200B). Function 12B clears B+23 before RCRS, so MON 61 function 5 gets the cells {5, 1, 100B, 177777B}, whatever Para4 is.
- [I] LAMU number: the first free system LAMU, counting down from -2. On lane 2 MPAR got -4, with -2 and -3 in use. If boot 21 has the same LAMUs in use and nothing created earlier in the boot is left, the answer is Para2 = 177774B (-4). A LAMU left behind by an earlier row moves it to -5 and below.
- [I] Physical page: RCRS stores MON 61's answer in word 0 of the entry and in B+23. Function 12B passes it back as Para4, through the swap at 065564 and B+23 := B+37 at 065572. MPAR (6 pages) got 500B. [OPEN] What MON 61 function 5 gives for 1 page: its function table (077557B) was not read, so the page number cannot be predicted from the code.
- [V code] Para3 is not written back; it stays 1. A = 0, skip return.
- [V code] Table changes:
  1. The system LAMU entry ((-n-1)*4 + the word 004377): word 0 the MON 61 answer, word 1 = 1 (pages), word 2 = 140000B, then bit 0 set by 065561, giving 140001B [I: the X there is the GLAPP entry of the new LAMU, from the 066065 call just before]. Word 3 is the T that ALTOF leaves.
  2. RCOL with logical page 100B: the last page is 100B + 1 - 1 = 100B, which is inside 100B-277B. One access-table entry of the calling RT program gets {LAMU number, 100B}, in the first free slot. If that LAMU is already connected, nothing is written and A = 0.
  3. No page table is written by the call. Per the NPL source of SLAMU, logical page 100B (page table 1, page 0) gets {protection, physical page} the next time the program's segments are set up. NOT VALIDATED: whether the way back from MON 315B does that.
- Errors to expect if the prediction fails: 272B (the entry is in use), 275B (no free access slot), 302B (overlap with an LAMU already connected at page 100B), and 12B/26B/25B from the MON 61 error path.

## MON 61 function 5: which physical pages it gives (S3IRPIT 100652, added 2026-12-25)

[V] The path: FIXC5 076540 checks the function code (,B 20) and then goes on through 076603 to 077557. At 077575 `RADD SA DP` adds the function number (,B 26) to P, so function 5 lands on 077603, `JMP I` 077660 = **100652**.

The parameters are the four cells RCRS fills: ,B 21 the pages (Para3, here 1), ,B 22 the lowest page (100B), ,B 23 the highest (177777B).

- [V] Pages 0 gives error 3. If lowest + pages - 1 is above the highest, error 3. There is a call at 101034 that was not read.
- [V] 100670-100701: it finds a free two-word slot in a table (word 0 = 0). With none free, error 2. The slot goes to ,B 40.
- [V] A lowest page of 0 is treated as 1. The top is min(highest, the word the pointer at 101040 names, 004162) [I: the last physical page of memory]. If the run does not fit below the top, error 1.
- [V] 100740-101002: first fit. It walks physical pages from the lowest page upward, 4 words per page in a table read with LDATX (T from the pointer at 101042). A page is in use when word 2 AND 76B is not 0. It counts free pages in a row and starts again after each page in use. When the count reaches the number of pages asked for, it records the run in the slot (101015-101024) and returns the **first page of the run** in A (,B 12 := ,B 32), with a skip return. Running past the top gives A = 0 [I: an error of 0, not checked].
- So for 1 page it returns **the lowest physical page at or above 100B whose word 2 AND 76B is 0**.
- [I] Lane 2's MPAR asked for 6 pages and got 500B. That is the first run of 6 free pages, so a single free page can sit lower. If MPAR's run is still held, pages 500B-505B are not free. NOT VALIDATED: the memory state in boot 21, so the exact page cannot be given from the code. It will be 500B or lower, unless the pages below 500B are all in use and 500B itself is taken.

## Why M2LB stopped with ERROR 31 PERMIT VIOLATION (boot 21, added 2026-12-25)

- [V] Lane 2's M2LB, a background program run as SYSTEM, printed `<`, then `ERROR 31 AT 13; PERMIT VIOLATION`, and ended. The ERLIS box then said "Permit violation" (15B:37B). The `>` that the probe prints after the call never came.
- [V code, from the 315B reading above] Function 12B has no user, ring or RT-bit check. The checks it does make give their own codes: 277B (pages), 271B/272B (number), 300B-302B and 275B (connect), and 12B/26B/25B (MON 61). None of them is 31.
- [V, ND-100 Reference Manual ND-06.014.2A, page-table entry] Bits 15/14/13 are WPM/RPM/FPM (write/read/fetch permitted).
- [I] So the stop is a **hardware permit fault, not a test in 315B**:
  - RCRS writes 140000B into word 2 of the new LAMU entry. That word is taken here to be the protection that SLAMU writes into the page table: WPM and RPM set, **FPM clear**, ring 0.
  - The call connects the LAMU at logical page 100B. SLAMU enters logical pages 100B-177B into page table 1. So page 100B is page 0 of page table 1.
  - The probe's code lies in logical page 0 (P 0-171B). If the background program runs on page table 1, its page 0 is replaced by the LAMU page.
  - The next instruction fetch, at P = 13 (just after the MON 315 at 11 and its return), has no fetch permit, and so ERROR 31 follows.
- NOT VALIDATED:
  - that this program runs on page table 1;
  - that word 2 is the protection SLAMU uses (the offset LMPR was not read);
  - that the pages are entered before the program goes on.
  
  A lane-2 check: run the same call with Para4 = 200B (page table 2) or 272B, as MPAR did, which came back normally.
- What this means for XBU0001R [I]: Para4 100B is only safe when the caller's code is not on logical page 100B (its page table 1, page 0). So the outcome depends on where the caller runs, not on who it is.

### SLAMU's fields and the protection (added 2026-12-25, after MON lane high's trace)

- [V] Boot 21 trace (MON lane high, `b21-emulator.err` 63715-63718): 315B took the skip with A = 0. MON 61 gave A = 577B, which is RCRS's physical page, and T = 11B. Right after that came ERROR 31 at P = 13, the return address.
- [V] SYMBOL-1-LIST: LMPP = 0, LMNP = 10B, LMPR = 20B. These are the displacement codes of LDATX/LDXTX (bits 3-5 hold the displacement), so the fields are **word 0 = first physical page, word 1 = pages, word 2 = protection**. That matches RCRS's words exactly. The protection is the 140000B that RCRS writes, with bit 0 then set by function 12B (065561): **140001B**.
- [V] ND-100 manual: bits 15/14/13 = WPM/RPM/FPM. So 140001B gives write and read, **no fetch**, and ring 0 (bits 9-10). As SLAMU writes it, it is the high word of the page-table double word, with the physical page as the low word.
- [V NPL source] SLAMU writes `AD=:PTBG0(X)` in steps of 2 from X = D + X up to L. That is, from the access slot's first logical page D, one double word per page. The way the index is formed (`X:=D+X` just after X held the protection word) is not clear from the source. **Which page-table slot logical page 100B lands on is [OPEN].** The earlier reading "100B-177B is table 1" was from the source comment on PTBG0, not proven.
- [V] In 025-S3IRPIT the only pointer to these routines is a pointer to 1CLAM (035077) at 064767. The NPL comment calls 1CLAM "started from MON LAMU", and it runs with K = 1, which clears pages. No JPL to that pointer was found. No pointer to SLAMU (035103) is in the 315B code. So **315B itself does not set the pages** [V for the pointer search]. SLAMU runs when a program's segments are set up (034307).
- [I] The fault at the return address fits these facts: the program's segments are set up again on the way back (SLAMU runs), the new LAMU page with no fetch permit is entered over the page the program executes from, and the next fetch faults. NOT VALIDATED: what sets the segments up again after 315B, and the slot index.
- A lane-2 test that separates the cases: the same call with Para4 = 200B, then 272B (MPAR's value, which came back). If 200B also faults, logical page numbers do not map as the source comment says.

## Lane 2, 2026-12-25: function 12B with Para4 100B, 200B and 272B (MON lane high)

Measured on the reference machine (MON lane low's boots 21 and 23, base8 pack, as SYSTEM, background programs; nd-lang
probes M2LB, M2LC and M2LD in new-planc tools/image/nd100-probes; emulator trace in WSL ~/mlow-keep/b21-emulator.err
lines 63715-63718 and b23-emulator.err). All three calls: Func 12B, Para2 0, Para3 1, MON at P=000012.

| Probe | Para4 in | MON 61 | 315B return | After the call |
|---|---|---|---|---|
| M2LB | 100B | skip, A 000577 | skip, A 0, D T X as loaded | `ERROR 31 AT     13; PERMIT VIOLATION`, program ended |
| M2LC | 200B | skip, A 000577 | skip, A 0, D T X as loaded | ran on: Para2 177774B, Para3 1, Para4 000577 |
| M2LD | 272B | skip, A 000577 | skip, A 0, D T X as loaded | the same as M2LC |

- [V] The call itself never refuses here: the 315B return is the skip with A 0 for all three values.
- [V] Para2 comes back as 177774B (the system LAMU number, -4) and Para4 as the first physical page MON 61 gave
  (577B), as MPAR showed with 500B. Para3 is not written.
- [V] Only Para4 100B ends with ERROR 31, at 13, the call's return address. So the fault depends on where logical page
  100B lands, not on the caller. This fits the reading above (the new page, no fetch permit, put over the page the
  program runs from); which page-table slot 100B names is still not read.

## Q97: how Para4 picks the page-table entry, and why only 100B faults (lane 7, 2026-12-25)

SLAMU's L07 code is in `segments-ref/066-S3IIPIT/066-S3IIPIT.asm`, 035072-035231. It is word for word the same in `065-S3SIPIT`. The address 035103 matches SYMBOL-2-LIST (SLAMU=035103) and the NPL source. The resident code at 035103 is something else (IOX code).

1. [V code, read above] Function 12B hands the given Para4 to the connect (RCOL). It is stored as the access slot's first logical page. MON 61 does not see it.
2. [V L07] 035151-035152: `LDT I 64; LDDTX`, so A = the LAMU number and D = the first logical page (Para4) from the access slot.
3. [V L07] 035164-035171: X = the LAMU entry; `LDATX 1` gives A = LMNP (pages); then L := D, L := L+A, L := L-1, L := L+L. So **L = 2 * (Para4 + pages - 1)**.
4. [V L07] 035172-035200: `LDATX` gives A = LMPP (first physical page); `LDXTX 2` gives X = LMPR (protection); T := X; **X := D; X := X+X**; D := A; A := T. So **X = 2 * Para4**. The NPL text `X:=D+X` is assembled as X := D followed by X := X+X. It is not D + protection.
5. [V L07] 035212-035217: while X <= L, it does `STD I ,X -122` and then D+1 and X+2. The pointer at 035072 holds **174000B** (PTBG0). So the double word {protection, physical page} goes to **174000B + 2 * logical page**, one entry per page.
6. [V manual ND-06.014.2A section 2.3.4, figure 2.11] In extended mode each page table takes 200B shadow words (64 pages of 2 words each). [I] With the base at 174000B (16 tables; the manual's table shows only 4 tables, from 177000B), table n starts at 174000B + n*200B. So **logical page p is page p MOD 100B of page table p / 100B**:

| Para4 | Shadow word | Page table, page | Boot 21/23 result |
|---|---|---|---|
| 100B | 174200B | table 1, page 0 (addresses 000000-001777) | ERROR 31 at 13 |
| 200B | 174400B | table 2, page 0 | ran on |
| 272B | 174564B | table 2, page 72B | ran on |

7. [V lane 2] The fault is at P = 13, which is inside page 0. The protection written is 140001B: read and write, no fetch.
8. [I] M2LB runs its code through **page table 1**, so with Para4 = 100B its own code page 0 gets the LAMU page with no fetch permit, and the next instruction fetch faults. With 200B and 272B the entries go into table 2, which the program does not fetch from. That is why they run on. NOT VALIDATED: the program's page-table number (the PCR), because the boot 21 trace has no PCR or page-table lines. Also not validated: that the segments are set up again (SLAMU runs) between the 315B return and the fetch at 13.
9. A check that would settle step 8: on lane 2, read the PCR level of M2LB (or the shadow word 174200B) just after the 315B return.

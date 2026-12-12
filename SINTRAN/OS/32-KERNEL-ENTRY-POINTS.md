# SINTRAN III kernel entry points and routines - addresses in K05, L07 and M06

This page lists where the SINTRAN III kernel is entered and where its main routines and data
roots are, with the address of each in the three carved versions K05, L07 and M06.

All numbers are **octal** (base 8) unless written otherwise. All addresses are **logical word
addresses inside the page table named in the "PIT" column**. The same logical address means
different things in different page tables: in L07, 032000 is `MONEN` in MPIT but word 2 of the
`PCCS` table in the resident image.

---

## 1. Where every fact on this page comes from

| Kind of fact | Source |
|--------------|--------|
| Address in K05 / L07 / M06 | The symbol tables `SYMBOL-1-LIST.SYMB.TXT` and `SYMBOL-2-LIST.SYMB.TXT` in [../NPL-SOURCE/SYMBOLS/K05/](../NPL-SOURCE/SYMBOLS/K05/), [L07/](../NPL-SOURCE/SYMBOLS/L07/), [M06/](../NPL-SOURCE/SYMBOLS/M06/). Symbols are cut to 5 characters (`STUPR`, `PAGEF`, `SINCH`). Where a name is in both lists, both give the same value. |
| What a routine does | The comment in the NPL source, quoted, with file and line. Where there is no comment, the cell says so. |
| Level and page table (PIT) | [../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md) (read from the carved `PCCS` table), and the spot-checks in section 2. |
| Source file and line | [../NPL-SOURCE/NPL/](../NPL-SOURCE/NPL/). |

**The NPL source is a different revision from K05, L07 and M06.** The six-digit number at the
start of each source line is an address in *that* revision only. For some routines it happens to
equal the L07 address (`PCCS` 031776, `LEV1` 034326, `GOMLEV` 034000, `SEGIN` 036651), for others
it does not (`ENT14` is 072011 in the listing, 072167 in L07; `SINTR` is 042557 in the listing,
042645 in L07). Never use a listing address as a K05, L07 or M06 address.

---

## 2. Spot-checks done against the carved bytes

Words were read from the carved images in
[../../tools/sintran-segment-carver/versions/](../../tools/sintran-segment-carver/versions/)
(big-endian 16-bit words; segment load addresses from each segment's `.meta.json`).

**The start-up register blocks prove the level entries.** `LEV1` (13 blocks, levels 1 to 13) and
`LEV14` (1 block, level 14) are 8-word register blocks that the restart code loads into the
levels with `LRB` (`PH-P2-RESTART.NPL` line 597: `X:="LEV1"; -16=:LEVCN; LRBI`). The ND-100
Reference Manual (ND-06.014, section 3.3.2) gives the block order: "P, X, T, A, D, L, STS, B",
so word 0 of each block is the level's start address. Word 0 of each block, read from the
resident image (`resident/SINTRAN-DATA_commoncode.bin`, `SINTRAN-M-DATA_commoncode.bin`):

| Level | Source (`PH-P2-RESTART.NPL` 691-705) | K05 word 0 | L07 word 0 | M06 word 0 | Same as symbol? |
|-------|-----------|-----------|-----------|-----------|-----------------|
| 1 | `ERRFA` | 000002 | 000215 | 004356 | yes, `ERRFA` in all three |
| 2 | `MONEN` | 026000 | 032000 | 032000 | yes, `MONEN` in all three |
| 3 to 9 | `ERRFA` | 000002 | 000215 | 004356 | yes, `ERRFA` |
| 10 | `WT10` | **027470** | 033542 | 033750 | L07, M06 yes. **K05: symbol `WT10` is 027467, the block holds 027470 (one more)** |
| 11 | `WT11` | **027521** | 032005 | 032005 | L07, M06 yes. **K05: symbol 027520, block 027521** |
| 12 | `WT12` | **027565** | 033616 | 034024 | L07, M06 yes. **K05: symbol 027564, block 027565** |
| 13 | `ID13+4` | 027616 | 033672 | 034101 | yes, `ID13`+4 in all three |
| 14 | `ENT14` (`LEV14`) | 046705 | 072167 | 073003 | yes, `ENT14` in all three |

Why K05 starts levels 10, 11 and 12 one word past the symbol is **not known**; the K revision of
the source is not in the repository.

**Code bytes at the symbol addresses.** The same instruction words are found at each symbol in all
three versions, in the page table named below:

| Symbol | Carved image read | First words (all three versions) |
|--------|-------------------|-----------------------------------|
| `MONEN` | `026-S3IMPIT.bin` (Image of MPIT) | 150402 150401 (ION, IOF) |
| `STUPR` | `026-S3IMPIT.bin` | 045073 / 045075, 140005, 125072 / 125074 |
| `ENT14` | `026-S3IMPIT.bin` | 044xxx 146153 124005 - load, copy to B, `JMP *+5` |
| `RET14`/`YWAIT` | `026-S3IMPIT.bin` | 050xxx 146161 151000 (the `*WAIT` is word 2) |
| `GOMLEV` | K05 `025-S3IRPIT.bin`, L07/M06 `066-S3IIPIT.bin` | 153422 = `IRW` level 2, register P (source: `*IRW MLEVB DP`) |
| `PAGEFAULT`, `SEGIN` | same as `GOMLEV` | identical words in all three |
| `PCCS`, `LEV1`, `LEV14`, `SINTR` | resident image | `SINTR` starts 146105 150405 150105 150005 in all three |

This also confirms the page tables: the monitor-level and level-14 code is in the image of MPIT,
the segment administration code is in the image of RPIT on K05 and of IPIT on L07 and M06.

---

## 3. Start, restart and the per-level start values

| Name (symbol) | What it does | Level | PIT | K05 | L07 | M06 | Source |
|---------------|--------------|-------|-----|-----|-----|-----|--------|
| `SINTR` | "INITIALIZE PAGING SYSTEM AND INTERRUPT SYSTEM" | runs with paging off at first (`*PIOF`), then starts level 0 at `LV0` | resident | 034255 | 042645 | 042530 | `PH-P2-OPPSTART.NPL` 291-292 |
| `PCCS` | "INITIAL VALUES OF PCR REGISTERS FOR ALL INTERRUPT LEVELS" (16 words, level 0 to 15) | data | resident | 030001 | 031776 | 031777 | `PH-P2-RESTART.NPL` 14-15 |
| `LEV1` | Start register blocks of levels 1 to 13 (8 words each; see section 2). No source comment. | data | resident | 032326 | 034326 | 034334 | `PH-P2-RESTART.NPL` 690 |
| `LEV14` (symbol `LEV14`) | Start register block of level 14; word 0 = `ENT14`. After a power fail the restart code puts `ERR14` there (`"ERR14"=:LEV14`, line 519). | data | resident | 032476 | 034476 | 034504 | `PH-P2-RESTART.NPL` 704-705 |
| `PWFAIL` (`PWFAI`) | Power fail: "SAVE REGISTERS ON ALL LEVELS", then "SAVE PCR ON LEVEL 1-13" | not stated | resident | 030734 | 032744 | 032744 | `PH-P2-RESTART.NPL` 353-358 |
| `RESTART` (`RESTA`) | "POWER UP AGAIN"; "CLEAR ALL PITS" | not stated | resident | 031070 | 033073 | 033073 | `PH-P2-RESTART.NPL` 385-386 |
| `SETPTABL` (`SETPT`) | Sets up the page tables; first call: "USE PIT #0 AS NPIT AND PIT #17 AS APIT" | not stated | resident | 031256 | 033272 | 033273 | `PH-P2-RESTART.NPL` 454, 456 |
| `SGMAP` | "LOCAL SUBROUTINE TO MAP A SEGMENT INTO A PIT. ENTRY: A=SEGMENT NUMBER" | not stated | resident | **not in symbol table** | **not in symbol table** | **not in symbol table** | `PH-P2-RESTART.NPL` 412-416 |
| (PCR load loop) | "INITIALIZE PCR ON ALL LEVELS EXCEPT LEVEL 0": `FOR X:=1 TO 17 DO PCCS(X); *TRR PCR` | - | - | - | - | - | `PH-P2-RESTART.NPL` 496-498 |
| `LV0` | Level 0 entry: `"LV0"; *IRW 0 DP; ION` then `LV0: *IOF`. No comment. | 0 | MPIT (PCCS level 0) | **not in symbol table** | **not in symbol table** | **not in symbol table** | `PH-P2-OPPSTART.NPL` 296-297; `PH-P2-RESTART.NPL` 555-556 |
| `PENT0` | Jumped to at the end of the restart code (`GO PENT0`, `PH-P2-RESTART.NPL` 686). Its label and comment are not in the source we have. | not known | not known | 012463 | 011300 | 012176 | label not in source |

The page table of each level (normal PIT, alternative PIT, ring) is in
[LEVELS-AND-PAGE-TABLES.md section 3](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md).
In short: level 3 runs in IPIT on L07/M06 and RPIT on K05, ring 3; level 11 runs in IPIT on
L07/M06 and MPIT on K05; level 4 runs in RPIT; level 5 in XPIT; levels 0, 2, 10, 12, 13, 14 in MPIT.

---

## 4. Level entries (where each level starts)

Levels 1 and 3 to 9 start at `ERRFA` (`LEV1`, section 2): they have no fixed entry and are given a
start address by the code that wakes them (`*IRW <level> DP`, for example `"1INSEGLINK"; *IOF;
IRW SLEVB DP` in `5P-P2-MON60.NPL` 478 for level 3).

| Name | What it does | Level | PIT | K05 | L07 | M06 | Source |
|------|--------------|-------|-----|-----|-----|-----|--------|
| `ERRFA` | Start value of levels 1, 3-9 in `LEV1`. The label and its comment are not in the source we have. Many routines `CALL ERRFATAL` after an impossible case. | 1, 3-9 | not known | 000002 | 000215 | 004356 | used in `PH-P2-RESTART.NPL` 691, 693-699 |
| `MONEN` | Monitor level start. No comment at the label (label not in our source). Comments elsewhere: "THIS ROUTINE WILL RETURN TO MONEN IF NO BACKROUND PROGRAM IS FOUND"; N500C "Returns to MONEN/STUPR" | 2 | MPIT | 026000 | 032000 | 032000 | `MP-P2-1.NPL` 105; `MP-P2-N500.NPL` 356 |
| `WT10` | Level 10 start (`LEV1`). Label not in our source. Also used as: `"WT10"; *IRW LV10B DP % ABORT DRIVER IF ACTIVE` | 10 | MPIT | 027467 | 033542 | 033750 | `PH-P2-RESTART.NPL` 749 |
| `WT11` | Level 11 start (`LEV1`). Label not in our source. | 11 | K05 MPIT, L07/M06 IPIT | 027520 | 032005 | 032005 | `PH-P2-RESTART.NPL` 701 |
| `WT12` | Level 12 start (`LEV1`). Label not in our source. | 12 | MPIT | 027564 | 033616 | 034024 | `PH-P2-RESTART.NPL` 702 |
| `ID13` | Level 13 starts at `ID13+4` (`LEV1`). Label not in our source. | 13 | MPIT | 027612 | 033666 | 034075 | `PH-P2-RESTART.NPL` 703 |
| `SLV10` | "P = LEVEL ACTIVATING POINT" for level 10 | 10 | MPIT | 027440 | 033513 | 033721 | `CC-P2-COMMON.NPL` 267, 279 |
| `SLV11` | Activating point for level 11 (`"SLV11"; *IRW LV11B DP`). No comment. | 11 | as `WT11` | 027440 | 032121 | 032121 | `MP-P2-1.NPL` 367 |
| `SLV12` | Activating point for level 12, set by `STL12` | 12 | MPIT | 027440 | 033513 | 033721 | `CC-P2-COMMON.NPL` 907 |
| `SLV13` | Activating point for level 13, set by `STL13` | 13 | MPIT | 027440 | 033513 | 033721 | `CC-P2-COMMON.NPL` 913 |
| `STL12` | "START LEVEL 12/13 AT ADDRESS IN T-REG. B-REG FROM CALLING LEVEL IS COPIED. RETURN TO CALLER WITH IOF" | caller's | common code | 022247 | 021662 | 023342 | `CC-P2-COMMON.NPL` 902-907 |
| `STL13` | as `STL12`, for level 13 | caller's | common code | 022265 | 021700 | 023360 | `CC-P2-COMMON.NPL` 912-913 |
| `ENT14` | Level 14 entry (see section 5) | 14 | MPIT | 046705 | 072167 | 073003 | `MP-P2-2.NPL` 366 |

Note: in K05 the four symbols `SLV10`-`SLV13` have the same value, 027440. In L07 and M06 three of
them share one value and `SLV11` differs. Why is not known.

Level 15 has no entry in `LEV1`/`LEV14`; levels 4 and 5 get `ERRFA` there. Their working entry
points are not covered by this page.

---

## 5. Level 14: internal interrupts and monitor calls

| Name | What it does | Level | PIT | K05 | L07 | M06 | Source |
|------|--------------|-------|-----|-----|-----|-----|--------|
| `ENT14` | "INITIAL ENTRY POINT": `"B14"=:B; GO BEG14` | 14 | MPIT | 046705 | 072167 | 073003 | `MP-P2-2.NPL` 366 |
| `RET14` / `YWAIT` | Same address (two labels on one line). `T:=1000=:D; *WAIT; COPY SA DA` - "IF T-REG IS UNCHANGED AFTER INTERUPT THEN NOT MONCALL". Every handler leaves level 14 by `GO RET14`. | 14 | MPIT | 046710 | 072172 | 073006 | `MP-P2-2.NPL` 367-368 |
| `BEG14` | "READ INTERNAL INNTERUPT CODE" (`*TRA IIC`); then `IF T=D GO NOMONCALL % MONITOR CALL?` | 14 | MPIT | 046714 * | 072176 * | 073012 * | `MP-P2-2.NPL` 369-370 |
| `MONCALL` | `T:=377/\T` "T=MONITOR CALL NUMBER", then `X:=GOTAB(T); *2BANK; JMP ,X` "MONITOR CALL NUMBER IN T" | 14 | MPIT | not in symbol table | not in symbol table | not in symbol table | `MP-P2-2.NPL` 372, 378, 387 |
| `GOTAB` | 256-word table of monitor call handler addresses (`INTEGER ARRAY GOTAB:=(MFELL,M1,M2,...`) | data | MPIT | not in symbol table | not in symbol table (see note) | not in symbol table | `MP-P2-2.NPL` 184 |
| `MCTAB` | In the symbol tables. No comment in our source; the name does not occur in it. | not known | not known | 005545 | 005620 | 005604 | - |
| `NOMONCALL` | "INTERNAL INTERRUPT MAY BE ANYTHING BUT MONITOR CALL"; dispatches on the interrupt code to `IIC00`-`IIC12` | 14 | MPIT | not in symbol table | not in symbol table | not in symbol table | `MP-P2-2.NPL` 392-393 |
| `IIC03` | "PAGEFAULT": decides the faulting level and goes to `IPAGFAULT` | 14 | MPIT | not in symbol table | not in symbol table | not in symbol table | `MP-P2-2.NPL` 448 |
| `IPAGFAULT` | "PAGEFAULT"; "PNUMB=LOGICAL PAGE CAUSING PAGEFAULT" | 14 | MPIT | not in symbol table | not in symbol table | not in symbol table | `MP-P2-2.NPL` 280-283 |
| `MFELL` | "COMMON ENTRY FOR MONITOR CALLS THAT WILL BE HANDLED ON MONITOR LEVEL (AND APP.LEVEL)"; sets level 2 P to `CALLPROC` "ENTRY POINT ON MONITOR LEVEL" | 14 | MPIT | 046632 | **not in symbol table** | **not in symbol table** | `MP-P2-2.NPL` 340-343 |
| `CALLPROC` (`CALLP`) | "ENTRY POINT ON MONITOR LEVEL" for calls passed on by `MFELL` | 2 | MPIT | 026175 | 032201 | 032310 | `MP-P2-2.NPL` 343 |
| `ACTMON` | Starts monitor level: `*IRW MLEVB DP; MLEV; *MST PID; MST PIE; GO RET14` | 14 | MPIT | not in symbol table | not in symbol table | not in symbol table | `MP-P2-2.NPL` 344-346 |
| `TDTLEV` | "TEST FOR ERROR ON DIRECT TASK LEVEL (6 TO 9)" | 14 | MPIT | not in symbol table | not in symbol table | not in symbol table | `MP-P2-2.NPL` 524-526 |
| `ERR14` | Error entry: `"B14"=:B; IBITNO; T:=PERR; CALL 9ERR(#40); GO RET14`. No comment. Put into `LEV14` after a power fail. | 14 | MPIT | 047445 | 072775 | 073642 | `MP-P2-2.NPL` 536 |
| `EFJOB` | "ENTRY FROM BEX-DRIVER LEVEL 13" | 14 | MPIT | 047454 | 073004 | 073651 | `MP-P2-2.NPL` 541-544 |

\* `BEG14` is not in any symbol table. The address is worked out from the carved bytes: the word
at `ENT14`+2 is 124005, `JMP *+5`, so `BEG14` = `ENT14`+7. Read in all three versions.

`GOTAB` note: [23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md](23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md)
section 5 reads `GOTAB` from the carved L07 bytes at 071233. That is not a symbol-table value and
was not re-checked for this page.

---

## 6. Monitor level (level 2): the scheduler

| Name | What it does | Level | PIT | K05 | L07 | M06 | Source |
|------|--------------|-------|-----|-----|-----|-----|--------|
| `STUPR` | "START HIGHEST PRIORITY READY PROGRAM." Label not in our source; the comment is at a place that starts it: `"STUPR"` then `CALL GOMLEV` | 2 | MPIT | 026034 | 032034 | 032042 | `IP-P2-SEGADM.NPL` 1133 |
| `RWAIT` | `"RWAIT"; *IRW MLEVB DP % RESTART NEXT PROGR IN EX-QUEUE`. Label not in our source. | 2 | MPIT | 026043 | 032043 | 032051 | `CC-P2-N500.NPL` 341 |
| `GOMLEV` (`GOMLE`) | "RETURN TO MONITOR LEVEL. A - ROUTINE ADDRESS." Sets level 2 P, starts level 2, then `*WAIT` "STOP SEGADM LEVEL" | 3 (ring 3) | K05 RPIT, L07/M06 IPIT | 114000 | 034000 | 034000 | `IP-P2-SEGADM.NPL` 37-45 |
| `CALLMLEV` (`CALLM`) | "INTERFACE FOR CALLING ROUTINES ON MONITOR LEVEL. FOLLOWING CALL - ROUTINE ADDRESS. CALL CALLMLEV(ROUTINE)" | 3 (ring 3) | K05 RPIT, L07/M06 IPIT | 114006 | 034007 | 034007 | `IP-P2-SEGADM.NPL` 37-48 |

---

## 7. Segment administration and page faults (level 3, ring 3)

The ring 3 code starts at `SRNG3` ("START OF RING 3 CODE", `IP-P2-SEGADM.NPL` 33) and ends at
`EERG3`. The restart code maps it: "MAP PIT HANDLING ROUTINES ON RING 3 IN IPIT"
(`PH-P2-RESTART.NPL` 486).

| Name | What it does | Level | PIT | K05 | L07 | M06 | Source |
|------|--------------|-------|-----|-----|-----|-----|--------|
| `SRNG3` | "START OF RING 3 CODE" | - | K05 RPIT, L07/M06 IPIT | 114000 | 034000 | 034000 | `IP-P2-SEGADM.NPL` 33 |
| `EERG3` | End of ring 3 code (used with `SRNG3` in the restart code). No comment. | - | same | 123777 | 043777 | 043777 | `PH-P2-RESTART.NPL` 489 |
| `SEGADM` (`SEGAD`) | "SUBROUTINE TO CHECK IF SEGMENTS ARE OK, CALLED FROM STUPR. RETURN IF SEGMENTS OK, ELSE TO SEGIN. ENTRY: MLEV.X = RTREF" | 3 | K05 RPIT, L07/M06 IPIT | 114022 | 034024 | 034024 | `IP-P2-SEGADM.NPL` 63-71 |
| `SEGCHECK` (`SEGCH`) | Called by `SEGADM`: "CHECK WHETHER THE SEGMENTS ARE OK OR IF THEY MUST BE FETCHED BY SEGIN." | 3 | same | 115671 | 035677 | 035677 | `IP-P2-SEGADM.NPL` 80-81, 689 |
| `INSEGLINK` (`INSEG`) | "INSERTION AND REMOVAL OF SEGMENTS TO/FROM THE SEGMENT LIST. (THE SEGMENT LIST IS A CIRCULAR DOUBLE LIST.)" | 3 | same | 114461 | 034467 | 034467 | `IP-P2-SEGADM.NPL` 243-250 |
| `PAGE2FAULT` (`PAGE2`) | "PAGEFAULT ON INBT/OUTBT LEVEL" (level 4) | 3 | same | 114543 | 034551 | 034551 | `IP-P2-SEGADM.NPL` 305 |
| `PAGEFAULT` (`PAGEF`) | "PAGEFAULT ON APPLICATION LEVEL" | 3 | same | 114547 | 034555 | 034555 | `IP-P2-SEGADM.NPL` 312 |
| `LIMCHECK` (`LIMCH`) | "CHECK WHETHER PNUMB IS WITHIN SEGMENT X OR NOT." | 3 | same | 114743 | 034751 | 034751 | `IP-P2-SEGADM.NPL` 391 |
| `SINCHECK` (`SINCH`) | "CHECK FOR PAGE FAULT IN SINTRAN SEGMENTS." | 3 | same | 115017 | 035025 | 035025 | `IP-P2-SEGADM.NPL` 417 |
| `SEGIN` | "SUBROUTINE TO GET A NEW SEGMENT INTO CORE. B=SEGMENT ELEMENT; NO RETURN" | 3 | same | 116643 | 036651 | 036651 | `IP-P2-SEGADM.NPL` 1024-1032 |
| `SGMAP` | see section 3 (restart code, not ring 3) | - | resident | not in symbol table | not in symbol table | not in symbol table | `PH-P2-RESTART.NPL` 416 |

---

## 8. Main kernel data roots

These symbols have the **same value in K05, L07 and M06**. They lie in the DPIT data area (the
image of DPIT, `044-S3IDPIT`, loads at 004000 in all three). The source reads their contents, so
each is the address of a one-word variable. None of them has a declaration or comment in our
source (the 004000 area is not in it); the "what" column only quotes lines that use them.

| Name (symbol) | Address (all three) | How the source uses it |
|---------------|---------------------|------------------------|
| `RTREF` | 004007 | the program in hand: `IF X=RTREF THEN % IF SWAPPING PROGRAM IS RUNNING THEN` (`IP-P2-SEGADM.NPL` 1130); `ENTRY: MLEV.X = RTREF` (line 66) |
| `BTIMQ` | 004012 | no use with a comment found. [02-QUEUE-STRUCTURES-DETAILED.md](02-QUEUE-STRUCTURES-DETAILED.md) calls it the time queue - NOT CHECKED. |
| `BEXQU` | 004013 | a list is walked from `BEXQU` until `X` comes back to `"BEXQU-2"` (`MP-P2-PERF-SAMP.NPL` 335-336). [02-QUEUE-STRUCTURES-DETAILED.md](02-QUEUE-STRUCTURES-DETAILED.md) calls it the execution queue - NOT CHECKED. |
| `SGMAX` | 004015 | no use found in our source. |
| `RTSTART` (`RTSTA`) | 004020 | first RT description: `IF X>>=RTEND OR X<<RTSTART GO NGOOD` (`5P-P2-MON60.NPL` 916) |
| `SEGTBANK` (`SEGTB`) | 004320 | memory bank of the segment table: `T:=SEGTBANK; *LOGAD@3 LDDTX % A:=LOGADR, D:=SEGLENGTH` (`IP-P2-SEGADM.NPL` 393-394, in `LIMCHECK`) |
| `SEGSTART` (`SEGST`) | 004321 | start of the segment table: `A*5SEGSIZE+SEGSTART` "COMPUTE SEGMENT" ... "TABLE ADDRESSES" (`IP-P2-SEGADM.NPL` 77-78) |
| `CORMBANK` (`CORMB`) | 004322 | memory bank of the core map: `CLPAGE: % REMOVE PAGE FROM PIT. (X=CORE MAP ELEMENT)` then `T:=B=:BRG:=CORMBANK` (`IP-P2-SEGADM.NPL` 588-589) |
| `RTEND` | 004323 | end of the RT descriptions (same line as `RTSTART`) |

In K05 a second `SGMAX` (000037) is in `N500-SYMBOLS.SYMB.TXT`; the kernel lists give 004015.

---

## 9. Things in older documents that this page contradicts

| Document and line | It says | The truth, and where it comes from |
|-------------------|---------|-----------------------------------|
| [13-INT14-HANDLER-DETAILED.md](13-INT14-HANDLER-DETAILED.md) line 41 and line 1237 | `ENT14` at 072011 | 072011 is the listing address of the source revision. K05 046705, L07 072167, M06 073003 (symbol tables, and word 0 of `LEV14` in the carved bytes). |
| [13-INT14-HANDLER-DETAILED.md](13-INT14-HANDLER-DETAILED.md) line 1242 | `IPAGEFAULT` 071567 | listing address only; the label is `IPAGFAULT`, and it is in no K05/L07/M06 symbol table. |
| [14-MONITOR-KERNEL-MONCALLS.md](14-MONITOR-KERNEL-MONCALLS.md) line 285; [17-SCHEDULER-AND-PRIORITIES.md](17-SCHEDULER-AND-PRIORITIES.md) lines 392, 394, 447, 1192 | `STUPR` = "Set User Program" | "START HIGHEST PRIORITY READY PROGRAM." (`IP-P2-SEGADM.NPL` 1133). |
| [16-PAGE-FAULT-HANDLER.md](16-PAGE-FAULT-HANDLER.md) line 1553 | `SEGIN` at `IP-P2-SEGADM.NPL:034722` | 034722 is a `CALL SEGIN` inside `PAGEFAULT` (line 381). The label `SEGIN` is at listing 036651 (line 1032), and at 116643 / 036651 / 036651 in K05 / L07 / M06. |

---

## 10. What is not known

- Why K05 starts levels 10, 11 and 12 one word after `WT10`, `WT11`, `WT12`, while L07 and M06
  start exactly at them. The K source revision is not in the repository.
- Why `SLV10`-`SLV13` share one value in K05 (027440) and three of them share one in L07/M06.
- What `ERRFA`, `MONEN`, `STUPR`, `RWAIT`, `WT10`, `WT11`, `WT12`, `ID13`, `PENT0` look like in
  source: their labels are not in the NPL files we have.
- `MCTAB`: in all three symbol tables, but not in our source. What it holds is not known from
  the source.
- Addresses of `BEG14`'s neighbours `MONCALL`, `NOMONCALL`, `IPAGFAULT`, `ACTMON`, `TDTLEV`,
  `SGMAP`, `LV0` and `GOTAB`: none is in a K05, L07 or M06 symbol table. Only `BEG14` was worked
  out here (from the `JMP *+5` in the carved bytes).
- `MFELL` is in the K05 table (046632) but not in the L07 or M06 tables.
- What `BTIMQ`, `BEXQU` and `SGMAX` hold, from a source comment: none found.
- The fixed working entries of levels 4, 5 and 15, if any.
- The level and page table `PWFAIL`, `RESTART` and `SETPTABL` run on: not stated in the source.
- Only the addresses named in section 2 were checked against carved bytes; the others rest on
  the symbol tables alone.

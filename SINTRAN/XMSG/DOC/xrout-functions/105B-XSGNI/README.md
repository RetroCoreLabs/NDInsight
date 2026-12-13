# XROUT function 105B (69) XSGNI - get name (param: MC/PORTNO), carved from L07

Source bytes: `tools/sintran-segment-carver/versions/L-VSX-500/segments/077-S3XROU.bin` (segment 077,
S3XROU, load base 0, big-endian, sha256 `bd4f9c10825765376e4f553612b3c9edd77791a64b621b825049e9d7ca671cbe`).
Disassembled with `nd100-dis -a -o -b 0` on the byte-swapped image. Function numbers from
`SINTRAN/XMSG/nd-files/XMSG-VALUES-L.SYMB` (XSNUL=64 ... XSGSG=96=XSMAX).

Tags: [V] read in the bytes (offsets reproduced with `od --endian=big`), [OPEN] not read.

## 1. How a function code reaches its handler [V]

The routine at 002476-002535 reads the request and jumps to the handler:

| Address | Word | What it does |
|---|---|---|
| 002504-002506 | `054615 046000 004617` | X := B-163 (the request buffer); A := word 0 of the request; kept in B-161 |
| 002514 | `070025` | A := A AND 000377 (pool word 002541) - the low byte is the function code |
| 002515-002522 | `143050 124005 171020 143065 124002 172477` | if 0 < A < 16: A := A + 77B (codes 1-15 become 64-78) |
| 002523-002525 | `171140 141056 124007` | T := 140B (96, XSMAX); if not 96 >= A: to 002534 (error) |
| 002526-002527 | `172700 130405` | A := A - 100B (64); negative: to 002534 (error) |
| 002530-002531 | `146157 047011` | X := A; A := M[M[002542] + X] = M[002414 + X] |
| 002532 | `131002` | slot zero: to 002534 (error) |
| 002533 | `146152` | COPY SA DP - jump to the handler |
| 002534-002535 | `170401 125003` | A := 1; jump through 002540 to 002543 (answer with status A) |

So the function table is **002414-002454, 33 words, slot = function - 64**, and the range check is the
pair `SAT 140` / `AAA -100`. 002543 is the common "answer with status A" exit (A=0 is success).

Table words, `od` of words 002414-002454:

```
005107 005212 005520 006026 006053 006123 000000 006265
000000 005705 011313 011523 012314 016633 017134 017155
005550 005633 006316 011444 005206 014040 017252 006564
007057 015530 015261 006367 011774 007505 016042 016310
010027
```

Slot checks against known functions:

- Slots 6 and 8 (codes 70 and 72) are **zero**, and 70 and 72 are the two numbers between XSNUL and
  XSGSG that XMSG-VALUES-L.SYMB does not define. [V]
- The table has 33 words = 64..96, XSNUL..XSGSG, matching XSMAX=96 and the `SAT 140` bound. [V]
- Slot 0, XSNUL ("Null command returns 0 status to sender"): handler 005107 is `RADD CLD 0 DA`
  (A := 0) then `JPL I` to 002543, the answer-with-status exit. Exactly the documented behaviour. [V]

| Code | Name | Handler |
|---|---|---|
| 64 | XSNUL | 005107 |
| 65 | XSLET | 005212 |
| 66 | XSNAM | 005520 |
| 67 | XSCNM | 006026 |
| 68 | XSGNM | 006053 |
| **69** | **XSGNI** | **006123** |
| 71 | XSGMG | 006265 |
| 82 | XSGIN | 006316 |
| 96 | XSGSG | 010027 |

(The other slots follow the same rule; only the rows above were read beyond the table word.)

## 2. XSGNI handler 006123-006264 [V]

Local words: 006115 current row, 006116 filter flag, 006117-006120 the key asked for (double word),
006121-006122 the best key so far; B-137 the best row, B-136 the head of the row list.

1. `006123 SAT 1; STT -6` - filter flag 006116 := 1 (always set on entry).
2. `006125-006126` - X := request, call 110217 (pool 006251) with T=1: read parameter 1.
   - normal return (006127, to 006134) - **no parameter**: if B-171 is zero, answer status 33B
     (`SAA 33`, call 002543); otherwise key := 0 (`RADD CLD 0 DD; STD 006117`).
   - skip return (006130) - parameter given: call 017616, key := its D result (`STD 006117`).
3. `006142-006207` - walk the list from B-136, next row = word 0 of the row. For each row:
   - with the filter flag set, a row whose word 1 bit 0 is **0** is passed over
     (`LDA ,X 1; BSKP ONE 0 DA; JMP next`);
   - the row's key is words 3-4 (`LDA 006254`=3, `RADD SA DX`, `LDT ,X 0` / `LDT ,X 1`); a row
     with key below the asked key (unsigned double compare, `MGRE`) is passed over;
   - of the rest, the row with the **smallest key** is kept (B-137, key in 006121).
4. `006210-006214` - a row was found: call 020123; normal return jumps through 006256 back to
   006123 (the whole search runs again); skip return goes on at 006214 (call 017527).
5. `006215-006243` - answer:
   - no row: write parameter 1 as 0 (A=0, T=1, call 017561);
   - a row: parameter 1 = the row's key (D, T=1, call 017563); parameter 2 = from row word 5 and
     the row address + 31B (T=2, call 017571); parameter 3 = row word 2, only when row word 1 bit 1
     is set (`BSKP ONE 10 DA`, T=3, call 017561).
6. `006244-006250` - word 0 of the request := B-161 (the function word read on entry), A := 0,
   answer through 002545.

Lane-2 answer this matches: `00 00 00 0E 01 04 00 C8 00 01 FE 05 "LANEB" 00`
(nd-lang `docs/measurements/xsgni-own-name-lane2-2026-12-12.md`): parameter 1 is 4 bytes
`00C8 0001` = the key, words 3-4 of the row; parameter 2 is the name.

## 3. The row list at B-136 and word 1 bit 0

Same image, same disassembly. Every reference to `,B -136` in the segment (`grep -- -136`):
005055, 006142 (this handler), 017756, 020000, 020272 (walks: `LDX ,B -136`, next = word 0),
021161-021163 (`LDT ,B -136` ... `STX ,B -136`: a row put at the head), 005077 (`STT I ,X -136`).

**The rows are made by XSDRN (73, define remote name, slot 9, handler 005705).** [V] The handler:

| Address | What it does |
|---|---|
| 005705-005706 | `LDA ,B -171; JAZ` - B-171 zero: status 33B, as XSGNI with no parameter |
| 005741-005745 | the system half of the key := parameter 1's high word, or B-171 when that is 0 (`JAF 2; LDA ,B -171`); the low half starts at 1 (`RADD AD1 CLD 0 DD`); kept in B-143 |
| 005746-005756 | call M[006021] = 020271 (walk B-136 for a row with words 3-4 = the key); found: the low half + 1, masked 177B (`SAT 177; RAND SD DT`), again; all 127 taken: status 34B |
| 005757-005765 | free key: `SAA 1`, call M[006022] = 017775; then X := B-137 and, when A is 0 on return (`JAF 4` jumps over the set when A is not 0), **word 1 bit 0 := 1** (`LDT ,X 1; BSET ONE 0 DT; STT ,X 1`) |
| 006000-006007 | the other branch (a row found through M[006024] = 020246): **word 1 bit 0 := 0** (`LDA ,X 1; BSET ZRO 0 DA; STA ,X 1`); the row stays in the list |

So the key (words 3-4) is (system, sequence 1..127): the system is XSDRN's parameter 1 (0 = B-171),
and each new name on that system takes the lowest free sequence. Bit 0 of word 1 is set when XSDRN
makes the name and cleared, not unlinked, by XSDRN's other branch. XSGNI's filter (bit 0 = 0 passed
over) therefore skips names that were taken away. [V for the code; the meaning of "defined / taken
away" is read from which branch writes it]

This explains the lane-2 answer: on B, `DEFINE-REMOTE-NAME 200,LANEB,200` and then
`DEFINE-REMOTE-NAME 200,LANEA,100` (nd-lang `tools/image/lane2-drop.sh`) both have parameter 1 = 200,
so the rows are (200,1) LANEB and (200,2) LANEA, and the smallest flagged key is (200,1) LANEB. That
the command's first number is XSDRN's parameter 1 is [OPEN]: the command processor was not read.

017756-017771 is a second walk: the row whose word 3 = B-171 and whose bit 0 is set goes to B-137. [V]

## 4. Routine 017775, word 1 bit 1 and B-171 [V]

Same image, same disassembly (2026-12-13).

**017775 - find or make the row for key B-143.** Entry: A is kept in 017774, L in 017773. XSDRN passes
A = 1 (`SAA 1`); XSCRS passes 1 when its parameter 3 is given and not 0, else 0 (005561-005573:
`STZ 005547`, T=3, `MIN 005547`, `LDA 005547`).

| Address | What it does |
|---|---|
| 020000-020021 | walk B-136; a row matches when word 3 = the high word of B-143 and word 4 AND 177600 = the low word AND 177600 (`SAT -200`, `RAND SL DD`, `RAND SL DT`): the low 7 bits are not compared. Found: B-137 := row, `JPL I` 021216 (not read) |
| 020022-020025 | not found: X := request, T := 1, call 110217; normal return: status 6, answered through 002543 (does not come back) |
| 020026-020045 | call 017663, then a loop over 021111 / 020123 (not read); a row found there gives status 3, back to the caller, except a row with word 1 bit 2 clear when the entry A is 0 (`BSKP ZRO 20 DA`, `LDA 017774`, `JAZ`), which is passed over |
| 020046-020053 | call 021150 (not read); X := the new row, B-137 := X; no row: status 4, back to the caller |
| 020054-020060 | when the entry A (017774) is not 0: **word 1 bit 2 := 1** (meaning not read) |
| 020061-020064 | words 3-4 := B-143 (the key), A := 0, back to the caller |

So 017775 comes back with A = 0 when it made the row, 3 or 4 when it could not; XSDRN sets bit 0 only on
A = 0 (005762 `JAF 4`).

**Word 1 bit 1 - the row is a service.** It is set in one handler that makes a row through 017775 with
a parameter count: XSCRS (80, "create service (name, init no of SP's)", slot 16, handler 005550):
005600-005604 word 2 := 0, word 1 bit 1 := 1 (`BSET ONE 10 DA`), then 005605-005616 word 2 := parameter
2 when it is given and not negative. XSNSP (81, "new service point(s)", slot 17, handler 005633) answers
status 37B when bit 1 is clear (005644-005650 `BSKP ZRO 10 DA`) and otherwise adds parameter 1 to word 2,
status 15B when the sum is negative (005665-005671). So word 2 is the number of service points, and
XSGNI's parameter 3 (word 2, only with bit 1) is that number.

**B-171 - the local system number.** Written at 001653 (start-up) and at 011471 in XSDLO (83, "define
local system", slot 19, handler 011444): parameter 1 (T=1, 110217), made 16 bits by 010260 (high word
0, or -1 with bit 15 of the low word set; otherwise status 13B), a 0 replaced by B-171 (011456-011457
`JAF 2; LDA ,B -171`); equal to the number already in word 60 of B-166: status 0; that word 0: the
number is stored in word 60 and in B-171 (011470-011471); another number: status 32B (XRSYD). So
XSGNI's status 33B with no parameter, XSNAM's and XSDRN's status 33B at their start, all mean "no local
system defined".

## 5. Routines 020246, 021111, 021150, 021216, 017663 and word 1 bit 2 [V unless marked]

Same image, same disassembly (2026-12-13). Displacements are P-relative; `I ,X` is the word at P+d
plus X.

**020246 - the row with the name in parameter 1.** L kept in 020245. X := request (B-163), T := 1, call
110217 (pool 020262). Normal return (no parameter 1): `SAA 6`, answered through 002543 (status 6, XRMMP).
Skip return: call 017663 (pool 020263), X := 0, call 021111 (pool 020264), back through 020245 with X =
the row or 0.

**017663 - the name parameter copied to 023566.** Its pool word 017746 is 023566, the buffer 021111 and
021150 compare and copy from. X := A on entry (017663); when the word at X is not above 0 (`SKP IF 0 LST SA`, 017672-017674) the answer is status 5 (017675-017676).
The length handling (017677-017744) was read only far enough to see the copy loop; [OPEN] which word
holds the length.

**021111 - find a row by name.** X = 0 starts at the list head (`LDX 26` = M[021141] = 000102); a row is
followed through word 0. For each row the words from row + 5 (`ADD 23` = M[021142] = 5, kept in 021107)
are compared with 023566 for the count in M[M[021143]] = M[120514]; all equal: X := the row, EXIT; word
0 = 0: X := 0, EXIT. X not 0 on entry starts after that row.

**021150 - make a row.** L kept in 021144. Calls 132626 (pool 021211) with X = 115 - B; normal return:
status 37B (021206-021207, answered through 021214 = 021677). Skip: the new row is linked at the head of
the list at B-136 (`LDT ,B -136; STT ,X 0; STX ,B -136`), the name copied from 023566 to row + 5 for the
count in M[120514], words 1, 2, 3, 4 := 0, back with X = the row (X = 0 when 132626 gave 0).

**021216 - drop a row no longer marked.** X := B-137. Word 1 bit 0 set: back at once (021222-021223,
021256). Bit 0 clear: A D := words 3-4 (the key), call 015226 (pool 021261). Its skip return
(021227-021231): word 2 := 5, then `JPL I` through 021262 = 137302, a routine outside this segment (not
read); when that comes back to its L (021232) the row is unlinked as below [what 137302 does, and whether
it comes back there, OPEN]. Its normal return (021226 `JMP 4`): the list from 000102 is walked for the
word 0 that points at the row (021232-021244; not found: status 40B, 021241); that word 0 := the row's
word 0 (the row unlinked), B-137 := 0, call 132661 (pool 021266) with X = 115 - B (so `,X ,B` reaches
000115).

**015226 - is the key held by a record of the table at B-166 words 42-43.** [V, read 2026-12-13]

| Address | What it does |
|---|---|
| 015226 | `STD -3`: the key (A, D) to 015223-015224 |
| 015227-015232 | X := the word at B-166; 015225 := its word 43 (the end); X := its word 42 (the first record) |
| 015233-015235 | X not below the end (`SKP IF DX MLST ST`): `JMP` to 015255 `EXIT`, the normal return - no record holds the key |
| 015236-015243 | T := record word 1, A D := record words 25-26; on to the next record unless bit 17B and bit 15B of word 1 are both set (`BSKP ONE 170 DT`, `BSKP ONE 150 DT`) |
| 015244-015251 | on to the next record unless words 25-26 equal the key (`SKP IF DA EQL ST`, `SKP IF DD EQL ST` against 015223, 015224) |
| 015252 | `RADD AD1 CLD SL DP`: P := L + 1, the skip return - a record with both bits holds the key |
| 015253-015254 | X := X + 76B (records of 76B words), back to 015233 |

The records' meaning is not read: 014203-014206 fills one (B-132 := X, its words 25-26 := the double word at 014077-014100, `LDD -106; STD ,X 25`), and
015676-015705 takes words 28 and 26 shifted right 7 (`LDD ,X 27; COPY SD DA; SHA ZIN SHR 7` and the
same for 25). [OPEN]

**B is 000240, so B-136 is 000102: the two lists are one.** [V] At start-up 001626-001627 `LDA 60;
COPY SA DB` loads B from 001706 = 000240. Code that uses B-166 as its base sets B back from a word that
holds 000240 (015462-015466 `LDA ,B -166; COPY SA DB` ... `LDT 40; COPY ST DB`, 015525 = 000240). On
lane 2 (SINTRAN III VSX/500 L, nd-lang `tools/image/lane2-commands/DRN1.cmds`, guest MON trace) every
MON 200B XROUT made while it served an XSDRN letter showed B=000240 (XFREA at P=002631 with L=002502,
the dispatch, then the answer's XFWRI at P=002560). So 021150 (linking at B-136) and 021111, 021216
(walking from 000102) use the same head.

**Word 1 bit 2.** Set by 017775 (020054-020060) on a row it makes when its entry A is not 0: XSDRN always
(A = 1), XSCRS when its parameter 3 is given and not 0. In 017775's duplicate check (020026-020045) a row
with the same name is status 3 (XRDDF), except a row with bit 2 clear when the entry A is 0: that one is
passed over and the search goes on (021111 from that row). 020123's normal return starts the search again
from the head (020034). So two rows may carry one name only when neither asked for bit 2.

**XSDRN without parameter 2** (005722-005725 normal return -> 005777 -> 020246): no parameter 1, status 6;
no row with that name, status 2 (006000-006004); a row: word 1 bit 0 := 0, 021216 called, status 0
(006005-006012). ndmonlib answers the first two (`serve_drn`); the third stops by name until 015226 is read.

## 6. Open

- [OPEN] What the 76B-word records of B-166 words 42-43 are (015226 looks in them), what 137302 does,
  017663's length word.
- [OPEN] What 110217, 017616, 020123 and 017527 do (parameter read, key conversion, the retry).
- [OPEN] What the start-up write at 001653 stores (the routines 001714-001716 before it were not read).

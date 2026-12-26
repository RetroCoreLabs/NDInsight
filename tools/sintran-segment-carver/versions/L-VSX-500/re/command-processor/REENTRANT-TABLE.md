# The reentrant-subsystem table (what LIST-REENTRANT prints) - L07

Carve 2026-12-25. All numbers octal. [V] read in the bytes, [I] inferred, [OPEN] not done.
Files read: `../003-S3CP.dis` and `../../segments/003-S3CP.bin` (segment 3, S3CP, load address 030000).

## Where it is

- **In memory:** address 044002 in the S3CP segment, read with the alternate page table (`BSET ZRO SSPTM`
  around every read). Both readers use the same literal 044002: LIST-REENTRANT (LIREE 043037, pool 043156)
  and the start look-up (ABLOO, see `COMMAND-PROCESSOR-CARVE-2026-12-03.md`). [V]
- **On the pack:** segment 3 (S3CP) on SEGFIL0, at page 1408 (`003-S3CP.meta.json`, `segfil0.madr_page`).
  The table is at word 014002 of the segment (044002 - 030000). [V: the carved segment holds the 12 records
  below.] So a test root can take the table straight from the pack's segment 3.
- The second copy, segment 13 (S3SCP), holds only the end marker 177777 at 044002. [V bytes; I: it is the
  unused copy, the one a fresh generation starts from]

## Entry layout: 4 words, plus one class word [V]

| Word | Meaning | Read at |
|---|---|---|
| 0 | address of the name (in S3CP, same space), the text ends with `'` | name printed from it, 043113-043116 |
| 1 | segment number; 177777 = an ND-500 standard-domain line (other branch, 043117-043124) | 043051, start passes it to 014164 |
| 2 | start address | 043126-043133, printed first |
| 3 | restart address | printed second |
| class | one word per entry at 045503 + entry number (alternate page table), compared with the caller's class (B-141); EXSEC bit 5 is also tested | 043066-043102 |

- Word 0 = 177777 ends the table (043054-043056). Words 0 and 1 both 0 = an empty slot, skipped (043057). [V]
- LIST-REENTRANT prints word 2, word 3, word 1, then the name: the header "START RESTART SEGMENT NAME". [V order of the calls; I that the print routine at 040325 prints octal]
- The names live after the table, from 044457 on. So there are at most (044457-044002)/4 = 75 slots on this pack. [I]

## The table on this pack [V]

| # | Name | Seg | Start | Restart |
|---|---|---|---|---|
| 0 | QED | 131 | 0 | 1 |
| 1 | REMOTE | 133 | 11 | 11 |
| 2 | SNA-3270-SW-C03 | 134 | 20 | 20 |
| 3 | CONNECT-TO | 132 | 5314 | 5314 |
| 4 | LIST-SYSTEMS | 132 | 2 | 3 |
| 5 | TRANSFER-FILE | 130 | 0 | 1 |
| 6 | TRANSFER | 130 | 2 | 2 |
| 7 | REMOTE-BATCH | 130 | 3 | 3 |
| 8 | COMPRESS | 130 | 4 | 4 |
| 9 | COMPRESS-FILE | 130 | 5 | 5 |
| 10 | FA-SERVER-TAD | 140 | 21703 | 21703 |
| 11 | FS-ADMINISTRATOR | 141 | 4472 | 4472 |

All class words are 0. LIST-SYSTEMS 2 3 on CONNECT-TO's segment matches the System Supervisor's example
`@DEFINE-REENTRANT-PROGRAM LIST-SYSTEMS 2 3 CCT`.

## Open

- Whether the carved pack is the same pack lane 2 boots. A lane-2 `LIST-REENTRANT` would confirm the list.
- The writers (DUMP-REENTRANT 046114 REEDU, DEFINE-REENTRANT-PROGRAM 046104 CTRTI, DELETE-REENTRANT) and how
  segment 3 is written back to SEGFIL0 after a change.
- The ND-500 standard-domain records (word 1 = 177777): none on this pack.

## The table's two pointers [V]

- Word 044000 = the next free record (on this pack 044062, which holds the end marker 177777).
- Word 044001 = the next free name address (on this pack 044571). The name area ends at 045503, where the class
  table starts: the space check at 046316-046325 compares the name's length in words with 045503 - M[044001].

## The commands that change it (S3CP, carve 2026-12-25)

DUMP-REENTRANT (046114), DUMP-PROGRAM-REENTRANT (046110) and DEFINE-REENTRANT-PROGRAM (046104) share one body.
Each sets a kind in B-173: 0, 1 and 2. Kind 3 also exists, tested at 046122; who sets it is [OPEN]. [V]

| Step | Code | What happens |
|---|---|---|
| name | 046127-046175 | the name is read from the command line until `'` |
| duplicate | 046306-046315 | ABLOO looks the name up in 044002; found -> an error message (046537), nothing changes [V code; I which text] |
| space | 046316-046325 | too little name space -> error [V] |
| name copy | 046326-046350 | the name is copied to M[044001] on, and B-171 := its address [V] |
| record | 046405-046467, X := M[044000] | by kind [V]: |
| | kind 0 (DUMP-REENTRANT) | word 2 := start, word 3 := restart (both from the command); word 1 := the segment the call through 046546 gives back; 0 -> error (046421 JAF to 046533, the "ERROR DETECTED BY RT-LOADER IN BUILDING SEGMENT" text) |
| | kind 1 (DUMP-PROGRAM-REENTRANT) | the call through 046547 gives A, T, D: word 1 := A (the segment), word 2 := T, word 3 := D (start and restart; I: from the :PROG header, as lane 2 measured) |
| | kind 2 (DEFINE-REENTRANT-PROGRAM) | word 1 := the named segment (B-172), word 2 := start, word 3 := restart, no loading |
| | kind 3 | word 1 := 177777, word 2 := B-170 (I: an ND-500 standard domain) |
| note | 046546, 046547 | these are pointer words, not routines: 046546 holds 071356 and 046547 holds 071344; the calls are JPL I through them (046420: 135126 JPL I 126 reaches 046546). Corrected 2026-12-26, words read from 003-S3CP.bin [V] |
| class | 046470-046474 | the class word 045503 + entry number := 0 [V] |
| close | 046476-046510 | word 0 := the name address; 177777 at the next record (the new end marker); M[044000] += 4; M[044001] := the next free name address [V] |
| write back | 046511-046512 | **`MON 164` (WSEG, SaveSegment)**: "all pages in physical memory which have been changed are written back to the disk" (manual). A = 145703 is its parameter address [V]; that the word holds 3 at run time is [I]: the pack copy holds 0 |

DELETE-REENTRANT (046615, DLREE) [V code; meaning I where marked]:
- MON 167 first, then ABLOO finds the record. Not found, or word 1 = 177777 (an ND-500 domain) -> an error message.
- 045617 counts the records that use the same segment. 045647 removes the record by moving every later record
  down 4 words, up to the end marker. So the table stays packed, with no empty slots left behind.
- If no other record uses the segment, the routine at 071332 is called with the segment [I: this clears the
  segment, as the manual says DELETE-REENTRANT does].
- Then `MON 164` with the same parameter 145703, as in the dump.
- Whether the name text is also packed down: [OPEN]. The copy after 046766 moves bytes up to a `'`.

### For sintranx [I from the above]

Changing the table = editing words 014000-014001 and the records from 014002 of segment 3, then writing the
changed pages back to that segment's place on SEGFIL0 (page 1408 on this pack). A new entry goes where the end
marker was; a deletion packs the records down.

## LIST-REENTRANT and the ND-500 standard domains (LIREE 043037, added 2026-12-25)

All of this comes from `../segments/003-S3CP.bin` and `003-S3CP.asm`. The texts were read as bytes, and the routines named through SYMBOL-1-LIST.

- [V] **The same table.** There is no separate standard-domain table and no second pass. One loop walks the records at 044002, 4 words each (043047-043151), until word 0 = 177777. A record whose word 1 = 177777 is printed as an ND-500 standard domain, in table order, mixed in with the ND-100 lines.
- [V] **The name parameter.** It is read with KGPAR (the prompt word X110S 032747). Each record's name goes through ABL1 035457 (see ITEM2-NAME-COMPARE-COMAB.md). A result of 2 (no match) skips the record. 0 (exact) and 1 (shortened) both list it, so abbreviations by hyphen part and `*` work, and several records can be listed. [I] An empty parameter shortens every name, so it lists all. That follows from ABL1's rule and was not run.
- [V] **The class test** (043066-043102) runs before the branch, so it applies to ND-500 records too.
- [V] **The header** is printed once, before the first record that passes, of either kind (flag B-200). It is the text at 043027, 8 spaces, then the text at 042756, `   START RESTART SEGMENT   NAME$`. That `$` is the new line of the message printer is [I].
- [V] **An ND-500 line** (043117-043124, then 043144-043146): the text at 042777, exactly `ND-500 STANDARD DOMAIN:    ` (27 characters, 4 spaces after the colon), then the name from word 0 through the name printer, then CRLF 026750. Words 2 and 3 are not printed.
- [V] **An ND-100 line** (043126-043146): OCTU for word 2 (start), OCTU for word 3 (restart), OCTU for word 1 (segment), three TCO spaces, the name, CRLF. The field widths come from OCTU 040325, not read here.
- [I] With a name that matches nothing, nothing is printed, not even the header. This follows from the flag and was not run.
- [OPEN] What writes a word-1 = 177777 record (the ND-500 side of DEFINE-STANDARD-DOMAIN). Lane 2's boot 17 line "ND-500 STANDARD DOMAIN: LINKAGE-LOADER" fits this layout, with the 4 spaces to be checked against the bytes.

## Who writes the ND-500 standard-domain records (5DFRE / 5DLRE, added 2026-12-25)

- [V] The records are written through two S3CP entries named in SYMBOL-1-LIST: **5DFRE 046050** (define) and **5DLRE 046052** (delete). Each sets B to its own frame (M[046072] = 144200). Define then calls **55DFR 046075** (046064 → the pointer at 046074); delete calls **55DLR 046001** (the pointer at 046073).
- [V] Both names are in the table of ND-100 routines the ND-500 monitor may call: s3vs-4.symb line 054402 lists `RSGMO;1INSE;CPNT;TS3CO;CLADB;5DFRE;5DLRE;CT500`. Counting from 054335 (5GNSE = 0), 5DFRE is entry 42 and 5DLRE entry 43 [I: the counting and the addresses are from that older symbol listing, not from the L07 image]. So the caller is the ND-500 system monitor, as part of MON 60 function 127B (define) and 131B (delete). See `../ND500-SYSTEM-MONITOR/STANDARD-DOMAIN-127B-131B.md`. The ND-500 side's call was not read; it is ND-500 code.
- [V] **55DFR** (define): T goes to B-170, A to B-142, B-144 := 0, and kind := 3 in the shared DUMP/DEFINE-REENTRANT body (046117).
  - Kind 3 skips reading the name from the command line (046121-046126; the other kinds call GPAR). It checks that the table is not full: M[044000] against the limit 044456, otherwise the error at 046202. It then copies the name with the character reader 027227 into a local buffer until `'` (046141-046175).
  - [I] The name comes from the address in A. That 027227 reads from B-142 was not followed.
  - It then runs the common steps: a duplicate check with ABLOO (a name already there gives the error message and no change), the space check, and the name copy to M[044001].
  - The record is written as **word 0 = the name address, word 1 = 177777, word 2 = T** (046462-046467). Word 3 is not written by kind 3 [V: no store on that path; I: it keeps what the slot held, which is the old end marker or 0].
  - Then class word := 0, a new end marker, M[044000] += 4, M[044001] advanced, and MON 164 writes the segment back to the disc.
- [V] **55DLR** (delete, 046001-046041): A goes to D. It walks the records until the end marker and finds the first record with word 1 = 177777 and **word 2 = D**, then removes it with 045647 (moves the later records down) and runs MON 164. The match is on word 2, not on the name. With no match it returns with A = M[046043]... [OPEN which code].
- [I] So word 2 is a number the ND-500 monitor uses for the domain (its standard-domain index or record address). LIST-REENTRANT does not print it.
- For sintranx [I]: to fill the table from STANDARD-DOMAINS.json, add one record per domain at M[044000]: the name text with `'` in the name area from M[044001], word 1 = 177777, word 2 = the ND-500 monitor's number for that domain, then the class word 0 and the new end marker. Which number real SINTRAN puts in word 2 needs either the ND-500 side or a lane-2 dump of 044002 after DEFINE-STANDARD-DOMAIN.

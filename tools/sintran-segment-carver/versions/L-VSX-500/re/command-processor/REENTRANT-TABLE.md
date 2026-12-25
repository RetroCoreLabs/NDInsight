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

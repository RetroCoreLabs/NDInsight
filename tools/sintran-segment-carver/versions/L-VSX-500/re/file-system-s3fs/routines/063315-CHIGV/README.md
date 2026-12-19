# CHIGV 063315B and CNEWV 063313B - make a new version of a file

S3FS (segment 006, L07), 063313B-063725B. One body, two entries: CNEWV (063313B) clears SSK,
CHIGV (063315B) sets it; `,B22` = 1 for CHIGV, 0 for CNEWV (063323B-063326B). Frame 31B words.

In: T = directory; A:D = the object index of an existing version (A = high word, D = u*256 + e).
Out: +1 with A:D = the new version's index; +0 error, A = number.

## Steps (read in the bytes)
1. **Find a free entry** (063327B-063357B): for e' = 0, 1, .. 255: `ROBJE` index
   (A, (D AND 177400B) + e'); the first entry with word 0 bit 15 clear is taken. So the new version
   goes in **the same user and the same A word as the old one, at the lowest free entry number**.
   All 256 in use: error **345B**.
2. `ROBJE` the old version; not in use = `ERRFATAL`. Keep its name (16 words from entry word 1),
   entry words 11B-14B, and words 15B-17B (063360B-063415B).
3. Link (063416B-063444B). The version list ends at an entry pointing to itself (as `COBJE`
   makes it: words 13B and 14B = own index).
   - CHIGV (`,B22` = 1, 063433B-063444B): the new one goes **after** the old one: new.word14B =
     old; new.word13B = old.word13B, or the new index if the old one was last; old.word13B := new.
   - CNEWV (`,B22` = 0, 063420B-063432B): the new one goes **before** the old one, the same with
     words 13B and 14B swapped.
   (Round 4 had these two the wrong way round; corrected in round 6 from the bytes and lane-2 run
   S3SP1 below.)
4. Fix the neighbour (063451B-063513B): if there is one on the other side, `ROBJE` it, point its
   word 14B (CHIGV) or 13B (CNEWV) at the new entry, `WOBJE`.
5. Fill the new entry (063534B-063621B): 32 words of 0, word 0 bit 15 set, name and words
   11B-12B copied from the old one, words 13B/14B = the links, word 15B (access) copied,
   word 16B = old word 16B AND 170000B (the block number kept, the rest cleared), words 24B-25B
   = `GDATE`, word 21B = e', words 34B-35B = -1. If the old word 16B had bit 1 or bit 2 set: new
   word 16B bit 2 set and word 17B copied.
6. `GDIRA`, `WOBJE` the new entry (this is where an object-file page can be taken and charged,
   see `WOBJE`). Error 75B there (user over the page limit): the links of steps 3-4 are put back
   (063636B-063706B). Other errors are returned as they are.

## Checked on lane 2 (run S3SP1, nd-lang `tools/image/lane2-commands/S3SP1.cmds`, private copy)
`SET-PERIPHERAL-FILE "S3-PRINT",5B` then `CREATE-NEW-VERSION S3-PRINT:;3`, `NUMBER OF PAGES: 0`
(the way the System Supervisor manual ND-30.003.7 makes spooling files). On the pack after:

| Index | Word 13B next | 14B previous | 16B flags | 17B |
|---|---|---|---|---|
| 134B (the peripheral file) | 140B | 134B (first) | 000002 (bit 1) | 000005 (device 5B) |
| 140B (new) | 141B | 134B | **000004** (bit 2) | 000005 |
| 141B (new) | 141B (last) | 140B | **000004** | 000005 |

So: ";3" gives 3 versions in all; each new one went **after** the newest (CHIGV); each took the
lowest free entry of the user; the old word 16B had bit 1 set, so the new ones got bit 2 (and not
bit 1) and word 17B copied (step 5). FILE-STATISTICS calls such versions "SPOOLING FILE" in the
manual's example; ndfs-c names bit 2 `NDFS_FT_SPOOLING` and bit 1 `NDFS_FT_PERIPHERAL`.

NOT VALIDATED: the meaning of entry words 11B-12B; the text of
error 345B; why step 1 never looks in another block (the D word holds only u and e, so the block
must come from the A word, not checked).

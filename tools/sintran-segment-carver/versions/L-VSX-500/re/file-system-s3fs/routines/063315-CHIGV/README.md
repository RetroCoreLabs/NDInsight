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
   - CNEWV: the new one goes **after** the old one: new.word14B = old; new.word13B = old.word13B,
     or the new index if the old one was last; old.word13B := new. `WOBJE` the old one.
   - CHIGV: the new one goes **before** the old one, the same with words 13B and 14B swapped.
4. Fix the neighbour (063451B-063513B): if there is one on the other side, `ROBJE` it, point its
   word 14B (CNEWV) or 13B (CHIGV) at the new entry, `WOBJE`.
5. Fill the new entry (063534B-063621B): 32 words of 0, word 0 bit 15 set, name and words
   11B-12B copied from the old one, words 13B/14B = the links, word 15B (access) copied,
   word 16B = old word 16B AND 170000B (the block number kept, the rest cleared), words 24B-25B
   = `GDATE`, word 21B = e', words 34B-35B = -1. If the old word 16B had bit 1 or bit 2 set: new
   word 16B bit 2 set and word 17B copied.
6. `GDIRA`, `WOBJE` the new entry (this is where an object-file page can be taken and charged,
   see `WOBJE`). Error 75B there (user over the page limit): the links of steps 3-4 are put back
   (063636B-063706B). Other errors are returned as they are.

NOT VALIDATED: the meaning of entry words 11B-12B and of word 16B bits 1 and 2; the text of
error 345B; why step 1 never looks in another block (the D word holds only u and e, so the block
must come from the A word, not checked).

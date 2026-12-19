# WINDX 052501B - write 8 page pointers into a file's index (growing the index as needed)

S3FS (segment 006, L07), 052501B-053046B. Frame 22B words.

In: T = directory; A:D = the file's pointer (high word bit 15 = sub-indexed, bit 14 = indexed,
neither = contiguous; 0 = no pages yet); X = a block: words 0-1 = the first logical page,
words 2-21B = 8 two-word page pointers, written to logical pages first .. first+7.
Callers read so far: `WUSER` (X = user buffer+3) and `WOBJE` (X = object buffer+4).

Out: +1 success with A:D = the file pointer (changed when the index grew) and T = how many index
or sub-index pages were taken (`,B12`, counted by every `RSPAG`); +0 error with A = number.

## Steps (read in the bytes)
1. `,B20:B21` = first page * 2 (word offset of its pointer); `,B7` = X+2 (052506B-052514B).
2. **Contiguous, not 0** (052522B-052524B): success, nothing written.
3. **Pointer 0** (no index yet, 052525B-052563B): `RSPAG` a page, write it as 1024 zeros
   (`GDEVB`, `SETBL`, `WBLOC`). If page*2 > 1777B or the high word is above 0 (the first page is
   512 or more) the new page becomes a **sub-index** (bit 15), else an **index** (bit 14).
4. **Indexed** (052564B-052637B):
   - if the first page is 512 or more: the file becomes sub-indexed. `RSPAG` a new page, pointer
     = page with bit 15 set and bit 14 cleared, zero it and put the **old index pointer
     unchanged in slot 0** (word 0) of the new sub-index page, `WBLOC`, go on as 5;
   - else `RBLOC` the index page, copy 16 words (8 pointers) from X+2 to word (page*2) of it
     (`COPYB`), `WBLOC`, success.
5. **Sub-indexed** (052663B-053027B), once per index page touched:
   - `RBLOC` the sub-index page; slot = 2 * (page / 512) (`SAD ZIN 7`, `AND 1776B`);
   - slot 0: `RSPAG` a new index page, write **slot := page with bit 14 set** (an indexed
     pointer) in the sub-index page and `WBLOC` it, then zero the new index page;
     slot set: `RBLOC` that index page;
   - copy pointers two words at a time from X+2 to word (page*2 AND 1777B) of the index page
     until 8 are done or the page ends (word 2000B); at the end of the page `WBLOC` it, move on
     to the next 512 pages (`AND 176000B`, + 2000B with carry) and repeat 5.
   - after 8 pointers: `WBLOC`, success.
6. Index and sub-index pages are never given back here, even when the pointers written are 0.

Checked on disc (OBG7 image of the test lane, sub-index page 43245B): words 0-1 = 040000 044374
(the old index page, bit 14 set, as step 4) and words 10B-11B = 040000 043244 (slot 4, the new
index page for pages 2048-2559, bit 14 set, as step 5). Master block unreserved pages went down
by 2 = the T this returns (see `WOBJE`).

NOT VALIDATED: whether data files (not the object and user files) are grown by this routine
too; the meaning of returning success for a contiguous pointer.

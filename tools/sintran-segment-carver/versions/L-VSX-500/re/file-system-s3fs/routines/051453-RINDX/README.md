# RINDX 051453B - read 8 page pointers of a file

S3FS (segment 006, L07), 051453B-052065B. Frame 21B words. The reading partner of `WINDX`.

In: T = directory; A:D = the file's pointer (bit 15 sub-indexed, bit 14 indexed, neither =
contiguous); X = a block: words 0-1 = the first logical page; words 2-21B receive 8 two-word
page pointers for pages first .. first+7.
Callers in S3FS (pointer words holding 051453B): `RUSER`, `GUSEI`, `ROBJE`, `GOBJI`, `DLPAG`,
`GPADR` (twice), `DPAGA`.

Out: +1 success; +0 error, A = number. Error **22B** when the first page * 2 has a high word of
1000B or more (first page 2^24 or more), 051474B-051500B.

## Two entries (read in the bytes)
051453B clears the SSK flag and falls into 051454B (`STD I`, the usual start). At 051461B, SSK set
gives `,B17` = 1, a mode that **creates missing index pages** (step 4); clear gives `,B17` = 0.
Every S3FS caller found holds 051453B, so they all read without creating. No pointer word holding
051454B was found in S3FS (a search, so it is not proof that nothing calls it).

## Steps
1. **Pointer 0**: all 8 pointers := 0 (`SETBL` 16 words), success (051510B-051516B).
2. **Contiguous**: pointer n = file pointer + first + n, a 32-bit add, for n = 0..7. **No check
   against the file's length** (051517B-051544B).
3. **Indexed** (051554B-051630B): `RBLOC` the index page; for each of the 8: if the word offset
   (page*2) has a high word above 0 or is past the page's end (word 2000B), the pointer is 0;
   else it is read from the index page. `RELBU`, success. So pages 512 and up of an indexed
   file read as 0, not as an error.
4. **Sub-indexed** (051644B-052041B): `RBLOC` the sub-index page, slot = 2*(page/512)
   (`SAD ZIN 7`, `AND 1776B`), `RELBU`.
   - slot set: `RBLOC` that index page and copy pointers from word (page*2 AND 1777B) until 8
     are done or the page ends; at the end `RELBU` and move on to the next 512 pages (back to 4).
   - slot 0, reading mode: if the 8 pointers are in that one missing index page (word offset a
     multiple of 16), all 8 := 0 and success; else a zeroed scratch buffer (`GDEVB`, `SETBL`
     1024 words) stands in for the missing page, so those pointers read as 0.
   - slot 0, creating mode: `RSPAG` a page (`,B16` + 1), slot := page with bit 14 set, `WBFBU`,
     `WBLOC` the sub-index page, the new index page is zeroed and written back (`WBLOC`) when
     the walk leaves it.
5. On success in creating mode T = `,B16`, the index pages made (051545B-051551B).

NOT VALIDATED: who sets SSK and calls 051454B (another segment, or nobody); what each caller does
with a 0 pointer (a hole, or "no such page").

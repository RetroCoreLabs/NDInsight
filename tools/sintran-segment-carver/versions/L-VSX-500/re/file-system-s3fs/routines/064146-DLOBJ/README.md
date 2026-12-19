# DLOBJ 064146B - delete one file (object entry, version links, pages)

S3FS (segment 006, L07), 064146B-064407B. Frame 17B words. Called by `DLFIL` (120071B, the
delete command's routine, which then calls `WBFBU` and `GDIRA`).

In: T = directory; A:D = the object index. Out: +1 success; +0 error, A = number.

## Steps (read in the bytes)
1. `ROBJE`; entry not in use: error **247B** (064155B-064164B).
2. Keep the file pointer (entry words 36B-37B, bytes 60-63), pages in file (words 32B-33B,
   bytes 52-55), next (13B) and previous (14B) version.
3. **Open count (entry word 22B) not 0: error 105B**, nothing changed (064175B-064201B).
4. The whole entry := 32 zero words, `WOBJE` (064202B-064213B). This is where the object-file
   page is given back if it was the last entry in it (see `WOBJE`).
5. Unlink from the version list (064214B-064262B): if previous is not itself, the previous one's
   next := my next (or the previous itself if I was last); if next is not itself, the next one's
   previous := my previous (or the next itself if I was first). Each with `ROBJE`/`WOBJE`.
6. Pages (064275B-064376B):
   - **indexed or sub-indexed**: `DLPAG` with K = 0 (all data pages, index pages and the top
     page), then `CUSED` minus the number DLPAG gave back;
   - **contiguous**: `CUSED` minus pages in file; then, if the pointer is not 0, `RLPAG` each
     page from pointer + pages - 1 down to the pointer.
7. The directory's unreserved-pages count is not touched.

NOT VALIDATED: the texts of errors 247B and 105B.

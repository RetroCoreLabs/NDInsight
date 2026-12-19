# GPAGE 076205B - take a new data page for an open file

S3FS (segment 006, L07), 076205B-076777B. Frame 21B words. Called by `GPADR` (mode 0) when the
page written does not exist yet.

In: X = the open-file block; the caller's A (`,B2`) = the address of the pointer word pair to
fill (inside the block's cache, words 31B-50B or 53B-72B); T (`,B10`). Out: +1 with A:D = the new
disc page; +0 error, A = number.

## The plain path (076651B-076737B, read in the bytes)
1. Block word 6 bit 2 set and bit 3 clear: error **120B**. Block word 7 bit 2 clear: error 120B.
2. **`CUSED` +1 for the owner** (directory = word 15B, user = word 16B high byte): the data page is
   counted against the user's page limit before it is taken; over the limit = error 75B.
3. `RSPAG` takes a free page; it is stored in the pointer pair at `,B2`.
4. The cache slot it is in is marked changed: word 7 bit 12 if the pair is below block word 53B,
   else bit 11.
5. Block words 23B-24B (the file's page count) + 1.
6. If block word 6 bit 2 is set: a double word reached through 076773B is lowered by one.
7. The directory's unreserved-pages count is not touched (as in `WOBJE`: a page charged to a user
   is already inside that user's reservation).

If `RSPAG` fails after step 2, the error goes straight back (076675B -> 076741B): the +1 from
`CUSED` is **not** undone here. Nor by the only caller, `GPADR`: its error exit at 075557B-075562B
(reached from the `GPAGE` call at 075315B-075316B) stores the error, unlocks (`XUNLO`) and returns, with no
`CUSED`. So when the disc has no free page the owner stays charged one page more than the file holds
(read in the bytes; not measured - it needs a full disc).

## The other path (block word 6 bit 2 set, 076224B-076650B)
Under a lock it reads the user entry (`RUSER`), works out limit - used - 1 (entry words 16B-17B
minus 20B-21B), and compares with 1, 2 or 3 pages and a global count. When there is not enough
room it does not fail: it queues the open file (`INSQB`, `FINDQ`, `APPEQ`), gives up the locks
and waits (`RESST`, monitor calls 140B and 125B), then starts again at 076224B. Block word 6 is the object entry's file-type flags (copied by `SOFT`, see
`routines/*-FCON/README.md`); bit 2 is the bit ndfs-c calls "spooling". NOT VALIDATED: what the
global count is.

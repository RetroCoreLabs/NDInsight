# DLPAG 060151B - give back a file's pages from page K on

S3FS (segment 006, L07), 060151B-060577B. Frame 45B words.

In: T = directory; A:D = the file's pointer; X = K, the first page to give back (0 = the whole
file). Out: +1 with A:D = how many pages were given back (`,B6:B7`); +0 error, A = number.

Like `RINDX`, 060151B clears SSK and falls into 060152B; SSK set gives `,B41` = 1, a second mode
that takes the pointer from X+25B and T from X+15B (an entry buffer) and returns T = pages kept.
That mode is entered through `DLSPA` (060147B: `BSET ONE SSK`, `JMP` 060152B), called by `FCL2`
when a file is closed (see `routines/070132-FCL2/README.md`). Only the SSK-clear mode is described
here.

## Steps (read in the bytes)
1. **Contiguous** (neither bit 15 nor 14): A:D := 0, nothing is given back (060176B-060204B).
2. `,B37` = K AND 177770B (K's group of 8), `,B36` = 2*(K AND 7). Groups to walk: 64 (512 pages)
   if indexed, 100000B if sub-indexed (060220B-060227B).
3. For each group of 8 pages from page 0 (060237B-060371B): `FINDX`.
   - none of the 8 exists: skip ahead by the distance `FINDX` gives (060560B-060576B);
   - else for each pointer not 0 and at or past K: `RLPAG` it (bit file), pointer := 0, count + 1;
     pointers before K are kept (`,B12` + 1);
   - if any was given back: `WINDX` writes the 8 pointers back (zeros now), `WBFBU`.
4. **Sub-indexed** (060410B-060445B): the pointer is turned into an indexed one on the same page
   (bit 15 cleared, bit 14 set), K := 0, and steps 2-3 run again over the sub-index page's slots:
   **every index page it points to is given back**, and its slots are cleared.
5. If K = 0: the file's top page (the index page, or the sub-index page) is given back too
   (060503B-060525B).
6. It does not change the directory's unreserved-pages count, nor any user's page count; callers
   must.

NOT VALIDATED: step 4 runs with K := 0 whatever K was, so on a sub-indexed file with K above 0 it
looks as if index pages still holding kept pages would be given back. Either the callers never do
that, or something is not understood here. The callers' K values are not read yet.

# RSPAG 051120B - take a free page (search the bit file)

S3FS (segment 006, L07). Code 051120B-051352B, with its two helpers `TESTB` 051353B and `TESTP`
051355B-051450B. TESTB/TESTP are plain `JPL` subroutines without a frame of their own: they use
RSPAG's frame, and when they find a page they jump straight to RSPAG's exit (051436B-051443B).

In: T = directory index. Out (+1): A,D = the page taken. +0: error, 37B when no page is free
(051336B), or an error from `GDDRT`/`GDIRT`/`GSIZE`/`RBFBL`/`WBFBL`.

## What it does (read in the bytes)

The bit file is handled in groups of 16 words = 256 pages, through the per-directory buffer
from `FBFBU` (word 1 = group held, -1 none; word 2 = lock; word 3 = the group the last page was
taken from, -1 none; words 4-23B = the 16 words).

1. Start group: buffer word 3 if it is set, else directory-table field 21B-22B shifted right by
   8 (051135B-051146B; shift `SAD ZIN 10` = 8). Field 2 of the directory table AND 377B is kept in
   `,B20` and not used again in this routine.
2. `GSIZE` gives the disc size, split into: groups (`,B12` = size >> 8), whole words in the last
   group (`,B14`), bits in the last word (`,B15`) (051157B-051170B).
3. If the buffer already holds a group, test it first (TESTP with the last-group limits if it is
   the last group, else TESTB), then write it back with `WBFBL`.
4. Read the start group (`RBFBL`) and test it. Then go outward: start+1, start-1, start+2,
   start-2, ... each in range is read and tested; stop when both sides are out of range
   (051257B-051317B). "In range" upward is below the last group.
5. Last, read and test the last (partial) group with its word and bit limits (051320B-051335B);
   if the size has no partial group the limit is set to 16 whole words. Still nothing: error 37B.

`TESTP` (A = whole words, T = bits in the next word; `TESTB` = 16 words, 0 bits): scans the
group's words from the LAST one down to the first (`AAX -1`), skips words that are all ones, and
inside a word tries bits from the highest down (`BSKP ONE <bit> DT` built and run with `EXR`,
175206B + bit*8). The first 0 bit is set at once in the buffer (`BSET ONE <bit> DT` = the BSKP
word + 177000B, 051416B-051420B). Page = group*256 + word*16 + bit. Buffer word 3 := the group.

So a page is taken by setting its bit in the BUFFER; the bit file on the disc gets it when the
buffer is written back (`WBFBL`, when another group is needed). `ALPAG` is not used here.

## NOT VALIDATED
- What directory-table field 21B-22B holds (a start hint; whether it is the bit file's own page
  address is not read).
- When the buffer is written back other than on a group change.
- The last-group case when the size is an exact multiple of 256 (`,B14` := 16 then tests a group
  at index size/256).
- That the pages below 7 are never handed out: nothing in RSPAG/TESTP checks a floor; the lower
  bound in TESTP is the start of the group buffer. They are presumably marked used in the bit
  file itself.

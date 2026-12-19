# FINDX 052066B - find 8 page addresses of a file from page K

S3FS (segment 006, L07). Code 052066B-052162B and on under the label `PRKEY` (052163B-052500B):
`PRKEY` is not a routine, FINDX jumps into it (to `PRKEY+123B` for sub-indexed files) and every
exit there returns through FINDX's own `SPOP` at 052151B. Pseudo code: `FINDX.pseudo.c`.

## What it does

Given a file's pointer (the 32-bit word pair as in the master block or an object entry) and a
page number K inside the file, it gives the disc addresses of pages K..K+7.

- The pointer's top two bits pick the kind (052106B, 052110B): bit 15 set = sub-indexed, bit 14
  set = indexed, neither = contiguous. This is the same coding ndfs-c uses (`NDFS_PTR_*` in
  `include/ndfs/types.h`).
- Contiguous: address = first page + K + i. A pointer of 0 answers "nothing there".
- Indexed: K must be below 512 (one index page of 512 two-word pointers), else "nothing there".
  Reads the index page with `RBLOC` and copies the 8 pointers.
- Sub-indexed: reads the sub-index page, takes entry K/512, reads that index page, takes
  entries K mod 512 on.
- Three returns: +2 = the 8 addresses are in the buffer and at least one is not 0. +1 = none of
  the 8 exists; A,D then tell how far to the next page that does exist (or -1,-1). +0 = a read
  error.
- It never allocates anything. It reads only.

## Used by

`GIOBL`/`TAOBL` (take: is a block empty?), `DLPAG`, `GPADR`, `GPAGA` (from the index).

## What this settles for object blocks

`TAOBL` hands FINDX the object file's pointer (directory-table field 15B, read with `GDDRT`) and
K = block * 2^11 + user * 2^3. (The shift in `TAOBL` is `SAD ZIN 13`: 13 OCTAL = 11.) So
**object block b of user u is pages b*2048 + u*8 .. +7 of the object file**. Block 0 is page
u*8, as ndfs-c has it. Block 1 of user 0 is page 2048, which is entry 4 of the sub-index
(2048/512): lane 2 saw exactly that slot appear when SYSTEM's first file in block 1 was made
(nd-lang `docs/measurements/object-blocks-on-disc-2026-12-19.md`, OBG6).

## Validated in the bytes
The three kinds, the bounds, the 8-pointer copy, the three returns, the constants listed at the
top of `FINDX.pseudo.c`.

## NOT VALIDATED
- Whether the "next page" count on the +1 return is counted from K or from the start of the
  index page (the loop counter starts at 0 for K; the read does not settle how callers use it).
- What `RBLOC` does inside (reads a page into a buffer, by its name and use).

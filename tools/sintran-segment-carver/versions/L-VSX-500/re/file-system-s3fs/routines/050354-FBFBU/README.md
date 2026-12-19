# FBFBU 050354B, RBFBL 050407B, WBFBL 050476B - the bit-file buffers

S3FS (segment 006, L07).

**FBFBU** 050354B-050406B: find the bit-file buffer of directory T. The buffers are a table at
132263B (word 050403B), 24B (20) words each, up to 134113B (word 050405B), so 46 buffers; buffer
word 0 = its directory. Not found: `ERRFATAL`. 132263B is also the end of the directory table
(`GDDRT`), so the 46 directory records and the 46 bit-file buffers sit one after the other.

Buffer words: 0 directory, 1 group held (-1 none), 2 lock, 3 group of the last page taken,
4-23B the 16 bit-file words of the group (one group = 256 pages).

**RBFBL** 050407B-050475B: read group A (the caller's A) into the buffer.
- `GDDRT` field 21B-22B = **the bit file's first page** (050414B-050417B).
- Page of the bit file holding the group = first page + group/64 (`SHT ZIN SHR 6`), read with
  `RCBLO`; the 16 words at (group*16) AND 1777B copied to buffer+4 (`COPYB`, 20B words); `RELBU`;
  buffer word 1 := group.
- Error: A := 36B, buffer word 1 := -1.

**WBFBL** 050476B-050564B: write the group held (buffer word 1) back: read the bit-file page
(`RCBLO`), copy the 16 words into it, write it (`WCBLO`). Error: `TSTWP`, then A := 36B. It does
not read a new group; the callers call `RBFBL` next.

What follows:
- The bit file is treated as CONTIGUOUS: first page + offset, no index lookup. Directory field
  21B is therefore the bit file's start page. (`RSPAG`'s start hint, field 21B >> 8, is the group
  holding the bit file's own first page.)
- Field 21B is filled from the master block when the directory is entered (not read yet).

NOT VALIDATED: what `RCBLO`, `WCBLO`, `TSTWP` do inside (read/write a page through the block
cache, by their use).

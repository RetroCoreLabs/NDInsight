# MON 62B GetBytesInFile: where the answer goes and what it is (L07)

The byte count comes back in A (high word) and D (low word), with the skip return. Read in `../../006-S3FS.dis`.
[V] read in the bytes, [I] inferred, [OPEN] not known.

## Registers [V]

RMAX 103767 builds the usual frame: ,B 0 = X, ,B 1 = T, ,B 2 = A, ,B 3 = D of the caller (the same frame as
FOPEN, FCON and the other S3FS workers).
- Success: `STD ,B 2` (103777) puts the count in **A (high word) and D (low word)**, then `MIN ,B 4`, which is the
  **skip** return.
- Error: `STA ,B 2` (104003), A = the error code, return to P+1.
- T and X are not written, so they come back as they went in [I from the frame].
- There is **no second value**: no page count and no last block [V].

## The value [V]

RMAXB 072016 sets SSK = 1 on entry, so ,B 6 = 1, and it reads open-file block words **17B-20B** (072053, `LDD ,X 17`;
words 21B-22B are read only on the SSK = 0 entry). It adds 1 with carry into the high word (072056-072057:
`RADD AD1 0 DD`, `RADD ADC CLD SA DA`) and returns that. [I] So 62B gives "highest byte number + 1", which is the byte count.

Words 17B-20B are set when the file is opened: in SOFT (`../../file-system-s3fs/routines/067002-FCON/README.md`) to -1, which
gives 0, and for access codes 5 and 11B to the entry's bytes - 1. More than 25 other places in S3FS store into block word 17B, or into the
pair 17B-20B, and a few store into 20B alone (for example 037231, 066166, 072145, 073011, 076147, 101015, 102562,
133410, 135425). What these stores do was not read, so the answer for a file opened with another access code is [OPEN].

- Errors: **132B** when the file-number look-up (072033, link 072070) gives A = 0 and D = 0, and **133B** when
  block word 3 bit 14 is set (072044-072047). Their names were not looked up.

## Example: how F32-EXTR uses it [I]

The MON 62 wrapper at 050011 in the program stores A and D as a double word into the argument (050022-050032; with bit 12 of the
argument word set, D only). The caller (027475-027546) then works out the last block and the bytes in it from that
double word.

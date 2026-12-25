# 62B GetBytesInFile: where the answer goes and what it is (L07)

Read 2026-12-25 in `../../006-S3FS.dis`. [V] read in the bytes, [I] inferred.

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
`RADD AD1 0 DD`, `RADD ADC CLD SA DA`) and returns that.
In SOFT (`../../file-system-s3fs/routines/067002-FCON/README.md`), words 17B-20B are set to -1 at open, and for
access codes 5 and 11B to the entry's bytes - 1.
[I] So 62B gives "highest byte number + 1", which is the byte count, with a file that is open with nothing in that
word giving 0.
- Errors: **132B** when the file-number look-up (072033, link 072070) gives A = 0 and D = 0, and **133B** when
  block word 3 bit 14 is set (072044-072047). Their names were not looked up.

## Against sintranx m10, F32-EXTR #207 [V, `~/mlow-keep/f32-m10-monlog.txt`]

In: A=047456B D=050011B T=000101B X=030064B. Out: **A=000000B D=001536B** (862 bytes), T and X unchanged, skip.
That is the SINTRAN layout: high word in A, low word in D, T and X kept. Whether 862 is the right number for that
file is not checked; it depends on the file's open mode, because words 17B-20B are -1 (giving 0) unless the open
copied the byte count into them [I].

## How F32-EXTR uses it [I, from MON lane low's listing ~/mlow-f32.asm]

The MON 62 wrapper 050011 stores A and D as a double word into the argument (050022-050032; with bit 12 of the
argument word set, D only). The caller (027475-027546) then works out the last block and the bytes in it from that
double word.

## Correction, same day [V]

Words 17B-20B are not only set at open. More than 25 other places in S3FS store into block word 17B, or into the
pair 17B-20B, and a few store into 20B alone (for example 037231, 066166, 072145, 073011, 076147, 101015, 102562,
133410, 135425). So "0 unless the open was access code 5 or 11B" above is NOT VALIDATED. What these stores
do, and which ones a sequential open with access code 3 passes through before 62B, was not read. The value after
an access-3 open is [OPEN].

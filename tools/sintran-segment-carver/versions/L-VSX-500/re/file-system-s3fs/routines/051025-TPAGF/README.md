# TPAGF 051025B - is a page used in the bit file?

S3FS (segment 006, L07), 051025B-051117B.

In: T = directory index, A,D = disc page. Out (+1): A = 1 if the page's bit is set (used), 0 if
clear (free). +0 = error from `RBFBL`/`WBFBL`.

Same bit-file buffer and addressing as `RLPAG` (word page/16 of the bit file, bit page AND 17B,
LSB = bit 0): the page>>4 split (051032B-051034B, `SAD ZIN 14` octal = 12), the 16-word group
check against buffer word 1 (051042B-051057B), then it builds `BSKP ZRO <bit> DT` (175006B +
bit*8, word 051115B) and runs it with `EXR`; when the bit is 1 the `MIN ,B 2` is not skipped
(051066B-051074B).

Pseudo code:

```c
int TPAGF(word dir, dword page, word *used)
{
    word w = page >> 4;
    word *bb = FBFBU(dir);  XLOCK(bb[2]);
    if ((w >> 4) != bb[1] && !(bb[1] == 0177777 ? RBFBL(dir) : WBFBL(dir)))
        { /* 051103: A = error */ return ERROR(A); }   /* note: no XUNLO on this path, 051103-051104 */
    *used = (bb[4 + (w & 017)] >> (page & 017)) & 1;
    XUNLO(bb[2]);
    return SUCCESS;
}
```

Callers: `ALNVE`, `CRNVE`, `DEPO`, `EXFIL`, `RETDI` - the same callers as `ALPAG`, so it is the
"is this page free" test before a named page is taken.

NOT VALIDATED: the missing unlock on the error path (051103B jumps to the exit without `XUNLO`)
is read from the bytes; whether `RBFBL`/`WBFBL` unlock on error themselves is not read.

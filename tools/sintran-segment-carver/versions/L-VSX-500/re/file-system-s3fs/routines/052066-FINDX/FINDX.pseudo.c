/*
 * FINDX 052066B - look up 8 page addresses of a file, from page K on (S3FS, L07).
 * Span: 052066B-052162B, and on under the label PRKEY (052163B-052500B), which is
 * FINDX's own code, not a routine of its own. Read address by address from
 * FINDX.ASM and ../052163-PRKEY/PRKEY.ASM.
 *
 * In:  T = directory index (frame ,B1)
 *      A,D = the file's 32-bit pointer word pair (,B2 ,B3), as in the master block:
 *            bits 15-14 of A = kind: 00 contiguous, 01 indexed, 1x sub-indexed
 *      X -> a double word K = page number inside the file; the answer goes to X+2.
 * Out: return +2: out[0..7] = disc addresses of pages K..K+7, and at least one is not 0
 *      return +1: none of the 8 exists. A,D = 0,n where n = the page number (rounded down
 *                 to 8) of the next page that does exist, searched to the end of the
 *                 index page or sub-index page; A,D = -1,-1 if there is none there.
 *                 (Contiguous file with pointer 0: A,D = 4,0.)
 *      return +0: error from RBLOC (A = error number).
 * Constants: 052300B = 2000B (one page = 1024 words), 052301B/052466B = 377B,
 *            052304B/052477B = 177770B, 052471B = 1776B, 052476B = 1777B.
 */
int FINDX(word dir, dword ptr, dword *kp)
{
    dword *out = kp + 1;                         /* 052077-052100 AAX 2 */
    dword k2 = *kp << 1;                         /* 052074-052076: K*2 = word offset of a 2-word pointer */
    SETBL(out, 16, 0);                           /* 052101-052103: clear 16 words */

    if (ptr.hi & 0100000) goto subindexed;       /* 052106-052107 -> 052306 */
    if (ptr.hi & 0040000) goto indexed;          /* 052110-052111 -> 052160 */

    /* contiguous  052112-052146 */
    if (ptr == 0) { RET_A_D(4, 0); return 1; }   /* 052112-052120 */
    for (int i = 0; i < 8; i++)                  /* 052124-052146 */
        out[i] = ptr + (k2 >> 1) + i;            /* first page + K + i */
    return 2;                                    /* 052147-052150 */

indexed:                                         /* 052160 */
    if ((short)(k2.lo - 02000) >= 0)             /* 052160-052162: K must be < 512 (one index page) */
        { RET_A_D(-1, -1); return 1; }           /* 052163-052166 (under the PRKEY label) */
    word *pg;
    if (!RBLOC(dir, ptr with hi AND 0377, &pg)) return ERROR(A);   /* 052167-052172 */
    word *end = pg + 02000;                      /* 052174-052176 */
    dword *p = (dword *)(pg + k2.lo);            /* 052177-052203 */
    int n = 0;
    for (int i = 0; i < 8; i++, p++)             /* 052204-052235 */
        if ((out[i] = *p) != 0) n++;
    if (n == 0) {                                /* 052236-052237 */
        /* search on for the next used pointer  052240-052273 */
        for (int j = 8; ; j++, p++) {
            if (p >= end) { RET_A_D(-1, -1); break; }  /* 052242-052256 */
            if (*p != 0) { RET_A_D(0, j & 0177770); break; } /* 052267-052273 (counter is K-relative, NOT VALIDATED whether it adds K) */
        }
        RELBU(pg); return 1;                     /* 052275-052277 */
    }
    RELBU(pg); return 2;                         /* 052274-052277 */

subindexed:                                      /* 052306 */
    word *sp;
    if (!RBLOC(dir, ptr with hi AND 0377, &sp)) return ERROR(A);   /* 052306-052310 */
    word *send = sp + 02000;                     /* 052312-052314 */
    dword *ip = (dword *)(sp + (((k2 << 7) >> 16) & 01776));   /* 052315-052321: entry K/512 */
    if (*ip == 0) {                              /* 052322-052325 */
        /* no index page for K: search the sub-index for the next one  052326-052361 */
        /* A,D = pages from K's index page to the next used one, or -1,-1 at the page end */
        RELBU(sp); return 1;                     /* 052362-052364 */
    }
    RELBU(sp);                                   /* 052366-052367 */
    if (!RBLOC(dir, *ip with hi AND 0377, &pg)) return ERROR(A);   /* 052370-052373 */
    p = (dword *)(pg + (k2.lo & 01777));         /* 052375-052401: K mod 512 */
    /* then exactly as in "indexed": 8 pointers, n counts the non-zero ones,
       +2 if n > 0, else search on to the page end and return +1   052405-052463 */
}

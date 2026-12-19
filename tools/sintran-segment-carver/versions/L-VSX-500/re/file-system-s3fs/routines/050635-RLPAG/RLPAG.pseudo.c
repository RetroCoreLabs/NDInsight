/*
 * ALPAG 050627B / XRLPA 050632B / RLPAG 050635B - mark one disc page used or free in the
 * bit file (S3FS, L07). One body at 050637B-051024B. Read address by address from
 * RLPAG.ASM, ../050627-ALPAG/ALPAG.ASM, ../050632-XRLPA/XRLPA.ASM.
 *
 * Doors (status bits K and M, kept in bit 0 and bit 1 of ,B11 at 050644B-050652B):
 *   ALPAG  K=1 M=1  mark the page USED
 *   XRLPA  K=0 M=1  mark the page FREE, never clear its contents
 *   RLPAG  K=0 M=0  mark the page FREE, and write zeros over it if EXSEC bit 3 is set
 * In: T = directory index, A,D = disc page address. Out: +1 success, +0 error (A).
 * Constants: 051005B = 140000B, 051010B = 2000B, 051017B = 17B, 051020B = 4,
 *            051021B = 176206B (the instruction BSTA 0 DT), 051006B -> 004266B (EXSEC).
 */
int ALPAG_RLPAG(int used /*K*/, int noclear /*M*/, word dir, dword page)
{
    dword size;
    if (!GSIZE(dir, &size)) return ERROR(A);               /* 050653-050655 */
    if ((long)(size - 1 - page) < 0                         /* 050656-050666 */
        || (page.hi & 0140000) != 0)                        /* 050667-050671 */
        return ERROR(0100);                                 /* 050672: page outside the disc */

    if (!noclear && (EXSEC & (1 << 3))) {                   /* 050674-050701, cell 004266B */
        word *buf = GDEVB(dir, page);                       /* 050702-050705 */
        SETBL(buf, 02000, 0);                               /* 050706-050711: 1024 zero words */
        if (!WBLOC(dir, buf)) return ERROR(A);              /* 050712-050715 */
    }

    word w = (page << 12).hi;                               /* 050716-050720: SAD ZIN 14 (octal) = page >> 4 */
    word *bb = FBFBU(dir);                                  /* 050721-050723: bit-file buffer of this directory */
    XLOCK(bb[2]);                                           /* 050724-050725 */
    if ((w >> 4) != bb[1]) {                                /* 050726-050732: buffer holds 16 bit-file words */
        int ok = (bb[1] == 0177777)                         /* 050733-050735: buffer empty? */
                 ? RBFBL(dir)                               /* 050741: just read */
                 : WBFBL(dir);                              /* 050737: write the old one back, then read */
        if (!ok) { XUNLO(bb[2]); return ERROR(A); }         /* 050773-050777 */
    }
    word *bw = &bb[4 + (w & 017)];                          /* 050744-050752 */
    set_bit(bw, page.lo & 017, used);                       /* 050753-050761: built BSTA <bit> DT + EXR */
    XUNLO(bb[2]);                                           /* 050762-050764 */
    CL1DB(dir, page);                                       /* 050765-050767 */
    return SUCCESS;                                         /* 050770 */
}

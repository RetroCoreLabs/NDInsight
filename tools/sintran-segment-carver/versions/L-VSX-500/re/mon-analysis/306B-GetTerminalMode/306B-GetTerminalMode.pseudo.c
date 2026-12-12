/*
 * MON 306B GTMOD (GetTerminalMode) - worker GTMOD 046716B, 025-S3IRPIT, SINTRAN III L07.
 * From the carved bytes (306B-GetTerminalMode.ASM). Frame: ZTREG = B+11B (caller's T),
 * ZAREG = B+12B (caller's A), ZPREG = B+7 (MIN = skip return).
 */
u16 mon306_gtmod(struct frame *b)
{
    get0(b);                                         /* 046716 */
    u16 dfa, dfd;
    gztre(b, &dfa, &dfd);    /* 046717 GZTRE 044276B; device from T. Its non-skip return lands
                              * on 046720 RAND 0 0 (does nothing) and falls into 046721, the
                              * same place as the skip return. */
    if (dfa == 0) { b->zareg = 033; return 0; }      /* 046724-046726 */
    u16 w3 = dfword(dfa, 3);
    if (!(w3 & (1 << 5)) && !(w3 & (1 << 4))) { b->zareg = 0240; return 0; } /* 046730-046736 */

    u16 r = 0;
    if (xgtdf(dfa, DFLAG) & (1 << 013)) r |= 1;      /* 5CAPITAL */
    if (xgtdf(dfa, TINFO) & (1 << 007)) r |= 2;      /* 5CRDLY */
    if (xgtdf(dfa, FLAGB) & (1 << 005)) r |= 010;    /* 5LBLOG */
    if (xgtdf(dfd, SCREEN) != 0)        r |= 4;      /* stop on full page, D-datafield */

    b->zareg = r;                                    /* 046777 */
    b->zpreg++;                                      /* 047000 MIN ,B 7: skip return */
    return r;
}

/*
 * MON 52B TERMO (TerminalMode) - worker MTERM 046535B, 025-S3IRPIT (RPIT image), SINTRAN III L07.
 * Every step is read from the carved bytes (see 52B-TerminalMode.ASM); names in [] are symbol
 * values that match, not labels proven for this code.
 *
 * Caller frame on the monitor-call level (B-relative): D0 = B+20B, D1 = B+21B (filled by GET2),
 * ZAREG = B+12B (the caller's A on return), ZPREG = B+7 (P; MIN ZPREG = skip return - NOT done here).
 */
typedef unsigned short u16;

/* datafield word offsets (SYMBOL-1-LIST) */
#define DFLAG  0177766 /* -12B */
#define TINFO  0177733 /* -45B */
#define SCREEN 0177770 /* -10B, [SCREE] */
#define FLAGB  0000042
#define BIT_CAPITAL 013 /* 5CAPI */
#define BIT_CRDLY   007 /* 5CRDL */
#define BIT_LBLOG   005 /* 5LBLO, only in the unreached block */

void mon52_mterm(struct frame *b)
{
    get2(b);                                   /* 046535 JPL I -> GET2 000370 */
    u16 dev = b->d0, mode = b->d1;

    if ((dev & 0177700) == 0100) { b->zareg = 2;    return; } /* 046536-046542, 046676 */
    if ((short)mode < 0 || mode > 017) { b->zareg = 0201; return; } /* 046545-046551, 046674 */

    /* 046552-046565: own-terminal substitution for a background program, device 1 only */
    if (mem[BACKG /*004004*/] != 0 && dfword(BFIEL /*144200*/, -0103) == 0 && dev == 1)
        dev = dfword(BFIEL, -0147);            /* [XTTNO] - name INFERRED from value */

    u16 dfa, dfd;
    logph(dev, &dfa, &dfd);                    /* 046566 JPL I -> LOGPH 010376: A, D */
    if (dfa == 0 || dfd == 0) { b->zareg = 0174; return; } /* 046567-046572, 046700 */

    mmask(dfa, DFLAG, BIT_CAPITAL, mode & 1);  /* 046577-046610 */
    mmask(dfa, TINFO, BIT_CRDLY,  mode & 2);   /* 046622-046633 */
    xstdf(dfd, SCREEN, (mode & 4) ? 1 : 0);    /* 046634-046644: whole word, D-datafield */
    /* 046645 JMP -> 046660: the FLAGB bit 5 block (mode & 010) at 046646-046657 is
     * never reached in L07. MON 52B does NOT change bit 10B's datafield bit. */

    if (dfword(dfa, 3) & (1 << 4)) {           /* 046660-046661 */
        xiswt(mode);                           /* XISWT/2 017622B */
        bmtmod(dfa, b);                        /* BMTMOD 120264B: tell the TAD (RP-P2-TAD.NPL) */
    }
    b->zareg = 0;                              /* 046672 STZ ,B 12 */
    return;                                    /* 046673 JMP I -> RET 010341, no skip */
}

/* MMASK 004545B (commoncode): under IOF, word := (word AND a) OR d; the caller arms
 * a = -1, d = 0, then sets the bit in d (BSET ONE .. DD) or clears it in a (BSET ZRO .. DA). */

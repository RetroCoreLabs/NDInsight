/*
 * MON 347B and MON 230B (MGDAE 047072B), MON 227B (MSDAE 047070B) - SINTRAN III L07,
 * 025-S3IRPIT. From the carved bytes (347B-GetEscLocalChars.ASM).
 * Frame: ZTREG = B+11B (caller's T), ZAREG = B+12B (caller's A).
 * CESCP = datafield word -16B: left byte the local character, right byte the escape
 * character (byte split from ndmonlib/NDInsight 227B YAML lane-2 rows; the CSDAE source
 * sends CESCP AND 377B, the right byte, to a TAD).
 */
#define CESCP 0177762 /* -16B */

static int fdata(struct frame *b, u16 *df)    /* 044327B */
{
    get0(b);
    if (mem[BACKG] != 0) { *df = dfword(BFIEL, -0146); return 1; } /* bank T = BFIEL[-103B] */
    u16 dev = b->ztreg;
    if ((dev & 0177700) == 0100) return 0;    /* back to the program, A untouched, no skip */
    u16 a, d; logph(dev, &a, &d);
    if (a == 0) return 0;
    if (!(dfword(a, 3) & (1 << 013))) return 0;
    *df = xsetb(a);                           /* 004046B */
    return 1;
}

void mon_esc_local_chars(struct frame *b, int set /* 227B: 1; 230B, 347B: 0 */)
{
    u16 df;
    if (!fdata(b, &df)) return;               /* RET: caller's registers as they were */
    if (set) {
        dfstore(df, CESCP, b->zareg);         /* 047076-047077 */
        if (dfword(df, 3) & (1 << 4)) { xista(); cmsdae(df, b); } /* tell the TAD */
    } else {
        b->zareg = dfword(df, CESCP);         /* 047110-047111 */
    }
    /* 047112 JMP I -> RET: no skip return */
}

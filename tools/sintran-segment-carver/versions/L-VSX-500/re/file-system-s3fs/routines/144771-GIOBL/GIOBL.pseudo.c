/*
 * GIOBL 144771B  (GIVE-OBJECT-BLOCKS)  and  TAOBL 144767B  (TAKE-OBJECT-BLOCKS)
 * SINTRAN III L07, segment 006-S3FS. One body, two entries.
 * Read instruction by instruction from GIOBL.ASM (144767B-145213B). Every line below
 * names the address it comes from. Names of called routines are FILSYS-SYMBOLS labels;
 * what those routines do is NOT VALIDATED unless the callee has its own README.
 *
 * Calling convention (read in SPUSH 003752B / SPOP 003776B, resident commoncode):
 *   frame[0]=X  frame[1]=T  frame[2]=A  frame[3]=D  frame[4]=return link  frame[5]=old B
 *   SPOP reloads T,A,D,X from frame[0..3] and returns to frame[4].
 *   Return to link+0 = error (A = error number), link+1 = success ("MIN ,B 4").
 * Error numbers are octal. Their texts are NOT VALIDATED.
 */

typedef unsigned short word;

int GIOBL_TAOBL(int take /* status bit K: TAOBL sets it 144767, GIOBL clears it 144771 */,
                word A, word D, word T)
{
    word take_flag = take ? 1 : 0;                /* ,B35  144777-145004 */
    word user_a, dir_t, n;
    word *u;                                       /* user buffer from RUSER */
    word max0, alloc0;                             /* zero-based nibbles of entry word 27B */

    /* 145005: parse "(directory:)user" from the command line. Returns T and A. */
    if (!COLUN(&dir_t, &user_a))                  /* 145006 error -> return A */
        return ERROR(A);
    /* ,B36 = T (directory), ,B6 = A (user)       145007-145010 */

    word flags;
    if (!GNFLA(&flags))                            /* 145011, 145012 error */
        return ERROR(A);
    if (flags & (1 << 3))                          /* 145013 BSKP ONE 30 DA */
        return ERROR(03212);                       /* 145015 LDA 154 -> word 145171 = 003212 */
    if (!(flags & (1 << 13)))                      /* 145017 BSKP ZRO 150 DA */
        if (!TUSSY())                              /* 145021: a rights test, NOT VALIDATED which */
            return ERROR(A);

    /* 145023: ask for / read the count. A = 044633B = the DNOBL parameter descriptor. */
    word hi, lo;
    if (!CLPAR(DNOBL, &hi, &lo))                   /* 145024, error 145025 */
        return ERROR(A);
    if (hi != 0 || (short)lo > 017)                /* 145026 JAF, 145027-145030 SKP IF T<D */
        return ERROR(0174);                        /* 145032 */
    n = lo;                                        /* ,B37  145035-145036 */

    if (!RUSER(dir_t, user_a, &u))                 /* 145041 read user entry into buffer u */
        return ERROR(A);
    /* u+25B is the 32-word copy of the user entry (read in RUSER 053337-053342),
     * so u[054] is entry word 27B = bytes 46-47 on the disc. */
    max0   = u[054] >> 4;                          /* 145043-145044 the WHOLE word shifted: byte 46 is included */
    alloc0 = u[054] & 017;                         /* 145061 / 145072, mask word 145177 = 000017 */

    if (take_flag == 0) {                          /* ---- GIVE  145046-145063 ---- */
        word m = max0 + n;                         /* 145050 */
        if ((short)m > 017) {                      /* 145051-145052: more than 16 blocks */
            RUSEB();                               /* 145207 */
            return ERROR(0210);                    /* 145054 LDA 122 -> word 145176 = 000210 */
        }
        u[054] = (m << 4) + alloc0;                /* 145056-145062, store 145154 */
    } else {                                       /* ---- TAKE  145064-145153 ---- */
        short m = max0 - n;                        /* 145064 */
        if (m < 0) { RUSEB(); return ERROR(0174); }/* 145065-145067 */
        /* Every block ABOVE the new maximum must be empty; then it is dropped. */
        while (m < alloc0) {                       /* 145075-145100 SKP IF newmax < alloc */
            /* 145101-145110: page number in the object file of the block:
             * alloc0 * 2^11 + user * 2^3 (SAD ZIN 13 and SHT ZIN 3: shift counts are OCTAL) */
            unsigned long key = ((unsigned long)alloc0 << 11) + ((unsigned long)user_a << 3);
            if (!GDDRT(dir_t, 015))                /* 145111-145113: A,D := the object file pointer (directory field 15B) */
                { RUSEB(); return ERROR(A); }
            switch (FINDX(&key, /*out*/ &frame_B15[0]))   /* 145115-145121, X = B+13 */
            {
            case 0: RUSEB(); return ERROR(A);      /* 145120 */
            case 1: break;                         /* 145121 -> 145144: none of the 8 pages exists: block empty */
            case 2:                                /* 145122: FINDX gave the 8 page addresses at ,B15; FINDX
                                                    * only answers +2 when one is not 0, so this always ends in 52B */
                for (int k = 0; k <= 7; k++)       /* 145124-145143 */
                    if (dword(frame_B15, k) != 0)
                        { RUSEB(); return ERROR(052); }   /* 145135 SAA 52: block not empty */
            }
            alloc0--;                              /* 145144-145146 */
        }
        u[054] = ((word)m << 4) + alloc0;          /* 145150-145154 */
    }

    if (!WUSER(dir_t, user_a))                     /* 145155-145157 write the user entry back */
        return ERROR(A);                           /* 145160 -> 145211 */
    return SUCCESS;                                /* 145161 MIN ,B 4 ; 145163 SPOP */
}

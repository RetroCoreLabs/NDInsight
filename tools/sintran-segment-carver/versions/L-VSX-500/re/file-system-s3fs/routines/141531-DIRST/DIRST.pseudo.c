/* DIRST 141531B - DIRECTORY-STATISTICS, the counting part (141642B-142036B) and the print
 * (142366B-142517B). Read from DIRST.ASM; see README.md. B-relative names are the routine's
 * local words. The parameter reading, the questions and the error exits are not in here (not
 * read yet). */

void dirst_one_directory(int dir)               /* B61 = dir */
{
    word entry[030];                            /* 141642B-141654B: COPYB of the directory's record, B62 */
    copyb(directory_record(dir), entry, 030);

    dword size = gsize(dir);                    /* 141665B: B52/B53 */
    dword bitptr = gddrt(dir, 021);             /* 141712B: B67, field 21B = the bit file pointer */

    dword run = 0, longest = 0, unused = 0;     /* B50, B46, B56 (141700B-141707B) */
    int last_block = blocks_of(size);           /* 141715B-141722B: B71 */

    for (int blk = 0; ; blk++) {                /* B72 */
        word *buf = rbloc(dir, bitptr + blk);   /* 141731B: B75 */
        int bits = (blk == last_block) ? (size_lo & 037777) : 040000; /* B76, 141736B-141746B */
        for (int i = 0; i < bits; i++) {        /* B74, 141747B-142014B */
            word w = buf[i >> 4];
            if (bit(w, i & 017) == 0) {         /* EXR of BSKP ONE n DT */
                unused++;
                run++;
            } else {
                if (run > longest) longest = run;
                run = 0;
            }
        }
        relbu(buf);                             /* 142016B */
        if (blk == last_block) break;           /* 142017B-142024B */
    }
    if (run > longest) longest = run;           /* 142025B-142036B */

    /* print, 142063B on: "DIR INDEX n : device UNIT u : name", the status line, then */
    print("      ");                            /* CLEAS */
    ddeci(dword_at(entry, 023));                /* 142414B: field 23B-24B, unreserved */
    print(" PAGES UNRESERVED AND ");
    ddeci(unused);                              /* 142433B */
    print(" PAGES UNUSED OUT OF ");
    ddeci(size);                                /* 142451B */
    print(" PAGES\r\n");
    print("      MAXIMUM UNUSED CONTIGUOUS AREA ON DIRECTORY ");
    ddeci(longest);                             /* 142511B */
    print(" PAGES\r\n");
}

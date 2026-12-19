/*
 * COBJE 061502B - create an object entry (S3FS, L07). From COBJE.ASM, address by address.
 * Entry word n = object buffer word 026+n (ROBJE copies the entry to buffer+26B, 055700B).
 */
int COBJE(word dir, word user, const char *name /* D */)
{
    word *u;
    GUSEN(...);                                            /* 061512-061516 */
    if (!RUSER(dir, user, &u)) return ERROR(A);            /* 061517-061520 */
    word max0 = u[054] >> 4;                               /* 061521-061524 ,B24 */
    word alloc0 = u[054] & 017;                            /* 061525-061527 ,B25 (mask word 061556 = 17) */
    RUSEB();                                               /* 061530 */
    word t = GMUSI();                                      /* 061531-061534 */
    if (!RUSER(t >> 8 /* directory */, t & 0377 /* user, mask 061561 */, &u)) return ERROR(A);  /* 061535-061542 */
    word access = u[051];                                  /* 061543-061544 ,B17 */
    RUSEB();                                               /* 061545 */

    for (word block = 0; block <= max0; block++)           /* 061546-061565, 061710-061713 */
        for (word e = 0; e <= 0377; e++) {                 /* 061566-061573, 061704-061707 */
            word index = (user << 8) + e;                  /* 061574-061600 */
            word *ob;
            if (!ROBJE(dir, block, index, &ob)) return ERROR(A);   /* 061601-061603 */
            if (ob[026] & 0100000) continue;               /* 061605-061611: in use (ROBJB = release) */
            SETBL(ob + 026, 040, 0);                       /* 061612-061617 */
            ob[026] |= 0100000;                            /* 061620-061623 */
            COPYS(name, ob + 027, 020);                    /* 061624-061630: 16 characters */
            COPYS(type, ob + 037, 4);                      /* 061631-061635 (offsets 37B from word 061726) */
            ob[041] = ob[042] = index;                     /* 061636-061641 */
            ob[044] = block << 12;                         /* 061642-061644 */
            ob[043] = access;                              /* 061645-061646 */
            dword_store(ob + 052, GDATE());                /* 061647-061650 */
            ob[047] = index;                               /* 061651-061652 */
            dword_store(ob + 062, -1);                     /* 061653-061655 */
            if (!WOBJE(dir, block, index)) return ERROR(A);        /* 061656-061661 */
            if (alloc0 < block) {                          /* 061662-061664 */
                if (!RUSER(dir, user, &u)) return ERROR(A);         /* 061665-061667 */
                u[054] = (u[054] & 0360) + block;          /* 061670-061673, mask word 061732 = 360 */
                if (!WUSER(dir, user)) return ERROR(A);    /* 061674-061676 */
            }
            RETURN_A_D(block, index); return SUCCESS;      /* 061677-061701 */
        }
    return ERROR(077);                                     /* 061714: too many files */
}

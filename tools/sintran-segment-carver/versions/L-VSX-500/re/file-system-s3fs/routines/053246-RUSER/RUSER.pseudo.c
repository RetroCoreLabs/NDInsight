/*
 * RUSER 053246B - read user entry (S3FS, L07). From RUSER.ASM, address by address.
 * Convention: see ../../README.md (SPUSH / SPOP, link+0 = error, link+1 = success).
 */
int RUSER(word dir /*T*/, word user /*A*/, word **out_buf /*X*/)
{
    word *b = FUSEB();                         /* 053253 */
    XLOCK(b[0]);                               /* 053255-053256 */
    if (b[1] != dir) {                         /* 053257-053262 */
        b[1] = 0177777; b[2] = 0177777;        /* 053263-053265 */
        if (!GDDRT(dir, 017)) goto fail;       /* 053266-053270, X = 17 from 053372 */
        b[3] = 0; b[4] = 0;                    /* 053271-053276 */
        if (!RINDX(dir, &b[3])) goto fail;     /* 053277-053300 */
    }
    if (b[2] != user) {                        /* 053302-053305 */
        b[2] = 0177777;                        /* 053306-053307 */
        word page = user >> 5;                 /* 053310 */
        if (page > 7) ERRFATAL();              /* 053311-053314 */
        unsigned long addr = dword(&b[5 + 2 * page]);   /* 053315-053321 */
        if (addr == 0) {
            b[025] = 0;                        /* 053356-053357: no entry */
        } else {
            word *p;
            if (!RBLOC(dir, addr with high word AND 0377, &p)) goto fail;  /* 053325-053330, mask word 053400 = 377 */
            COPYB(p + ((user & 037) << 5), &b[025], 040); /* 053331-053342 */
            RELBU(p);                          /* 053343-053344 */
        }
    }
    b[1] = dir; b[2] = user;                   /* 053346-053353 */
    *out_buf = b;
    return SUCCESS;                            /* 053345 MIN ,B 4 */
fail:
    XUNLO(b[0]);                               /* 053361-053364 */
    return ERROR(A);
}

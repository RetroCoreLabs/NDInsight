/*
 * MON 315B LAMUFunction - worker MLAMU 064224B, 025-S3IRPIT, SINTRAN III L07.
 * Entry, checks and dispatch only (315B-LAMUFunction.ASM). The function bodies are not
 * carved yet: an emulator must not invent them from this file.
 */
static const u16 mlamu_jump[015] = {   /* 064315B-064330B, index = function code */
    0,      0064444, 0065035, 0064532, 0064666, 0065153, 0065153,
    0065517, 0065536, 0065324, 0065554, 0065610, 0064331 /* 14B: error 174B */
};

void mon315_mlamu(struct frame *b)
{
    get4(b);                                          /* D0..D3 = B+20B..B+23B */
    u16 fn = b->d0;
    if (fn == 0 || fn > 014) { b->zareg = 0174; goto out; }

    int check = 1;
    if (fn == 010) check = 0;                         /* get information */
    else if (fn == 3 || fn == 4) check = (b->d2 != 0);
    if (check) {
        int privileged = (mem[BACKG] != 0) && ((short)mem[0144037] >= 1); /* names not resolved */
        if (!privileged && (frame_word(b, 017) & 3)) { b->zareg = 025; goto out; }
    }
    if (fn == 014) { b->zareg = 0174; goto out; }
    run_body(mlamu_jump[fn], b);                      /* NOT CARVED */
out:
    brele();                                          /* 064414 BRELE 010610B */
    /* RETST 010331B */
}

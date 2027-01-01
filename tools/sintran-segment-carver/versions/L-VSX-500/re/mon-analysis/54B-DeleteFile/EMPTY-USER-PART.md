# MON 54B DeleteFile with an empty user part, "()NAME"

An empty pair of brackets in a file name means the logged-in user, the same as no brackets at all. It is not an error. This page shows
the code that decides it. The program XCOM-L02 makes such a call: 54B on `()X-COM-36:SAVE`.

[V] = read in the bytes or measured. [I] = read from the code, not measured. [OPEN] = not known.

## The path from 54B to the name split

| Step | Address | What | Mark |
|---|---|---|---|
| 1 | 106063 MDLFI | mode 0 is stored in ,B 123; the mode-0 worker is through the link cell 106204 = 120067 MODLF | [V] (README of this folder) |
| 2 | 120130 in MODLF | `JPL I 73` through 120223, which holds 057173 = GFILI (FILSYS-SYMBOLS) | [V] bytes of 006-S3FS |
| 3 | 057203 in GFILI | `JPL I 152` to SEPOB 056645 | [V] (segments-ref/006-S3FS/GFILI-COMPLETE-CARVE.md) |
| 4 | SEPOB -> SEPPA 042440 | takes the leading "(...)" off; an empty "()" is accepted | [V] |

That MODLF's branch to 120130 is the one taken for a plain delete was not followed word by word: [I].

## What SEPOB does with "()" (056750-056773)

```
056750 SAT 47 / SKP IF DA EQL ST   ; first byte of the directory part an apostrophe (empty)?
056753 LDA I -> CUSER(146274)      ; STA ,B 52
056755 LDA ,B 53 / SAT 47 / SKP    ; user part also empty?  (else 056774: directory only)
056761 LDT I -> USDI(146275)       ; STT ,B 50
056763 LDA I -> USNO(146276)       ; STA ,B 51
056765 JPL I -> GDIRT 050124, with LOCK/UNLOC (010500/010506) round it
```

Both parts empty: the logged-in user's own CUSER, USDI and USNO are taken, and no error is
given [V bytes; the names of ,B 50-53 are I].

This agrees with what was seen on SINTRAN III L on the nd100x emulator for 70B: `LIST-FILE ()M70LF,,` listed the logged-in user's
own files. For 54B itself `()` has not been measured.

So for 54B with `()X-COM-36:SAVE` the code gives the same answers as for `X-COM-36:SAVE` [I]:
- the file is there and may be deleted: the skip return;
- it is not there: P+1, A 056B NO SUCH FILE NAME (the 54B answer seen for a missing file).

## The number in X-COM-nn

The number follows the terminal: `(SYSTEM)X-COM-1:MODE` and `X-COM-1:SAVE` at terminal 1, `(SYSTEM)X-COM-050:MODE` at terminal 50,
`()X-COM-36:SAVE` and `(SYSTEM)X-COM-036:MODE` at terminal 36. The digits differ between programs (`1`, `050`, `36`/`036`): each
program writes the number its own way. Which monitor call gives the program the number was not read [OPEN].

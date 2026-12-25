# 54B DeleteFile: the empty user part "()" and the X-COM-nn name

Why: XCOM-L02 (installer start program) calls 54B DeleteFile on `()X-COM-36:SAVE`. The program
stops there under sintranx, because ndmonlib stops "an empty user name (not measured)".

[V] = read in the bytes or measured. [I] = read from the code, not measured. [OPEN] = not known.

## The path from 54B to the name split

| Step | Address | What | Mark |
|---|---|---|---|
| 1 | 106063 MDLFI | mode 0 is stored in ,B 123; the mode-0 worker is through the link cell 106204 = 120067 MODLF | [V] (README of this folder) |
| 2 | 120130 in MODLF | `JPL I 73` through 120223, which holds 057173 = GFILI (FILSYS-SYMBOLS) | [V] bytes of 006-S3FS |
| 3 | 057203 in GFILI | `JPL I 152` to SEPOB 056645 | [V] (segments-ref/006-S3FS/GFILI-COMPLETE-CARVE.md) |
| 4 | SEPOB -> SEPPA 042440 | takes the leading "(...)" off; an empty "()" is accepted | [V] by MON lane high (ndmonlib BUGS.md, "Where the 50B way splits") |

That MODLF's branch to 120130 is the one taken for a plain delete was not followed word by word: [I].

## What SEPOB does with "()" (056750-056773, read here)

```
056750 SAT 47 / SKP IF DA EQL ST   ; first byte of the directory part an apostrophe (empty)?
056753 LDA I -> CUSER(146274)      ; STA ,B 52
056755 LDA ,B 53 / SAT 47 / SKP    ; user part also empty?  (else 056774: directory only)
056761 LDT I -> USDI(146275)       ; STT ,B 50
056763 LDA I -> USNO(146276)       ; STA ,B 51
056765 JPL I -> GDIRT 050124, with LOCK/UNLOC (010500/010506) round it
```

Both parts empty: the logged-in user's own CUSER, USDI and USNO are taken, and no error is
given [V bytes; the names of ,B 50-53 are I]. So `()NAME` means the own user, the same as no
brackets at all. It is not an error.

This agrees with lane 2 for 70B: `LIST-FILE ()M70LF,,` listed the logged-in user's own files
(nd-lang docs/measurements/moncall-70b-list-files-find-file-lane2-2026-12-22.md, row 04). For 54B
itself `()` has not been measured.

So for 54B with `()X-COM-36:SAVE` the code gives the same answers as for `X-COM-36:SAVE` [I]:
- the file is there and may be deleted: the skip return;
- it is not there: P+1, A 056B NO SUCH FILE NAME (the 54B answer measured on lane 2 for a
  missing file, nd-lang moncall-54b-nd100-2026-12-09.md).

## Where "36" comes from

Not carved in XCOM-L02 [OPEN]. What is measured is that the number follows the terminal:

| Machine | Terminal | Name | Source |
|---|---|---|---|
| lane 2 (ADA install) | 1 | `(SYSTEM)X-COM-1:MODE`, `X-COM-1:SAVE` | nd-lang ada-install-2026-12-01.md |
| test system, UE-INST-C07 | 50 | `(SYSTEM)X-COM-050:MODE` | nd-lang 215b-access-2026-12-18.md |
| sintranx | 36 | `()X-COM-36:SAVE`, `(SYSTEM)X-COM-036:MODE` | sintranx-b2-sweep-2026-12-19.md, ndmonlib BUGS.md |

The digits differ between programs (`1`, `050`, `36`/`036`): each program writes the number its
own way. Which MON call gives the program the number was not read [OPEN].

## Prediction for MON lane low's boot-8a XCOM-L02 row (lane 2, terminal 1)

All [I]:
- XCOM-L02 asks 54B to delete `()X-COM-1:SAVE` (the digits as `1` is NOT VALIDATED).
- If the first file listing shows `X-COM-1:SAVE` for the logged-in user, it is deleted (skip
  return) and the second listing no longer shows it.
- If it is not there, 54B answers 056B at P+1. What XCOM-L02 does next with 056B is [OPEN].
- No "user" error (046B or 047B) from the `()`.

## What this means for ndmonlib (not changed here)

ndmonlib's name split stops on `()`. By the code above, `()` with nothing in it is the own user,
as ndmonlib already does for 70B (src/support/mon_command_line.c, the `()NAME` case).

# GSIZE 037101B - size of a directory's disc, in pages

S3FS (segment 006, L07), 037101B-037156B.

In: T = directory. Out (+1): A,D = number of pages. +0: error from the table routines.

1. `GDIRT` field 2 of the directory table (037106B-037111B) -> `,B7`.
2. Its low byte (AND 377B, word 037147B) is an index into the device-name table: `GNAMT` field
   13B -> `,B6` (flags), `GDNMT` field 10B-11B -> A,D (a 32-bit count) (037112B-037122B).
3. If `,B6` bit 8 is set: the size is A,D as it is (037123B-037125B).
4. Else A must be 0 (else `ERRFATAL`), and size = D * ((field 2 AND 7400B) >> 8) (037126B-037134B,
   mask word 037155B = 7400B, `RMPY`).

The device-name table field 10B-11B (word 8-9) agrees with the "32-bit page count at word 8:9" of
the device-name table in `tools/boot-floppy/CARVED-DISC-SUPPORT.md`.

NOT VALIDATED: what bit 8 of field 13B and bits 8-11 of directory field 2 mean (a "pages are
given whole" flag and a multiplier, by their use); `GNAMT`/`GDNMT` inside (doors like `GDDRT`).

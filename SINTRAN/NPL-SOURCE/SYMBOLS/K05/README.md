# SYMBOLS/K05 - symbols of the carved K pack

**These are the symbol tables that belong to the carved K system** in
`tools/sintran-segment-carver/versions/K-VSX-500/`. Use these for K work, not `../K03/`.

## Where they come from

Copied 2026-12-12 from the `(SYSTEM)` user of the K hard-disk image `BIGDISK0-K.IMG` whose symbol
files are dated **1998-07-06 16:59** (image md5 `0ac3d99792db7d9bb336eaa997e7510f`). This is the
same image the K carve was cut from: the carved `003-S3COM.bin` lies inside its `SEGFIL0:DATA`,
and the carved resident code, including the `PCCS` table, lies inside its `SINTRAN:DATA`.
Neither is found in the other K images checked.

Conversion: every byte has bit 7 (the ND parity bit) cleared and NUL bytes removed. The same rule,
applied to the 1988 K image, rebuilds every file in `../K03/` byte for byte. So `K03` came from
that older 1988 K pack (symbol files dated 1988-02-11).

| File | Same as `../K03/`? |
|------|--------------------|
| SYMBOL-1-LIST | yes |
| FILSYS-SYMBOLS | yes |
| RTLO-SYMBOLS | yes |
| SYMBOL-2-LIST | **no** - 4269 names (K03: 3750); only 677 K03 names keep the same value |
| LIBRARY-MARKS | **no** |
| N500-SYMBOLS | **no** - 5395 names (K03: 4551) |

The version letter K and level 05 are taken from the carve's own catalog
(`../../../../tools/sintran-segment-carver/versions/K-VSX-500/segments/README.md`); the files
themselves carry no level number.

# Carved SINTRAN versions

**This folder holds the carved data, one subfolder per SINTRAN III version.** Each version folder is
the home for everything cut out of that version's SMD disk image - the paged system segments, the
memory-resident images, the reverse-engineering tree, and the inputs used to produce them.

| Version folder | SINTRAN version | State in short | Details |
|----------------|-----------------|----------------|---------|
| [`K-VSX-500/`](K-VSX-500/README.md) | VSX/500 K-version (K05) | Carved: segments and resident code. No analysis of its own. | `K-VSX-500/README.md` |
| [`L-VSX-500/`](L-VSX-500/README.md) | VSX/500 L-version (L07) | Carved and analysed - the reference version: MON calls, segments, kernel, command processor, ND-500 interface. | `L-VSX-500/README.md` |
| [`M-VSX-500/`](M-VSX-500/README.md) | VSX/500 M-version (M06) | Carved: segments and resident code. Segment names borrowed from L07. No analysis of its own. | `M-VSX-500/README.md` |

No J or N version has been carved into this folder. J has source code in
`../../../SINTRAN/NPL-SOURCE-2/`. The release notes for J, K, L, M and N are in
`../../../SINTRAN/Release-Documentation/`.

Each version folder contains: `segments/` (carved big-endian `.bin` + `meta.json` + `manifest.json` +
catalog), `resident/` (resident common code / RT-loader images), `re/` (the RE tree - L07 only), and `inputs/`
(the live listings + Segment-Table dump the carve was reconciled from) plus `segment-facts.json`.

## Which version to analyse: L07

**Continue all analysis in L07 (`L-VSX-500/`).** It already has by far the most work:
79 segments, 156 MON-call folders, 70 segment references, the ND-500 interface, and the command
processor, kernel and I/O trees. K05 and M06 have carved bytes only. Starting a question in
another version means redoing work that L07 already has.

- **A question about how SINTRAN works:** answer it from L07, and add the result to L07's `re/` tree.
- **A question about how versions differ** (what K lacks, or what M added): only then open K05
  or M06. Compare against the matching L07 segment, and write down the difference with the release
  notes entry it matches.
- **Use each version's own symbols:** K05 with `SYMBOLS/K05/`, L07 with `SYMBOLS/L07/`,
  M06 with `SYMBOLS/M06/`. Never use L07 names on K or M bytes without checking them.

## Interrupt levels and page tables (PCCS)

What runs on each of the 16 interrupt levels, which page table each level uses, and how that differs
between K05, L07 and M06 (read from each carve's `PCCS` table): see `../LEVELS-AND-PAGE-TABLES.md`.
Each version README shows that version's picture.

## Adding a NEW version

Create `<VER>/inputs/` with `list-segment.txt`, `list-rt-programs.txt`, and `segment-table-bank3.bin`
(how to obtain each is in `../EXTRACTING-SEGMENTS.md` sections 3-5), then run `reconcile.py` ->
`carve.py` per `../EXTRACTING-SEGMENTS.md` section 6. Match the binary to its OWN symbol version
(K05 binary <-> K05 symbols, L07 <-> L07, ...); never mix revisions.

**Corrections 2026-10-29:** the live captures are no longer the only way in. The segment table
and the segment names are both on the disk image (`S3ISGT` page inside `SEGFIL0:DATA`; type-25
name records in `(SYSTEM)RTFIL:DATA`) and `ndtool --segments` in the sibling repository
`norskdata-ndfs` reads them offline - `../EXTRACTING-SEGMENTS.md` section 5, option C. A
`list-segment.txt` is still useful as a cross-check of the decoded names.

**Parent:** `../README.md`

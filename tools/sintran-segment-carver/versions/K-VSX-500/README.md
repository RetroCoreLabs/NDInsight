# K-VSX-500 (K05) - carved SINTRAN III K-version

**This folder holds what has been cut out of the SINTRAN III VSX/500 K-version (K05) disk image.**
Siblings: `../L-VSX-500/` (L07, the fully analysed one) and `../M-VSX-500/` (M06).
Version index: `../README.md`.

## What is done

| Step | State |
|------|-------|
| Segment carve | **Done.** 35 segment `.bin` files in `segments/`, one per paged system segment, full length (`SEGLE * 2048` bytes), big-endian. Catalog with load address, pages and MADR per segment: `segments/README.md`. |
| Segment names | **From the machine itself** - the live `@RT-LOADER LIST-SEGMENT` in `inputs/list-segment.txt`. |
| Segment table | Read live (bank 2) - `inputs/segment-table-bank2.bin`, also kept as `inputs/sgt-K.b64`. |
| Resident code | **Done.** `resident/SINTRAN-DATA_commoncode.bin` (resident common code) and `resident/MACM-AREA-DATA_rtloader.bin` (RT-loader area). |
| Symbols | `../../../../SINTRAN/NPL-SOURCE/SYMBOLS/K05/` - taken from this same disk (proof in that folder's README). Do not use `K03/`: it is an older 1988 K pack. See `../../CARVING-OVERVIEW.md` section 3a. |
| Reconciled facts | `segment-facts.json` (the `reconcile.py` output that `carve.py` reads). |
| Reverse engineering of the K code | **Not done here.** There is no `re/` folder for K. K bytes have been used for single questions in other documents (below), but no segment or MON call has been analysed for K as a whole. |
| Checked against the K release notes | **Not done.** Release notes: `../../../../SINTRAN/Release-Documentation/ND-60230-5-EN SINTRAN III - Release Information - K-version.md`. |

## Where the K carve has been used

- `../../../../SINTRAN/Devices/SCSI/mount-gate-diff.md` - how `COLDE` handles an SMD disc and a SCSI disc in K.
- `../../../../SINTRAN/Devices/SCSI/scsi-open-last-block-read.md`
- `../../../../SINTRAN/Print/07a-CARVED-INTERNALS-FINDINGS.md` - which spooling segments are present.
- `../../../../tools/boot-floppy/CARVED-DISC-SUPPORT.md` - disc support per version.
- `../../../../SINTRAN/XMSG/DOC/COSMOS-BEHAVIOUR-ALIGNMENT-2026-08-11.md`

## Points to know (from `segments/README.md`)

- K's segment list is smaller than L's, and some segments have other names (for example `S3COM`, not `S3CP`).
- K05 has no ND-120/ND-110 microcode segments. Those first appear in L07.

## Interrupt levels and page tables

This carve's levels and page tables, read from its `PCCS` table:

![K05 levels and page tables](../../images/levels-and-page-tables-K05.svg)

Explanation, tables, version differences and how it was read: `../../LEVELS-AND-PAGE-TABLES.md`.

## What is left

1. Compare K against L07 segment by segment, and match each difference to the K/L release notes.
2. An `re/` tree for K, but only where K differs from L.

How to carve: `../../EXTRACTING-SEGMENTS.md` and `../../EXTRACTING-RESIDENT-CODE.md`.

# M-VSX-500 (M06) - carved SINTRAN III M-version

**This folder holds what has been cut out of the SINTRAN III VSX/500 M-version (M06) disk image.**
Siblings: `../K-VSX-500/` (K05) and `../L-VSX-500/` (L07, the fully analysed one).
Version index: `../README.md`.

## What is done

| Step | State |
|------|-------|
| Segment carve | **Done.** 76 segment `.bin` files in `segments/`, full length (`SEGLE * 2048` bytes), big-endian. An earlier carve read only 1024 bytes per page. This set replaces it. Catalog: `segments/README.md`. |
| Segment names | **Not from M itself.** The names were copied from L07 by segment number, because M's own `LIST-SEGMENT` has not been captured. Trust the number; treat the name as a hint. |
| Segment table | Read live (bank 2) - `inputs/segment-table-bank2.bin`. Raw segment file: `inputs/m-segfil0-be.bin`. |
| Resident code | **Done.** `resident/SINTRAN-M-DATA_commoncode.bin` and `resident/MACM-M-AREA-DATA_rtloader.bin`. |
| Symbols | `../../../../SINTRAN/NPL-SOURCE/SYMBOLS/M06/` (including N500 and N5000 symbols), plus `../../../../SINTRAN/XMSG/nd-files/XMSG-VALUES-M.SYMB`. See `../../CARVING-OVERVIEW.md` section 3a. |
| Reconciled facts | `segment-facts.json`. |
| ND-120/ND-110 microcode | Present (segments 110-113 octal). Its version is **not decoded** - see `../../../../SINTRAN/OS/25-ND120-MICROCODE-VERSION.md`. |
| Reverse engineering of the M code | **Not done here.** No `re/` folder for M. |
| Checked against the M release notes | **Not done.** Release notes: `../../../../SINTRAN/Release-Documentation/ND-860230-7A-EN SINTRAN III - Release Information - M-Version.md`. |

## Where the M carve has been used

- `../../../../SINTRAN/OS/28-CPU-NUMBER-AND-TYPE-ON-DISK.md`
- `../../../../SINTRAN/Print/07a-CARVED-INTERNALS-FINDINGS.md` - which spooling segments are present.
- `../../../../SINTRAN/TAD/REMOTE-LOGIN-UNKNOWNS-PLAN.md`
- `../../../../tools/boot-floppy/CARVED-DISC-SUPPORT.md` - disc support per version.

## Interrupt levels and page tables

This carve's levels and page tables, read from its `PCCS` table:

![M06 levels and page tables](../../images/levels-and-page-tables-L07-M06.svg)

Explanation, tables, version differences and how it was read: `../../LEVELS-AND-PAGE-TABLES.md`.

## What is left

1. Capture M's own `@RT-LOADER LIST-SEGMENT` and replace the borrowed L07 names.
2. Compare M against L07 segment by segment, and match each difference to the L/M release notes.

How to carve: `../../EXTRACTING-SEGMENTS.md` and `../../EXTRACTING-RESIDENT-CODE.md`.

# Installing COBOL-500 J02 from floppy

> Status: PARTIAL. sintranx: does not start. Real SINTRAN: boots 182 and 225 did not enter the floppy; rerun is boot 250.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210177J02-XX-01D` | `nd-210177-j02-d1-7ac060f5` | `7ac060f5f683d8504ef735abd8c56479` | 1 of 1 |

No installer program. The compiler is a :LINK/:DSEG/:PSEG domain with its own
DESCRIPTION-FILE:DESC, and two Linkage-Loader mode files, IS-MULTI-K00:MODE and COBOL-LIB-J02:MODE.

## 2. Before you start

- A copy of base8 (real SINTRAN) or the sintranx m19 test root; SYSTEM.

## 3. What was typed, and every question with its answer

The order planned (from [README.md](README.md), not yet run live):

```
@ENTER-DIRECTORY 210177J02-XX-01D,FLOPPY-DISC-1,0,
@ND-500-MONITOR
LIST-DOMAINS
EXIT
@ND (210177J02-XX-01D:FLOPPY-USER)COBOL-500-J02
@ND-500-MONITOR
LINKAGE-LOADER
MODE (210177J02-XX-01D:FLOPPY-USER)IS-MULTI-K00:MODE
MODE (210177J02-XX-01D:FLOPPY-USER)COBOL-LIB-J02:MODE
```

## 4. Files the install made

Not measured yet.

## 5. How to check it worked

Not measured yet.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx m19 | Same? |
|---|---|---|---|
| LIST-DOMAINS with the floppy entered | not run yet | `DESCRIPTION FILE ERROR: DESCRIPTION-FILE` / NO SUCH FILE NAME | - |
| `ND (210177J02-XX-01D:FLOPPY-USER)COBOL-500-J02` | not run yet | NO SPACE IN DEFAULT DIRECTORIES | - |

**Real SINTRAN, boot 182 of MON lane low** (2026-12-26; base8 md5
`76b596e9e24c9029ed741b1387aa7eae`, floppy md5 `7ac060f5...`; WSL `~/mlow-keep/b182-*`): the
first line, `ENTER-DIRECTORY 210177J02-XX-01D,FLOPPY-DISC-1,0,`, answered `OUTSIDE DEVICE
LIMITS`, so the floppy was never entered (LIST-DIRECTORIES-ENTERED shows only PACK-ONE). After
that `ND (210177J02-XX-01D:FLOPPY-USER)COBOL-500-J02` gave `DIRECTORY NOT ENTERED`, and
`ND-500-MONITOR` gave `NO SUCH FILE NAME`. Nothing was installed and no file was made. The rerun
with a corrected first line is boot 225.

**Real SINTRAN, boot 225** (WSL `~/mlow-keep/b225-*`): the same thing again. `ENTER-DIRECTORY
210177J02-XX-01D,F-D-1,,,` gave `OUTSIDE DEVICE LIMITS`, `LIST-DIRECTORIES-ENTERED` showed only PACK-ONE,
and `ND (210177J02-XX-01D:FLOPPY-USER)COBOL-500-J02` gave `DIRECTORY NOT ENTERED`. Nothing was
installed. The next rerun is boot 250 (row MLA-C5J3).

## 7. Known problems

- ndmonlib BUGS M230: `ND (vol:FLOPPY-USER)...` gives 73B on sintranx.

## 8. Not measured yet

- Everything on real SINTRAN: boots 182 and 225 did not enter the floppy (section 6); the rerun is boot 250.

## 9. Sources

- new-planc repository, `tools/image/lane2-commands/MLA-C5J.cmds` (header).
- WSL `~/mlow-keep/b182-transcript.txt`, `b182-images.txt`, `b182-files-diff.txt` (boot 182, read for this page).
- WSL `~/mlow-keep/b225-transcript.txt` (boot 225, read for this page).
- new-planc repository, `docs/measurements/compilers-m19-2026-12-26.md` (COBOL-500 J02 row).

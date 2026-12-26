# Installing ND Linker B01 from floppy

> Status: PARTIAL. sintranx: stops in module 3. Real SINTRAN: boot 195 did not start the installer; rerun is boot 229.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `211224B01-XX-01D` | `nd-211224-b01-d1-1097cc3b` (archive image ND-disk-00029) | `1097cc3b230ef5b97582962d842e361d` | 1 of 1 |

Installer: `IN-LINK-XX-B01` on the floppy.

## 2. Before you start

- Pack: a copy of base8 (real SINTRAN); for sintranx the m19 test root. Whether base8 holds
  `(DOMAIN-USER)LINKAGE-LOAD-H02:LINK`: not measured yet.
- Logged in as SYSTEM.

## 3. What was typed, and every question with its answer

```
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0
@IN-LINK-XX-B01
  intro, menu                                  -> RETURN at each
  module 1, its defaults (DOMAIN-USER, UTILITY) -> RETURN at each
  module                                       -> 3
```

The exact question texts: not measured yet.

## 4. Files the install made

Not measured yet.

## 5. How to check it worked

Not measured yet.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx m19 | Same? |
|---|---|---|---|
| Module 3 | not run yet | prints "BACKUP-SYSTEM is not found", the page and object-entry checks, then stops at MON 215B (directory/user 000006B, object 5B, `(DOMAIN-USER)LINKAGE-LOAD-H02:LINK`, P=074261): the open-count word of a :LINK file is not measured | - |

**Real SINTRAN, boot 195 of MON lane low** (2026-12-26; base8 md5
`76b596e9e24c9029ed741b1387aa7eae`, floppy md5 `1097cc3b...`; WSL `~/mlow-keep/b195-*`): the
floppy entered as DIR INDEX 40, but the installer was never started. The row's
`FILE-STATISTICS (DOMAIN-USER)LINKAGE-LOAD-H02:LINK`, typed with no second parameter, asked
`OUTPUT FILE:`, took the next line `IN-LINK-XX-B01` as that answer and printed `NO SUCH FILE
NAME`; the answers meant for the installer then went to the @ prompt. No files were made (only
the system's own log files grew). The fixed rerun is boot 229.

## 7. Known problems

- The 215B stop above is sintranx's own: ndmonlib does not know the open count of a :LINK file
  it did not make itself (ndmonlib docs/BUGS.md M48: open counts of hand-placed files). On real
  SINTRAN L, 215B's worker DROBJ (segment 006-S3FS, 104037B to 104407B) checks only the
  directory, user and object indices, then reads the stored 64-byte entry with ROBJE and hands it
  back; it does not look at the open-file table, so it does not test the open count
  ([carve page](../../../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/215B-GetObjectEntry/README.md),
  "Index resolve" and "Read the object entry"; and its OPEN-FOR-WRITE-PREDICTION.md). Boot 229
  measures the words real SINTRAN gives back.

## 8. Not measured yet

- Everything on real SINTRAN: boot 195 did not start the installer (section 6); the rerun is boot 229.

## 9. Sources

- new-planc repository, `tools/image/lane2-commands/MLA-ILK.cmds` (header, sintranx m19 result).
- WSL `~/app-keep/sys-inl3-m19` (sintranx run).
- WSL `~/mlow-keep/b195-session.log`, `b195-images.txt`, `b195-files-diff.txt` (boot 195, read for this page).

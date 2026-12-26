# Installing Backup-System I05 from floppy

> Status: PARTIAL. sintranx: stops at the file-access step. Real SINTRAN: row MLA-BASY waiting.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 |
|---|---|---|
| `210337I05-XX-01D` | `nd-210337-i05-d1-39598299` | `395982991324b9425ecceaf71552f266` |
| `210337I05-XX-01D` (second image of the same volume) | `nd-210337-i05-d1-bd439179` | `bd439179631dec86b87427c1464f8ce2` |

Which image the test root's INST-BASY-I05 came from: not measured yet. Installer: INST-BASY-I05.

## 2. Before you start

- sintranx m17 test root, SYSTEM, terminal type 93, no floppy. Checked 2026-12-25: no BACKUP*
  file in user BPUN before the run.

## 3. What was typed, and every question with its answer

```
@SET-TERMINAL-TYPE ,93
@INST-BASY-I05
  ... (Y/N):                       -> Y
  Wait approx. 1 - 2 min.
```

The full question text: not measured yet.

## 4. Files the install made

Not measured yet (whether it made any file before the stop is not known).

## 5. How to check it worked

Not measured yet.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx m17 | Same? |
|---|---|---|---|
| After "Wait approx. 1 - 2 min." | not run yet | stops at MON 317B on the line `SET-FIL-ACC (BPUN)BACKUP-E:BPUN RWD,RWD,RWD`: "SET-FILE-ACCESS answer 59 has no measured text" | - |

## 7. Known problems

- The 317B stop above. Earlier: MON 245B GetNameEntry name index 23B not measured (new-planc
  test-system-layout page, the MON-call table).

## 8. Not measured yet

- Everything on real SINTRAN (row MLA-BASY). The I04 install that was done live is in
  [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).

## 9. Sources

- new-planc repository, `tools/image/lane2-commands/MLA-BASY.cmds` (header).
- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md` (INST-BASY-I05 rows; round 29).

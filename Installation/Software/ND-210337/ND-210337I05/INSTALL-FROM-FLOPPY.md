# Installing Backup-System I05 from floppy

> Status: PARTIAL. sintranx m19: stops before the first question (DIRECTORY-STATISTICS of the floppy). Real SINTRAN: row MLA-BASY waiting.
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
| sintranx m19, from the floppy (below) | not run yet | `<< Installation of Backup-System version I >>`, `Wait.....`, then stops before the first question: `ExecuteCommand (317B) ... the command DIRECTORY-STATISTICS (line DIRECTORY-STATISTICS 210337I05-XX-01D,(SYSTEM)TEMP-FILE-36D:TEMP) is not built here: DIRECTORY-STATISTICS: a directory index or unit above 7: not measured`, P=076660 | - |

**The sintranx m19 run** (sintranx 22e5102, ndmonlib 4a34b1c, 2026-12-26, a private copy of the
test root, SYSTEM; WSL `~/app-keep/sys-bs19-m19`). Floppy image md5 `39598299...` (the first
row in section 1). Typed: `ENTER-DIRECTORY ,FLOPPY-DISC-1,0`,
`(210337I05-XX-01D:FLOPPY-USER)INST-BASY-I05`. No question was reached; the Y meant for the
first question was taken as a command. Afterwards the old BACKUP-SYSTEM still answers
`BACKUP-SYSTEM / VERSION: B.`. Files made in SYSTEM (from the root's file list before and after):
TEMP-FILE-36D:TEMP, X-COM-036:MODE, X-COM-036:SAVE, all 0 bytes; USERS.JSON changed; nothing removed.
In ndmonlib 4a34b1c `src/support/mon_command_line.c` (about lines 2025 to 2045), DIRECTORY-STATISTICS
is refused for a directory index or unit above 7 (the floppy here is entered as index 40), and
then for any directory that is not the main and default one.

## 7. Known problems

- sintranx m19: MON 317B does not run DIRECTORY-STATISTICS for a floppy directory (the same
  family as plan question 67, floppy directory records).
- sintranx m17: the SET-FILE-ACCESS 317B stop above. Earlier: MON 245B GetNameEntry name index 23B not measured (new-planc
  test-system-layout page, the MON-call table).

## 8. Not measured yet

- Everything on real SINTRAN (row MLA-BASY). The I04 install that was done live is in
  [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).

## 9. Sources

- new-planc repository, `tools/image/lane2-commands/MLA-BASY.cmds` (header).
- WSL `~/app-keep/sys-bs19-m19` (sintranx m19 run: n.txt, before.txt, after.txt, MON logs; stop lines and file list read for this page).
- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md` (INST-BASY-I05 rows; round 29).

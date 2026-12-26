# Installing the ND-500 Linkage-Loader H02 from floppy

> Status: real SINTRAN: boots 255 and 262 ran all five modules to "INSTALLATION - FINISHED" (section 6);
> the domain files were placed by the boot's set-up, so what module 4 wrote is not measured.
> Installed earlier too, written up in
> [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md)
> (the questions, answers and files are there and are not copied here). sintranx m19: PARTIAL,
> stops in module 3 at MON 215B.
> Product: [../README.md](../README.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210319H02-XX-01D` | `nd-210319-h02-d1-016307c9` | `016307c989e20c2997e68723f0298637` | 1 of 1 |

Installer: `(FLOPPY-USER)IN-NLL-XX-H02:PROG`.

## 2. Before you start

- Real SINTRAN: the Backup System first (section 2 and 3 of the page linked above).
- sintranx m19 run: a fresh private copy of the sintranx test root, SYSTEM. The same root content
  as the Backup-System I05 run ([../../ND-210337/ND-210337I05/INSTALL-FROM-FLOPPY.md](../../ND-210337/ND-210337I05/INSTALL-FROM-FLOPPY.md)),
  whose LIST-REENTRANT shows DS-BACKUP but no BACKUP-SYSTEM and no LINKAGE-LOADER
  (WSL `~/app-keep/sys-bs19-m19/n.txt`).

## 3. What was typed, and every question with its answer (sintranx m19)

```
@ND-500-MONITOR          (prints ND-500/5000 MONITOR Version J04 88. 6.16 / 88. 8.17)
LOAD-CONTROL-STORE,,,,
START-SWAPPER
EXIT
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0
@(210319H02-XX-01D:FLOPPY-USER)IN-NLL-XX-H02
  MESSAGE box (PROG and XCOM will be copied to SYSTEM)
  >> Press "CR" to continue                                                 -> RETURN
  USER-BREAK TERMINATION ENABLED / FATAL-ERROR TERMINATION ENABLED
  >>Which module do you want to execute? (default:'1'):                     -> 1
  >>On which user do you want to place the domain? (default:'DOMAIN-USER'): -> RETURN
  >>On which user do you want to place the utility files? (default:'UTILITY'): -> RETURN
  >>Which module do you want to execute? (default:'2'):                     -> 2
  >>Do you want to delete the previous version of the product? :           -> N
  >>Do you want to delete the current version of the product :             -> N
  >>Which module do you want to execute? (default:'3'):                     -> 3
```

Each answer was typed only once its question was the last line on the screen (clean rerun,
2026-12-26; it replaces an earlier run whose answers were out of step).

## 4. Files the install made (sintranx m19, SYSTEM)

From the root's file list before and after (`.xat` host files left out):

| File | Bytes | md5 |
|---|---|---|
| IN-NLL-XX-H02:XCOM | 26030 | `6c8751c1638d9cb813e316d7407fcb51` |
| IN-NLL-XX-H02:LOGG | 248 | `59c638b8a3c25b431985f491aabe75d5` |
| IN-NLL-XX-H02:INST | 0 | - |
| IN-NLL-XX-H02:TEMP | 0 | - |
| X-COM-036:MODE | 61 | `4fbe81f80f38ca91e3bcd745707d834b` |
| X-COM-036:SAVE | 67282 | `0f495f1e4b76813ff36b77576a501c87` |

IN-NLL-XX-H02:PROG is not in SYSTEM afterwards, though the message box said it would be
copied there. USERS.JSON changed; nothing removed.

## 5. How to check it worked

Real SINTRAN: see the linked page. sintranx: not reached.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN | sintranx m19 | Same? |
|---|---|---|---|
| Module 3, environment | passes (Backup System installed first) | `The computer's SINTRAN environment is ok.`, `The subsystem BACKUP-SYSTEM is not found.` (expected: it did not install), the page and object-entry checks, then stops: `GetObjectEntry (215B) ... directory/user 000006B object 5B: 215B of (DOMAIN-USER)LINKAGE-LOAD-H02:LINK: the walk entry's open count: loads of a :LINK file are not counted (not measured)`, P=074261 | DIFFERS |
| Modules 4 and 5 | as on the linked page | not reached | - |

**Real SINTRAN, boots 255 and 262 of MON lane low, row MLA-NLL: the whole install** (2026-12-26;
base8 md5 `76b596e9e24c9029ed741b1387aa7eae`, floppy md5 `016307c9...`, SYSTEM; WSL
`~/mlow-keep/b255-*` and `b262-*`; boot 255's transcript and both file diffs read for this page).
The two file diffs differ only in the dates. Typed: `ENTER-DIRECTORY,,FLOPPY-DISC-1,0`, then
`(210319H02-XX-01D:FLOPPY-USER)IN-NLL-XX-H02`.

```
  three MESSAGE boxes, >> Press "CR" to continue                            -> RETURN at each
  >>Which module do you want to execute? (default:'1'):                     -> 1
  >>On which user do you want to place the domain? (default:'DOMAIN-USER'): -> RETURN
  >>On which user do you want to place the utility files? (default:'UTILITY'): -> RETURN
  >>Which module do you want to execute? (default:'2'):                     -> 2
  >>Do you want to delete the previous version of the product? (default:'Y'): -> N
  >>Do you want to delete the current version of the product (default:'Y'):  -> N
  No files deleted!
  >>Which module do you want to execute? (default:'3'):                     -> 3
  The computer's SINTRAN environment is ok.
  Subsystem BACKUP-SYSTEM exists.
  User SYSTEM / DOMAIN-USER / UTILITY has enough free pages.
  User SYSTEM / DOMAIN-USER / UTILITY has enough free object entries.
  The environment is OK.
  >>Which module do you want to execute? (default:'4'):                     -> RETURN
  COPYING OF FILES START
  Copying the file: LINKAGE-LOAD-H02:UTIL to user UTILITY
  Copying the domain: LINKAGE-LOAD-H02 to user DOMAIN-USER
  Remove floppy 210319H--01D from station 1 unit 0.
  >> Press "CR" to continue                                                 -> RETURN
  COPYING FINISHED                                                          -> RETURN
  Defining the domain: LINKAGE-LOADER as a standard-domain.
  Remember to append these lines to the ND500-HENT file on user SYSTEM:
  @ND-500-MONITOR
  DEFINE-STANDARD-DOMAIN LINKAGE-LOADER (DOMAIN-USER)LINKAGE-LOAD-H02
  >> Press "CR" to continue                                                 -> RETURN
  >>Which module do you want to execute? (default:'5'):                     -> RETURN
  INSTALLATION - FINISHED
  USER-BREAK  TERMINATION WILL BE DISABLED
  FATAL-ERROR TERMINATION WILL BE DISABLED
  >>Do you want to copy IN-NLL-XX-H02:INST to floppy number 1? (default:'N'): -> ESC (gives @)
```

Whether RETURN (N) at the last question also gives @ is not measured.

After the install, `FILE-STATISTICS (DOMAIN-USER)LINKAGE-LOAD-H02:LINK,TERMINAL` printed an
INDEXED FILE, public and friend access READ, `OPENED 1 TIME`, `CREATED 20.18.05 DECEMBER 26,
1996`, `OPENED FOR READ 09.47.17 DECEMBER 16, 1988`, `0 PAGES , 0 BYTES IN FILE`.

Files changed, from the pack's file list before and after (the system's own output and error-log
files left out):

| File | Before | After |
|---|---|---|
| (SYSTEM)IN-NLL-XX-H02:LOGG | 1366 bytes, dated 1998-09-15 | 904 bytes, dated 1988-12-16 |
| (DOMAIN-USER)LINKAGE-LOAD-H02:LINK | not listed | 0 bytes, 0 pages |
| (DOMAIN-USER)LINKAGE-LOAD-H02:PSEG | not listed | 123989 bytes, 61 pages |
| (DOMAIN-USER)LINKAGE-LOAD-H02:DSEG | not listed | 2184977 bytes, 1067 pages |

The three DOMAIN-USER files were NOT made by the install. The boot's set-up puts them there:
the boot's images list names `DOMAIN-USER/LINKAGE-LOAD-H02:LINK`, `:PSEG` (md5 `3105e530...`) and
`:DSEG` (md5 `f6124632...`). Their dates (1996-12-26 20:18 in boot 255, 20:42 in boot 262) are the
time of the set-up, not the guest's clock (1988-12-16), and FILE-STATISTICS shows the :LINK file
was last opened for write at that set-up time. The file list before was taken before the set-up
placed them, so they show as new. (UTILITY)LINKAGE-LOAD-H02:UTIL (2440 bytes, dated 1988-03-03) is
the same before and after, although the installer printed that it copied it. So what the copying
module really wrote to DOMAIN-USER and UTILITY in this run is not measured.

## 7. Known problems

- The 215B stop: the same as the ND Linker B01 installer
  ([../../ND-211224/ND-211224B01/INSTALL-FROM-FLOPPY.md](../../ND-211224/ND-211224B01/INSTALL-FROM-FLOPPY.md),
  ndmonlib BUGS M48). Real SINTRAN passes module 3 (boots 255 and 262); the words its 215B gives back were not captured.
- A first try with LIST-STANDARD-DOMAINS in the ND-500 monitor stopped at N500M (60B) function
  132B, "not measured" (P=146256; ND-500 lane).

## 8. Not measured yet

- The sintranx run past module 3.
- A real-SINTRAN run where the DOMAIN-USER files are not placed beforehand, to see what module 4 writes; md5 of the files after.
- What RETURN at the last question (copy :INST to floppy) does.

## 9. Sources

- WSL `~/mlow-keep/b255-transcript.txt`, `b255-images.txt`, `b255-files-diff.txt`, `b262-files-diff.txt` (real SINTRAN, read for this page).

- WSL `~/app-keep/sys-nll19-m19` (n.txt, out.txt, before.txt, after.txt, MON logs; the stop lines
  and file list read for this page).
- The real-SINTRAN install: [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).

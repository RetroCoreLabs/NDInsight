# Installing the ND-500 Linkage-Loader H02 from floppy

> Status: real SINTRAN: installed earlier, written up in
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

## 7. Known problems

- The 215B stop: the same as the ND Linker B01 installer
  ([../../ND-211224/ND-211224B01/INSTALL-FROM-FLOPPY.md](../../ND-211224/ND-211224B01/INSTALL-FROM-FLOPPY.md),
  ndmonlib BUGS M48); boot 195 measures real SINTRAN's answer.
- A first try with LIST-STANDARD-DOMAINS in the ND-500 monitor stopped at N500M (60B) function
  132B, "not measured" (P=146256; ND-500 lane).

## 8. Not measured yet

- The sintranx run past module 3.

## 9. Sources

- WSL `~/app-keep/sys-nll19-m19` (n.txt, out.txt, before.txt, after.txt, MON logs; the stop lines
  and file list read for this page).
- The real-SINTRAN install: [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).

# Installing the ND-500 Linkage-Loader H02 from floppy

> Status: real SINTRAN: all five modules run to "INSTALLATION - FINISHED" (section 3), but what module 4 writes to
> DOMAIN-USER is not measured, and in another install it wrote nothing: check it, see section 7. sintranx: PARTIAL,
> stops in module 3 at monitor call 215B.
> Walkthrough with the Backup System and the pitfalls:
> [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md)
> Product: [../README.md](../README.md)

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210319H02-XX-01D` | `nd-210319-h02-d1-016307c9` | `016307c989e20c2997e68723f0298637` | 1 of 1 |

Installer: `(FLOPPY-USER)IN-NLL-XX-H02:PROG`.

## 2. Before you start

- Install the Backup System first (section 2 and 3 of the page linked above), or
  [Backup-System I05](../../ND-210337/ND-210337I05/INSTALL-FROM-FLOPPY.md).
- Log in as SYSTEM.
- Users DOMAIN-USER and UTILITY must exist and have free pages.

## 3. What was typed, and every question with its answer

Real SINTRAN:

```
@ENTER-DIRECTORY,,FLOPPY-DISC-1,0
@(210319H02-XX-01D:FLOPPY-USER)IN-NLL-XX-H02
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

## 4. Files the install made

The domain `LINKAGE-LOAD-H02` has these sizes on the disk:

| File | Bytes | Pages |
|---|---|---|
| (DOMAIN-USER)LINKAGE-LOAD-H02:LINK | 0 | 0 |
| (DOMAIN-USER)LINKAGE-LOAD-H02:PSEG | 123989 | 61 |
| (DOMAIN-USER)LINKAGE-LOAD-H02:DSEG | 2184977 | 1067 |
| (UTILITY)LINKAGE-LOAD-H02:UTIL | 2440 | 2 (on the floppy) |
| (SYSTEM)IN-NLL-XX-H02:LOGG | 904 | not measured yet |

In the run of section 3 the three DOMAIN-USER files were placed on the pack beforehand, and :UTIL was the same
before and after. So this run does **not** show that module 4 copied them, although the installer printed that it
did.

## 5. How to check it worked

`LIST-FILES (DOMAIN-USER)` must show the three files. Then see the walkthrough linked at the top.

`FILE-STATISTICS (DOMAIN-USER)LINKAGE-LOAD-H02:LINK,TERMINAL` shows an INDEXED FILE, public and friend access READ,
`0 PAGES , 0 BYTES IN FILE`. The empty :LINK file is normal; it is empty on the floppy too.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Start, modules 1 and 2 | as in 3 | the same questions; the delete questions show no default, and only one MESSAGE box was noted | SAME as far as noted |
| Module 3, environment | passes (Backup System installed first) | `The computer's SINTRAN environment is ok.`, `The subsystem BACKUP-SYSTEM is not found.` (it was not installed), the page and object-entry checks, then stops at monitor call GetObjectEntry (215B) for `(DOMAIN-USER)LINKAGE-LOAD-H02:LINK`: the open count of a :LINK file is not known there | DIFFERS |
| Modules 4 and 5 | as in 3 | not reached | - |

On sintranx `LOAD-CONTROL-STORE,,,,`, `START-SWAPPER` and `EXIT` were typed in `@ND-500-MONITOR` (version J04)
before the installer was started. Files that run left in SYSTEM:

| File | Bytes | md5 |
|---|---|---|
| IN-NLL-XX-H02:XCOM | 26030 | `6c8751c1638d9cb813e316d7407fcb51` |
| IN-NLL-XX-H02:LOGG | 248 | `59c638b8a3c25b431985f491aabe75d5` |
| IN-NLL-XX-H02:INST | 0 | - |
| IN-NLL-XX-H02:TEMP | 0 | - |
| X-COM-036:MODE | 61 | `4fbe81f80f38ca91e3bcd745707d834b` |
| X-COM-036:SAVE | 67282 | `0f495f1e4b76813ff36b77576a501c87` |

IN-NLL-XX-H02:PROG is not in SYSTEM afterwards, though the message box says it is copied there.

## 7. Known problems

- **Module 4 can report success and copy no domain.** Seen in another install of this product on an emulated
  machine; how to see it and how to repair it is gotcha G12 and section 4a of the
  [walkthrough](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).
- sintranx stops at monitor call 215B in module 3, the same as with the ND Linker B01 installer
  ([../../ND-211224/ND-211224B01/INSTALL-FROM-FLOPPY.md](../../ND-211224/ND-211224B01/INSTALL-FROM-FLOPPY.md)).

## 8. Not measured yet

- A real-SINTRAN run where the DOMAIN-USER files are not there beforehand, to see what module 4 writes; md5 of the
  files after.
- What RETURN at the last question (copy :INST to floppy) does.
- The sintranx run past module 3.

## 9. Sources

- norskdata-software-archive `catalog/floppies.json` (the floppy record).
- [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).

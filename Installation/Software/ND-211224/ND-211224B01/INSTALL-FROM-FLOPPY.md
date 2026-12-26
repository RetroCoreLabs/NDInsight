# Installing ND Linker B01 from floppy

> Status: Real SINTRAN: PARTIAL (boot 242): modules 1 and 3 pass, module 4 copied the files, but the run's script
> pressed ESC during the copy, so the installer reports the copy as aborted (section 6). sintranx m19: stops in
> module 3 at MON 215B.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `211224B01-XX-01D` | `nd-211224-b01-d1-1097cc3b` (archive image ND-disk-00029) | `1097cc3b230ef5b97582962d842e361d` | 1 of 1 |

Installer: `(FLOPPY-USER)IN-LINK-XX-B01:PROG`.

## 2. Before you start

- Real SINTRAN: base8 (md5 `76b596e9e24c9029ed741b1387aa7eae`), SYSTEM. base8 already holds
  (SYSTEM)LINKER-B01:HELP and :INIT (with no date set); the install writes them again.
- sintranx: the m19 test root, SYSTEM.
- Start the installer by its full name with the volume, `(211224B01-XX-01D:FLOPPY-USER)IN-LINK-XX-B01`.

## 3. What was typed, and every question with its answer

Real SINTRAN, boot 242:

```
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0          (enters it as DIR INDEX 40 : 211224B01-XX-01D)
@(211224B01-XX-01D:FLOPPY-USER)IN-LINK-XX-B01
  MESSAGE boxes: INSTALLATION OF ND LINKER; IN-LINK-XX-B01:PROG and :XCOM will be copied to
  SYSTEM and deleted when installation is finished or aborted
  >> Press "CR" to continue                                                 -> RETURN
  MESSAGE: IN-LINK-XX-B01:INST will be created on SYSTEM (your answers, defaults next time)
  >> Press "CR" to continue                                                 -> RETURN
  MESSAGE: termination handling defined on (SYSTEM)IN-LINK-XX-B01:PROG; IN-LINK-XX-B01:LOGG
  will be created on SYSTEM and must be deleted by hand after a good install
  >> Press "CR" to continue                                                 -> RETURN
  @disable-escape-func,,,
  @define-term-handl,b,(system)IN-LINK-XX-B01:PROG ?/cont
  @enable-term-handl,b,,,
  USER-BREAK TERMINATION ENABLED / FATAL-ERROR TERMINATION ENABLED
  MAIN INSTALLATION MENU: 1 Get start information, 2 Delete product files,
  3 Check environment and resources, 4 Copy product files, 5 Exit program, ? Help
  >>Which module do you want to execute? (default:'1'):                     -> RETURN
  GET START INFORMATION MODULE
  >>On which user do you want to place the domain? (default:'DOMAIN-USER'): -> RETURN
  >>On which user do you want to place the utility files? (default:'UTILITY'): -> RETURN
  >>Which module do you want to execute? (default:'2'):                     -> 3
  CHECK ENVIRONMENT MODULE
  The computer's SINTRAN environment is ok.
  Subsystem BACKUP-SYSTEM exists.
  User SYSTEM / DOMAIN-USER / UTILITY has enough free pages.
  User SYSTEM / DOMAIN-USER / UTILITY has enough free object entries.
  The environment is OK.
  >>Which module do you want to execute? (default:'4'):                     -> RETURN
  COPYING OF FILES START
  Copying the file: LINKER-B01:HELP to user SYSTEM
  Copying the file: LINKER-B01:INIT to user SYSTEM
  Copying the file: LINKER-B01:DOM to user DOMAIN-USER
  Copying the file: LINKER-AUTO:JOB to user UTILITY
  Copying the file: LINKER-AUTO-5ASM:JOB to user UTILITY
  Copying the file: LINKER-AUTO-FORT:JOB to user UTILITY
  You have pressed ESCAPE !   (the script's ESC, see section 7)
  The copy program is aborted. The files may be incomplete and the copying module should be
  restarted. Before you restart the copying module you must run module 2 ...
  >> Press "CR" to continue
  YOU HAVE ABORTED THE PROGRAM
  USER-BREAK / FATAL-ERROR TERMINATION WILL BE DISABLED
  >>Do you want to copy IN-LINK-XX-B01:INST to floppy number 1? :          -> (script typed EXIT: "This is a YES/NO question!")
```

Module 2 was not run. Module 5 and the final YES/NO question were not answered.

## 4. Files the install made

Real SINTRAN, boot 242, from the pack's file list before and after (the system's own output and error-log files
left out):

| User | File | Bytes | Pages |
|---|---|---|---|
| SYSTEM | LINKER-B01:HELP (rewritten; 94 pages before) | 191618 | 96 |
| SYSTEM | LINKER-B01:INIT (rewritten) | 25 | 1 |
| SYSTEM | IN-LINK-XX-B01:INST | 337 | 1 |
| SYSTEM | IN-LINK-XX-B01:LOGG | 908 | 1 |
| DOMAIN-USER | LINKER-B01:DOM | 724992 | 354 |
| UTILITY | LINKER-AUTO:JOB | 878 | 1 |
| UTILITY | LINKER-AUTO-5ASM:JOB | 1382 | 1 |
| UTILITY | LINKER-AUTO-FORT:JOB | 2809 | 2 |
| UTILITY | LINKER-AUTO-PLNC:JOB | 1431 | 1 |
| UTILITY | LINKER-AUTO-COB:JOB | 1416 | 1 |
| UTILITY | LINKER-AUTO-PASC:JOB | 1412 | 1 |
| UTILITY | LINKER-AUTO-SIMU:JOB | 1412 | 1 |
| UTILITY | LINKER-AUTO-ADA:JOB | 1400 | 1 |
| UTILITY | LINKER-AUTO-COR:JOB | 1407 | 1 |
| UTILITY | LINKER-AUTO-C:JOB | 1613 | 1 |
| UTILITY | LINKER-AUTO-BASC:JOB | 1407 | 1 |

All eleven LINKER-AUTO job files are on the pack, though the screen shows only three copy lines before the ESC;
whether the later files are complete is not measured yet. md5 of each file: not measured yet (the pack is kept,
see 9). IN-LINK-XX-B01:PROG and :XCOM are not in SYSTEM afterwards.

## 5. How to check it worked

Not measured yet (no ND Linker run on the boot 242 pack).

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (boot 242) | sintranx m19 | Same? |
|---|---|---|---|
| Start, modules 1 | as in 3 | intro, menu, module 1 with the same defaults | SAME as far as recorded |
| Module 3 | `Subsystem BACKUP-SYSTEM exists.`, the page and object-entry checks, `The environment is OK.` | `BACKUP-SYSTEM is not found`, the page and object-entry checks, then stops at MON 215B (directory/user 000006B, object 5B, `(DOMAIN-USER)LINKAGE-LOAD-H02:LINK`, P=074261): the open-count word of a :LINK file is not measured | DIFFERS: real SINTRAN passes the 215B check |
| Module 4 | copies (section 4) | not reached | - |

Earlier real-SINTRAN try, boot 195: the installer was never started (the row's `FILE-STATISTICS` without a second
parameter asked `OUTPUT FILE:` and took the installer's name as the answer); no files made.

## 7. Known problems

- sintranx: the 215B stop is sintranx's own. ndmonlib does not know the open count of a :LINK file it did not make
  itself (ndmonlib docs/BUGS.md M48). On real SINTRAN L, 215B's worker DROBJ (segment 006-S3FS, 104037B to 104407B)
  checks only the directory, user and object indices, then reads the stored 64-byte entry with ROBJE and hands it
  back; it does not look at the open-file table
  ([carve page](../../../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/215B-GetObjectEntry/README.md),
  "Index resolve" and "Read the object entry"). Boot 242 confirms real SINTRAN goes past this check. The words
  215B gave back were not captured in boot 242.
- Boot 242's own script pressed ESC during module 4 and typed EXIT at a YES/NO question; a clean real-SINTRAN run
  to module 5 is still to do.

## 8. Not measured yet

- A real-SINTRAN run through module 4 without ESC, then module 5; md5 of every file made.
- The 32-bit words real SINTRAN's 215B gives back for (DOMAIN-USER)LINKAGE-LOAD-H02:LINK.
- A test that the installed ND Linker runs.

## 9. Sources

- WSL `~/mlow-keep/b242-transcript.txt`, `b242-images.txt`, `b242-files-before.txt`, `b242-files-after.txt`,
  pack `b242-pack/` (boot 242, real SINTRAN; read for this page).
- WSL `~/mlow-keep/b195-session.log`, `b195-files-diff.txt` (boot 195).
- new-planc repository, `tools/image/lane2-commands/MLA-ILK.cmds` (header, sintranx m19 result).
- WSL `~/app-keep/sys-inl3-m19` (sintranx run).

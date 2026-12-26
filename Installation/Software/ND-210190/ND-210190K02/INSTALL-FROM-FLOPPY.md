# Installing FORTRAN-500 K02 from floppy

> Status: COMPLETE on real SINTRAN (installed, compiled; link needs more, see 7). sintranx m19: stops at the environment check (test root has no Linkage-Loader or Backup-System).
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210190K02-XX-01D` | `nd-210190-k02-d1-7cde7e41` (archive image ND-disk-00093) | `7cde7e416ca1ec59c9698dc06896d4a0` | 1 of 1 |

The catalogue also holds a second image of the same volume, `nd-210190-k02-d1-f6dc51b1`
(md5 `f6dc51b14ab849a88bf3eca129ded1c1`); it was not used. Installer on the floppy:
`(FLOPPY-USER)IN-FORT-XX-K02:PROG`.

## 2. Before you start

- **Pack:** a copy of `NLL.IMG` (md5 starts `ea6f132b`) with the reentrant ND-500 monitor and
  LINKAGE-LOAD-H02 installed, plus `(SYSTEM)EXCEPT-LIB-D02:NRF` from floppy `210511D02-XX-01D`
  (that floppy has no installer; the file was put on with ndtool).
- **Why:** on nd100x's plain `ND5000.IMG` the installer's "Check environment" step refuses:
  `The subsystem LINKAGE-LOADER is not found.` and `No (SYSTEM)EXCEPT-LIB-D:NRF !`.
  See [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).
- **Logged in as:** SYSTEM, terminal 39.

## 3. What was typed, and every question with its answer

```
@(210190K02-XX-01D:FLOPPY-USER)IN-FORT-XX-K02
>> Press "CR" to continue                                         -> RETURN
>>Select module (default:'1'):                                    -> RETURN
>>On which user do want to place the files of the product (default:'SYSTEM'):  -> RETURN
>>Give your choice (1, 2 or 3) (default:'1'):   (FORTRAN-TPS: 1 No, 2 Yes, 3 Only TPS) -> RETURN
>>Select module (default:'2'):                                    -> RETURN
>>Do you want to delete previous version of the product :         -> N
>>Do you want to delete former revision of the product :          -> N
>>Do you want to delete current version of the product :          -> N
>>Select module (default:'3'):                                    -> RETURN
>>Select module (default:'4'):                                    -> RETURN
>> Press "CR" to continue                                         -> RETURN
>> Press "CR" to continue                                         -> RETURN
>>Select module (default:'5'):   (5 = Exit)                       -> RETURN
>>Do you want to save the installation parameters :               -> not answered; session logged out
```

The three delete questions are YES/NO: RETURN is refused there.

## 4. Files the install made

All in SYSTEM, 19 new files, none removed (list from the pack before and after):

| File | Pages |
|---|---|
| FORTRAN-500-K02:PSEG | 152 |
| FORTRAN-500-K02:DSEG | 47 |
| FORTRAN-500-K02:LINK | 10 |
| FORTRAN-LIB-K02:NRF | not measured yet |
| IN-FORT-XX-K02:PROG, :RSRC, :INST, :LOGG | not measured yet |
| IN-FORT-K02-01 .. -04:MODE and :LIST | not measured yet |
| X-COM-039:MODE, X-COM-039:SAVE, TEMP-FILE-39D:TEMP | not measured yet |

Changed: `(SYSTEM)DESCRIPTION-FILE:DESC` (md5 starts `f5764200` before, `b76ca23e` after).
`(DOMAIN-USER)DESCRIPTION-FILE:DESC` did not change (`713b8ce5`). The md5 of each new file:
not measured yet.

The installer's mode files run the Linkage-Loader: SET-AUTO-LINK and SET-AUTO-LOAD
(SYSTEM)FORTRAN-LIB-K02, a FORTRAN-LIB-K02 domain (SET-SEG-NUM 30D, TOTAL-SEGMENT-LOAD
FORTRAN-LIB-K02 and EXCEPT-LIB-D). It ends with: "Remember to append these lines to the
ND500-HENT file on user SYSTEM: @ND-500-MONITOR / DEFINE-STANDARD-DOMAIN FORTRAN-500-K02
(SYSTEM)FORTRAN-500-K02".

## 5. How to check it worked

- In ND-500-MONITOR, `LIST-STANDARD-DOMAINS` shows
  `FORTRAN-500-K02 (Standard domain is initialized)`, segments (SYSTEM)FORTRAN-500-K02:PSEG and
  :DSEG. Typing the DEFINE-STANDARD-DOMAIN line the installer asks for then answers
  `ND-500(0) error: Name already used`.
- Source (SYSTEM)HI:SYMB, `PROGRAM HI / WRITE(1,*) 'HI' / END`. `ND FORTRAN-500-K02` prints
  `ND-500 ANSI 77 FORTRAN COMPILER - 210190K02`, prompt `FTN:`.
  `COMPILE HI,"HI-L","HI-O"` prints `3 LINES COMPILED. - NO MESSAGES - PROGRAM SIZE=58 DATA SIZE=108 COMMON SIZE=0`
  and makes HI-L:SYMB and HI-O:NRF.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx | Same? |
|---|---|---|---|
| Installer start, `(210190K02-XX-01D:FLOPPY-USER)IN-FORT-XX-K02` | starts | m18: the name does not reach the floppy; m19: starts | SAME on m19 |
| Modules 1 and 2, every answer as in 3 | as in 3 | the same; the deletes print `No files deleted!` | SAME |
| Module 3, check environment | passes (the pack has both) | `The subsystem BACKUP-SYSTEM is not found.` / `The subsystem LINKAGE-LOADER is not found.` / `The environment is NOT OK. You cannot COPY before environment is ok!` | DIFFERS in set-up, not in sintranx |
| Modules 4 and 5, save question | as in 3 | not reached | - |

**Real SINTRAN, boot 177 of MON lane low** (2026-12-26; base8 md5
`76b596e9e24c9029ed741b1387aa7eae`, floppy md5 `7cde7e41...`; WSL `~/mlow-keep/b177-*`).
Typed: `ENTER-DIRECTORY 210190K02-XX-01D,F-D-1,,,`, then
`(210190K02-XX-01D:FLOPPY-USER)IN-FORT-XX-K02`. The short form `(FLOPPY-USER)IN-FORT-XX-K02`
answers `NO SPACE IN DEFAULT DIRECTORIES`. The install did not finish: the run's script answers
were out of step. The questions shown, in order: `>> Press "CR" to continue`, `>>Select module
(default:'1'):`, `>>On which user do want to place the files of the product (default:'SYSTEM'):`,
`>>Give your choice (1, 2 or 3) (default:'1'):`, `>>Select module (default:'2'):`, then
`>>Do you want to save the installation parameters :`, where the later commands typed by the
script were refused (`ERROR`). Files made in SYSTEM (from the pack's file list before and after):

| File | Bytes | Pages |
|---|---|---|
| IN-FORT-XX-K02:PROG | 193658 | 66 |
| IN-FORT-XX-K02:RSRC | 21910 | 11 |
| IN-FORT-XX-K02:INST | 0 | 0 |
| IN-FORT-XX-K02:LOGG | 0 | 1 |
| X-COM-001:MODE | 109 | 1 |
| X-COM-001:SAVE | 67282 | 33 |
| TEMP-FILE-1D:TEMP | 0 | 0 (already there; its date changed) |

The PROG, RSRC and SAVE sizes are the same as on sintranx m19 below; md5 of the real files: not
measured yet.

**The sintranx m19 run** (sintranx 22e5102, ndmonlib 4a34b1c, 2026-12-26, a fresh private copy of
the test root, SYSTEM). Set-up to match the real pack: floppy `210511D02-XX-01D` (md5
`a1ffea6503f22440d06217873f3c0039`) entered, then `CREATE-FILE (SYSTEM)EXCEPT-LIB-D02:NRF,0`,
`COPY-FILE (SYSTEM)EXCEPT-LIB-D02:NRF,(210511D02-XX-01D:FLOPPY-USER)EXCEPT-LIB-D02:NRF`, then the
FORTRAN floppy. The installer checks the environment by writing a mode file with
`@LIST-REENTRANT LINKAGE-LOADER` (and BACKUP-SYSTEM) and reading the answer (reported by the
application lane from the MON log; not read for this page). The test root's SEGMENTS.JSON has no
segment named BACKUP-SYSTEM or LINKAGE-LOADER (checked 2026-12-26: the only name with either word
is DS-BACKUP), so the answer is right for that root (plan question 117).

Files the sintranx run made in SYSTEM (from the root's file list before and after; host side
files `.xat` left out):

| File | Bytes | md5 |
|---|---|---|
| EXCEPT-LIB-D02:NRF (the set-up copy) | 19013 | `ffe9771e3cd3dd00d05350afc551f3b5` |
| IN-FORT-XX-K02:PROG | 193658 | `98a633a571368e6b5aff783719e21bd8` |
| IN-FORT-XX-K02:RSRC | 21910 | `59ec1b34fb5034fe85c4c8098210a3ee` |
| IN-FORT-XX-K02:INST | 0 | - |
| IN-FORT-XX-K02:LOGG | 527 | `3f05dd34df80676bcd7d974cdd88d3a3` |
| X-COM-036:MODE | 37 | `2ccd3d3f5c2a0bb7239ba86be93831d8` |
| X-COM-036:SAVE | 67282 | `fb17b90ecc8e4d18c60eeb000a2c1193` |
| TEMP-FILE-36D:TEMP | 0 | - |

USERS.JSON changed; nothing removed. sintranx also wrote one new `.xat` host file beside each
existing SYSTEM file (147); why is not known yet.

**Real SINTRAN, boot 254 of MON lane low, row MLA-F5K4** (2026-12-26; base8 md5
`76b596e9e24c9029ed741b1387aa7eae`, floppy md5 `7cde7e41...`, SYSTEM; WSL `~/mlow-keep/b254-transcript.txt`,
`b254-files-diff.txt`, read for this page). Typed: `ENTER-DIRECTORY,,FLOPPY-DISC-1,0`, then
`(210190K02-XX-01D:FLOPPY-USER)IN-FORT-XX-K02`. Module 1: RETURN at "On which user do want to place
the files of the product (default:'SYSTEM')" and at the FORTRAN-TPS choice (default 1). Module 2:
`N` at the delete questions for the previous version, the former revision and the current
version. Module 3 refused:

```
The subsystem LINKAGE-LOADER is not found.
No  (SYSTEM)EXCEPT-LIB-D:NRF  !
The environment is NOT OK. You cannot COPY before environment is ok!
>>Select module (default:'3'):
```

and it came back the same at each later RETURN, so module 4 never ran. base8 has neither the
Linkage-Loader nor the exception library, which is the refusal section 2 already describes. Files
made in SYSTEM: X-COM-001:MODE (37 bytes), X-COM-001:SAVE (67282 bytes, 33 pages),
IN-FORT-XX-K02:PROG (193658 bytes, 66 pages), IN-FORT-XX-K02:RSRC (21910 bytes, 11 pages),
IN-FORT-XX-K02:INST (0 bytes), IN-FORT-XX-K02:LOGG (0 bytes, 1 page). A rerun needs a pack with the
Linkage-Loader installed and `(SYSTEM)EXCEPT-LIB-D02:NRF` put on first.

## 7. Known problems

- Linking HI with the Linkage-Loader (`SET-DOMAIN "HI-F"`, `OPEN-SEGMENT "HI-F"`,
  `LOAD-SEGMENT HI-O`) leaves #EXCEPT, #FIO, #DAT, #CLS undefined and EXIT is refused
  (`Undefined entries on the last used segment / WARNING: last command was not executed`).
  Which library load makes the link complete: not measured yet on this page.
- Plan question 117 (new-planc test-system-layout page): the installer's environment check on
  sintranx.

## 8. Not measured yet

- md5 and size of each file made.
- The answer to "save the installation parameters" and what it writes.
- The sintranx run past module 3 (needs the test root to hold the Linkage-Loader and Backup-System, plan question 117).
- A real-SINTRAN rerun to the end with the before/after file diff kept (boot 177 stopped early, see 6) (install module 4, BACKUP-SYSTEM COPY). Boot 227, meant as
  the rerun of boot 205, never started (the emulator ran 0 instructions, WSL `~/mlow-keep/b227-session.log`);
  boot 254 ran on base8 without the Linkage-Loader and the exception library, and module 3 refused (section 6).

## 9. Sources

- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md`, question 52
  ("ND's installer on lane 2, measured", 2026-12-23).
- WSL `~/app-keep/f5-nll/drv-answers.txt` (questions and answers, read for this page),
  `transcript.txt`; `~/app-keep/f5-nd5000` (the refused check); `~/app-keep/f5hi`, `f5hi-b` (compile).
- new-planc repository, `tools/image/lane2-commands/MLA-F5K.cmds` and `MLB109.cmds`.
- WSL `~/mlow-keep/b177-session.log`, `b177-images.txt`, `b177-files-diff.txt` (boot 177, read for this page).
- WSL `~/mlow-keep/b254-transcript.txt`, `b254-images.txt`, `b254-files-diff.txt` (boot 254, read for this page).
- WSL `~/app-keep/sys-f5k19-m19` (sintranx m19 run: n.txt, before.txt, after.txt, MON logs).

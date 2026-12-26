# Installing FORTRAN-500 K02 from floppy

> Status: COMPLETE on real SINTRAN (installed, compiled; link needs more, see 7). sintranx: not run yet.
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
| Whole install | as above | not run yet (needs the Linkage-Loader as an ND-500 program) | - |
| Installer start by name with the floppy entered | `(210190K02-XX-01D:FLOPPY-USER)IN-FORT-XX-K02` starts it | plain and `(FLOPPY-USER)` names do not reach the floppy (sintranx m18) | DIFFERS |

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
- The whole run on sintranx.
- A real-SINTRAN rerun with the before/after file diff kept: boot 177 (FORTRAN K02) and boot 205
  (install module 4, BACKUP-SYSTEM COPY) of MON lane low, WSL `~/mlow-keep/b177-*`, `~/mlow-keep/b205-*`.

## 9. Sources

- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md`, question 52
  ("ND's installer on lane 2, measured", 2026-12-23).
- WSL `~/app-keep/f5-nll/drv-answers.txt` (questions and answers, read for this page),
  `transcript.txt`; `~/app-keep/f5-nd5000` (the refused check); `~/app-keep/f5hi`, `f5hi-b` (compile).
- new-planc repository, `tools/image/lane2-commands/MLA-F5K.cmds` and `MLB109.cmds`.

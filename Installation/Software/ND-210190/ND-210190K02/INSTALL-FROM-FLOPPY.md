# Installing FORTRAN-500 K02 from floppy

> Status: COMPLETE on real SINTRAN (installed, compiled; link needs more, see 7). sintranx: runs up to the environment check, which needs the Linkage-Loader and the Backup-System.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210190K02-XX-01D` | `nd-210190-k02-d1-7cde7e41` (archive image ND-disk-00093) | `7cde7e416ca1ec59c9698dc06896d4a0` | 1 of 1 |

The catalogue also holds a second image of the same volume, `nd-210190-k02-d1-f6dc51b1`
(md5 `f6dc51b14ab849a88bf3eca129ded1c1`); it was not used. Installer on the floppy:
`(FLOPPY-USER)IN-FORT-XX-K02:PROG`.

## 2. Before you start

- **Products that must be installed first:** the reentrant ND-500 monitor and the Linkage-Loader
  (LINKAGE-LOAD-H02), plus the file `(SYSTEM)EXCEPT-LIB-D02:NRF` from floppy `210511D02-XX-01D`
  (that floppy has no installer; the file was put on with ndtool).
- **Without them** the installer's "Check environment" step refuses:
  `The subsystem LINKAGE-LOADER is not found.` and `No  (SYSTEM)EXCEPT-LIB-D:NRF  !`.
  See [../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md).
- **Logged in as:** SYSTEM, terminal 39.

## 3. What was typed, and every question with its answer

```
@ENTER-DIRECTORY,,FLOPPY-DISC-1,0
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
>>Do you want to save the installation parameters :               -> not measured (the session was logged out)
```

The three delete questions are YES/NO: RETURN is refused there.

Start the installer by its full name. The short form `(FLOPPY-USER)IN-FORT-XX-K02` answers
`NO SPACE IN DEFAULT DIRECTORIES`.

## 4. Files the install made

All in SYSTEM, 19 new files, none removed (list from the pack before and after):

| File | Pages |
|---|---|
| FORTRAN-500-K02:PSEG | 152 |
| FORTRAN-500-K02:DSEG | 47 |
| FORTRAN-500-K02:LINK | 10 |
| FORTRAN-LIB-K02:NRF | not measured yet |
| IN-FORT-XX-K02:PROG, :RSRC, :INST, :LOGG | 66, 11, 0, 1 |
| IN-FORT-K02-01 .. -04:MODE and :LIST | not measured yet |
| X-COM-039:MODE, X-COM-039:SAVE, TEMP-FILE-39D:TEMP (39 is the terminal number) | not measured yet |

Changed: `(SYSTEM)DESCRIPTION-FILE:DESC`. `(DOMAIN-USER)DESCRIPTION-FILE:DESC` did not change. The md5 of each new file:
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

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Installer start, `(210190K02-XX-01D:FLOPPY-USER)IN-FORT-XX-K02` | starts | starts | SAME |
| Modules 1 and 2, every answer as in 3 | as in 3 | the same; the deletes print `No files deleted!` | SAME |
| Module 3, with everything of section 2 in place | passes | not run yet | - |
| Module 3, without the Linkage-Loader | refuses, text below | `The subsystem BACKUP-SYSTEM is not found.` / `The subsystem LINKAGE-LOADER is not found.` / `The environment is NOT OK. You cannot COPY before environment is ok!` (neither was installed) | the same kind of refusal |
| Modules 4 and 5, save question | as in 3 | not reached | - |

The refusal on real SINTRAN, on a pack with neither the Linkage-Loader nor the exception library:

```
The subsystem LINKAGE-LOADER is not found.
No  (SYSTEM)EXCEPT-LIB-D:NRF  !
The environment is NOT OK. You cannot COPY before environment is ok!
>>Select module (default:'3'):
```

It comes back the same at each later RETURN, and module 4 never runs. The installer makes the check with a mode
file that holds `@LIST-REENTRANT LINKAGE-LOADER` (and BACKUP-SYSTEM) and reads the answer.

Files the installer leaves in SYSTEM when it stops at module 3, with the md5 measured on sintranx:

| File | Bytes | md5 |
|---|---|---|
| IN-FORT-XX-K02:PROG | 193658 | `98a633a571368e6b5aff783719e21bd8` |
| IN-FORT-XX-K02:RSRC | 21910 | `59ec1b34fb5034fe85c4c8098210a3ee` |
| IN-FORT-XX-K02:INST | 0 | - |
| IN-FORT-XX-K02:LOGG | 527 (0 bytes, 1 page on real SINTRAN) | `3f05dd34df80676bcd7d974cdd88d3a3` |
| X-COM-nnn:MODE (nnn = terminal number) | 37 | `2ccd3d3f5c2a0bb7239ba86be93831d8` |
| X-COM-nnn:SAVE | 67282 | `fb17b90ecc8e4d18c60eeb000a2c1193` |
| TEMP-FILE-nnD:TEMP | 0 | - |

The PROG, RSRC and SAVE sizes are the same on real SINTRAN.

`EXCEPT-LIB-D02:NRF` (19013 bytes, md5 `ffe9771e3cd3dd00d05350afc551f3b5`) can also be copied inside SINTRAN. With
the floppy `210511D02-XX-01D` (md5 `a1ffea6503f22440d06217873f3c0039`) entered:

```
@CREATE-FILE (SYSTEM)EXCEPT-LIB-D02:NRF,0
@COPY-FILE (SYSTEM)EXCEPT-LIB-D02:NRF,(210511D02-XX-01D:FLOPPY-USER)EXCEPT-LIB-D02:NRF
```

(done on sintranx).

## 7. Known problems

- Linking HI with the Linkage-Loader (`SET-DOMAIN "HI-F"`, `OPEN-SEGMENT "HI-F"`,
  `LOAD-SEGMENT HI-O`) leaves #EXCEPT, #FIO, #DAT, #CLS undefined and EXIT is refused
  (`Undefined entries on the last used segment / WARNING: last command was not executed`).
  Which library load makes the link complete: not measured yet on this page.

## 8. Not measured yet

- md5 and size of each file made by modules 4 and 5.
- The answer to "save the installation parameters" and what it writes.
- The sintranx run past module 3.

## 9. Sources

- norskdata-software-archive `catalog/floppies.json` (the floppy records).

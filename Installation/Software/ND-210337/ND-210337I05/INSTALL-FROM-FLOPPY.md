# Installing Backup-System I05 from floppy

> Status: COMPLETE on real SINTRAN: installed, the DMA-Server segment made, `Installation finished`, and
> `@BACKUP-SYSTEM` prints `BACKUP-SYSTEM ver I05 881107`.
> sintranx: PARTIAL. It installs and `@BACKUP-SYSTEM` starts (`Ba-sy:`), but the installer's last mode job stops
> inside RT-LOADER, so the DMA-Server segment is not made and the last two questions never come.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppy

| Volume name | Catalogue id | Image md5 |
|---|---|---|
| `210337I05-XX-01D` | `nd-210337-i05-d1-39598299` | `395982991324b9425ecceaf71552f266` |
| `210337I05-XX-01D` (second image of the same volume) | `nd-210337-i05-d1-bd439179` | `bd439179631dec86b87427c1464f8ce2` |

The runs below used the first image. Files on it (user FLOPPY-USER, read with `ndtool -t`):

| File | Bytes | Date on the floppy |
|---|---|---|
| INST-BASY-I05:PROG | 181422 | 1988-11-09 |
| RESERVE-SYSTEM:MODE | 2692 | 1985-05-23 |
| RESERVE-SYSTEM:BATC | 1830 | 1985-05-23 |
| BACKUP-SERV-I05:PROG | 118574 | 1987-08-28 |
| BACKUP-SYS-I05:PROG | 245156 | 1987-05-08 |
| UE-ERMSG-EN-C05:ERR | 224512 | 1987-08-07 |

## 2. Before you start

- Log in as SYSTEM; the installer's mode job says it must run from SYSTEM.
- Terminal type 93 in the sintranx runs (`@SET-TERMINAL-TYPE ,93`).
- Enter the floppy and start the installer by its full name, `(volume:FLOPPY-USER)name`. For the FORTRAN-500 K02
  floppy the short form `(FLOPPY-USER)name` was refused on real SINTRAN (NO SPACE IN DEFAULT DIRECTORIES). For this
  floppy the short form was not tried.

## 3. What was typed, and every question with its answer

On sintranx, in order. Real SINTRAN asks the same questions; what differs is in section 6.

```
@SET-TERMINAL-TYPE ,93
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0
@(210337I05-XX-01D:FLOPPY-USER)INST-BASY-I05
<< Installation of Backup-System  version I >>
Wait.....
Checking resources on user SYSTEM....
OK!
>> Do you want to delete previous version of the BACKUP-SYSTEM if it exist ?
>> User SYSTEM, UTILITY and BPUN will be checked (Y/N):                     -> Y
--> Wait approx. 1 - 2 min.
>> Please specify which user you want the files BACKUP-SYS-I:PROG and
>> BACKUP-SERV-I:PROG copied to (default: UTILITY) :                        -> RETURN
>> Checking resources for user 'UTILITY'
>> OK!
   (the installer turns on user-break and fatal-error termination handling)
>> Copying the installation program INST-BASY-I to user SYSTEM
>> Copying RESERVE-SYSTEM:MODE to user SYSTEM
>> Copying RESERVE-SYSTEM:BATC to user SYSTEM
>> Copying BACKUP-SERV-I05:PROG to user UTILITY
>> Copying BACKUP-SYS-I05:PROG to user UTILITY
>> Should the BACKUP-SYSTEM be dumped reentrant (Y/N) ?                     -> Y
@DELETE-REENTRANT BACKUP                       (NO SUCH NAME - the installer says this is expected)
@DUMP-PROGRAM-REENTRANT BACKUP-SYSTEM-I (UTILITY)BACKUP-SYS-I
==> The installation program will make the mode file BACKUP-LOAD-I:MODE.
@MODE (SYSTEM)BACKUP-LOAD-I:MODE "BACKUP-LOAD-I:OUT"
@
```

The answer to the user question is a USER NAME: RETURN takes UTILITY (see gotcha G6 in
[../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](../../../INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md)).

**Two more questions.** The installer's own text has two more questions:
`Remove floppy <name> from station <n> unit <n> and type "CR"` and `>> Press "RETURN" to continue.`, and its
closing line `Installation finished`. They come on real SINTRAN (section 6). On sintranx none of them appeared:
the screen went back to @ after the mode job (section 7).

## 4. Files the install made

Real SINTRAN, from the pack's file list before and after (the system's own output and error-log files left out):

| Change | File | Bytes | Pages |
|---|---|---|---|
| new | (UTILITY)BACKUP-SERV-I05:PROG | 118574 | 58 |
| new | (UTILITY)BACKUP-SYS-I05:PROG | 245156 | 120 |
| new | (SYSTEM)BACKUP-LOAD-I:OUT (the mode job's output; md5 `0ebb6e289ed4fea7f2fb223f13f26f9f`) | 2827 | 2 |
| date changed | (SYSTEM)TEMP-FILE-1D:TEMP | 0 | 0 |
| already there, unchanged (same date and size) | (SYSTEM)BACKUP-LOAD-I:MODE | 2450 | 2 |
| new | reentrant segment 130B, BACKUP-SYSTEM-I | - | - |

sintranx, on a system that already had the older version H06:

| Change | File |
|---|---|
| removed (the old version) | UTILITY/BACKUP-H06:PROG |
| removed, copied again as INST-BASY-I | SYSTEM/INST-BASY-I05:PROG (the same bytes, md5 `294c835b...`) |
| new | SYSTEM/INST-BASY-I:PROG, RESERVE-SYSTEM:MODE, RESERVE-SYSTEM:BATC |
| new | SYSTEM/BACKUP-LOAD-I:MODE (2450 bytes), BACKUP-LOAD-I:OUT (1084 bytes) |
| new (the installer's own working files) | SYSTEM/X-COM-036:MODE (84 bytes), X-COM-036:SAVE, TEMP-FILE-36D:TEMP (0 bytes), TERM-HANDLING:SAVE |
| new | reentrant segment 213B, BACKUP-SYSTEM-I |
| unchanged (already there, same md5) | UTILITY/BACKUP-SERV-I05:PROG, UTILITY/BACKUP-SYS-I05:PROG |

UE-ERMSG-EN-C05:ERR from the floppy was not copied anywhere in this run.

## 5. How to check it worked

```
@LIST-REENTRANT          -> a new line: 0B 1B 213B BACKUP-SYSTEM-I
@BACKUP-SYSTEM
BACKUP-SYSTEM ver I05 881107
Ba-sy: EXIT
@
```

Both seen on sintranx; real SINTRAN shows segment 130B instead of 213B, and the `Ba-sy:` prompt was not captured there.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Up to the reentrant dump | the same questions and answers as section 3; it does not print the two `Copying RESERVE-SYSTEM` lines; it echoes `@ENABLE-TERM-HANDL,B,,,,` with `USER-BREAK TERMINATION ENABLED` / `FATAL-ERROR TERMINATION ENABLED`; after the reentrant question it prints `>> The message: NO SUCH FILE NAME is ok !` and the NO FREE SPACE note | as in section 3 | DIFFERS in the RESERVE-SYSTEM lines (why is not known) |
| The mode job BACKUP-LOAD-I:MODE | runs to its end; RT-LOADER `clear-segment,dmaseg` lists DMASRV, DMAFR, DMATO, DMASL and `DELETING THIS RT-PROGRAM(S)? yes`; `set-seg-file 0` with no message; `new-segment,dmaseg,2,,,,,` gives `NEW SEGMENT NO: 131`; `read-progfile (UTILITY)BACKUP-SERV-I,dmaseg,,,`, the four `declare-program` lines, then the LOOK-AT SEGMENT DMASEG patch (`READY:`, `-END`) | stops at the RT-LOADER line `set-seg-file 0` (section 7) | DIFFERS |
| `Remove floppy`, `Press "RETURN"`, `Installation finished` | `--> Directory 210337I05-XX-01D released.`, `Remove floppy 210337I05-XX-01D from station 1 unit 0 and type "CR"`, the termination-handling note, `>> Press "RETURN" to continue.`, two IMPORTANT boxes (append `@DUMP-PROGRAM-REENTRANT BACKUP-SYSTEM-I, (UTILITY)BACKUP-SYS-I05:PROG` to the DUMP-REENTRANT file; append (SYSTEM)BACKUP-LOAD-I:MODE to HENT-MODE), `<< Installation finished >>` | none of them came | DIFFERS |
| `LIST-REENTRANT` after | `0B 1B 130B BACKUP-SYSTEM-I` | `0B 1B 213B BACKUP-SYSTEM-I` | SAME line, other segment number |
| `@BACKUP-SYSTEM` after the install | `BACKUP-SYSTEM ver I05 881107` | `BACKUP-SYSTEM ver I05 881107`, `Ba-sy:` | SAME banner |
| No floppy, the installer on SYSTEM, `N` at the first question, ESC at the second | the `Undefined variable referenced` lines, both questions, the ESCAPE text ending `>> with the command: @(210337:FLOPPY-USER)INST-BASY-`, @ | the same | SAME (every byte from `<< Installation` to the end of the ESCAPE text) |
| No floppy, `Y` at the first question, ESC at the second | `--> Wait approx. 1 - 2 min.`, then the second question and the ESCAPE text | the same | SAME (every byte) |
| `SET-FIL-ACC (BPUN)BACKUP-E:BPUN RWD,RWD,RWD` and `LIST-FILES (BPUN)BACKUP,TERMINAL` after that | `NO SUCH FILE NAME`, and an empty list | `NO SPACE IN DEFAULT DIRECTORIES` for both | DIFFERS. The real pack had no user BPUN (only BPUN-FILES); the sintranx system had a user BPUN with 0 pages. Whether that is the cause is not known |

On real SINTRAN the keys were Y, RETURN, Y, and RETURN at the floppy and continue prompts.

## 7. Known problems

- **sintranx: RT-LOADER has no SET-SEGMENT-FILE.** The mode job's `BACKUP-LOAD-I:OUT` reads, in order:
  - four `@abort dmasl` / `dmafr` / `dmato` / `dmasrv` lines, each `ILLEGAL PARAMETER` (the RT programs do not exist
    yet on a first install);
  - `@unfix dmaseg`, `@schedule 503b`, `@rt-loader`, then `REAL TIME LOADER,  SINTRAN III VSX - L`;
  - `clear-segment,dmaseg` and `delete-seg-name,dmaseg,,`, each `SEGMENT NAME NOT DEFINED`;
  - `set-seg-file 0`: `RT-LOADER: the command SET-SEGMENT-FILE is not built`;
  - then `new-segment,dmaseg,2,,,,,` goes to SINTRAN as `ILLEGAL COMMAND`, and `*** BATCH JOB ABORTED ***`.

  The rest of the mode file never runs: the DMASEG segment, READ-PROGFILE of BACKUP-SERV-I, the four
  DECLARE-PROGRAM and CHANGE-RT-DESCRIPTION lines, and the RTOFF lines. So the DMA-Server segment DMASEG and its RT
  programs (DMASRV, DMAFR, DMATO, DMASL) are missing there, and what needs the DMA-Server is not tested.
- Real SINTRAN answers `SET-SEGMENT-FILE` in RT-LOADER with no message, both with 0 (above) and with 1 after segment
  file 1 is defined.

## 8. Not measured yet

- md5 of the two :PROG files on the real pack; the `Ba-sy:` prompt on real SINTRAN for I05.
- Why sintranx prints the two `Copying RESERVE-SYSTEM` lines and real SINTRAN does not.

## 9. Sources

- The program file INST-BASY-I05:PROG from the floppy (its text: the question lines and the mode file it writes).
- norskdata-software-archive `catalog/floppies.json` (the floppy records).

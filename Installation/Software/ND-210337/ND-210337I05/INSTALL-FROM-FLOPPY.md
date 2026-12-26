# Installing Backup-System I05 from floppy

> Status: PARTIAL. sintranx m21 installs it and `@BACKUP-SYSTEM` starts (`Ba-sy:`). The installer's last mode job
> stops inside RT-LOADER, so the DMA-Server segment is not made and the installer's last two questions never come.
> Real SINTRAN: COMPLETE (boot 244): installed, the DMA-Server segment made, `Installation finished`, and
> `@BACKUP-SYSTEM` prints `BACKUP-SYSTEM ver I05 881107` (section 6).
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 |
|---|---|---|
| `210337I05-XX-01D` | `nd-210337-i05-d1-39598299` | `395982991324b9425ecceaf71552f266` |
| `210337I05-XX-01D` (second image of the same volume) | `nd-210337-i05-d1-bd439179` | `bd439179631dec86b87427c1464f8ce2` |

The m19 and m21 runs below used the first image. Files on it (user FLOPPY-USER, read with `ndtool -t`):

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
  floppy the short form `(FLOPPY-USER)name` was refused on both machines (real SINTRAN boot 177: NO SPACE IN DEFAULT
  DIRECTORIES; sintranx m19: NO SUCH FILE NAME). For this floppy the short form was not tried.

## 3. What was typed, and every question with its answer

sintranx m21 run, in order:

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

**Questions that did not come.** The installer's own text has two more questions:
`Remove floppy <name> from station <n> unit <n> and type "CR"` and `>> Press "RETURN" to continue.`, and its
closing line `Installation finished` (read from the program file's text). In the m21 run none of them appeared:
the screen went back to @ after the mode job. Why is in section 7.

## 4. Files the install made

sintranx m21, from the root's file list before and after (md5 of each file; the `.xat` side files left out):

| Change | File |
|---|---|
| removed (the old version) | UTILITY/BACKUP-H06:PROG |
| removed, copied again as INST-BASY-I | SYSTEM/INST-BASY-I05:PROG (the same bytes, md5 `294c835b...`) |
| new | SYSTEM/INST-BASY-I:PROG, RESERVE-SYSTEM:MODE, RESERVE-SYSTEM:BATC |
| new | SYSTEM/BACKUP-LOAD-I:MODE (2450 bytes), BACKUP-LOAD-I:OUT (1084 bytes) |
| new (the installer's own working files) | SYSTEM/X-COM-036:MODE (84 bytes), X-COM-036:SAVE, TEMP-FILE-36D:TEMP (0 bytes), TERM-HANDLING:SAVE |
| new | reentrant segment 213B, BACKUP-SYSTEM-I |
| unchanged (already in the test root, same md5) | UTILITY/BACKUP-SERV-I05:PROG, UTILITY/BACKUP-SYS-I05:PROG |

UE-ERMSG-EN-C05:ERR from the floppy was not copied anywhere in this run.

Real SINTRAN, boot 244 (from the pack's file list before and after; the system's own output and error-log
files left out):

| Change | File | Bytes | Pages |
|---|---|---|---|
| new | (UTILITY)BACKUP-SERV-I05:PROG | 118574 | 58 |
| new | (UTILITY)BACKUP-SYS-I05:PROG | 245156 | 120 |
| new | (SYSTEM)BACKUP-LOAD-I:OUT (the mode job's output; md5 of the copy taken off the pack `0ebb6e289ed4fea7f2fb223f13f26f9f`) | 2827 | 2 |
| date changed | (SYSTEM)TEMP-FILE-1D:TEMP | 0 | 0 |
| already there, unchanged (same date and size) | (SYSTEM)BACKUP-LOAD-I:MODE | 2450 | 2 |
| new | reentrant segment 130B, BACKUP-SYSTEM-I | - | - |

md5 of the two :PROG files on the real pack: not measured yet.

## 5. How to check it worked

```
@LIST-REENTRANT          -> a new line: 0B 1B 213B BACKUP-SYSTEM-I
@BACKUP-SYSTEM
BACKUP-SYSTEM ver I05 881107
Ba-sy: EXIT
@
```

Both seen on sintranx m21. The DMA-Server segment DMASEG and its RT programs (DMASRV, DMAFR, DMATO, DMASL) were
NOT made (section 7), so anything in BACKUP-SYSTEM that needs the DMA-Server is not tested.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx | Same? |
|---|---|---|---|
| Up to the reentrant dump | boot 244: the same questions and answers as section 3; it does not print the two `Copying RESERVE-SYSTEM` lines; it echoes `@ENABLE-TERM-HANDL,B,,,,` with `USER-BREAK TERMINATION ENABLED` / `FATAL-ERROR TERMINATION ENABLED`; after the reentrant question it prints `>> The message: NO SUCH FILE NAME is ok !` and the NO FREE SPACE note | m21: as in section 3 | DIFFERS in the RESERVE-SYSTEM lines (cause not looked at) |
| The mode job BACKUP-LOAD-I:MODE | boot 244: runs to its end; RT-LOADER `clear-segment,dmaseg` lists DMASRV, DMAFR, DMATO, DMASL and `DELETING THIS RT-PROGRAM(S)? yes`; `set-seg-file 0` with no message; `new-segment,dmaseg,2,,,,,` gives `NEW SEGMENT NO: 131`; `read-progfile (UTILITY)BACKUP-SERV-I,dmaseg,,,`, the four `declare-program` lines, then the LOOK-AT SEGMENT DMASEG patch (`READY:`, `-END`) | m21: stops at the RT-LOADER line `set-seg-file 0` (section 7) | DIFFERS |
| `Remove floppy`, `Press "RETURN"`, `Installation finished` | boot 244: `--> Directory 210337I05-XX-01D released.`, `Remove floppy 210337I05-XX-01D from station 1 unit 0 and type "CR"`, the termination-handling note, `>> Press "RETURN" to continue.`, two IMPORTANT boxes (append `@DUMP-PROGRAM-REENTRANT BACKUP-SYSTEM-I, (UTILITY)BACKUP-SYS-I05:PROG` to the DUMP-REENTRANT file; append (SYSTEM)BACKUP-LOAD-I:MODE to HENT-MODE), `<< Installation finished >>` | m21: none of them came | DIFFERS |
| `LIST-REENTRANT` after | boot 244: `0B 1B 130B BACKUP-SYSTEM-I` | m21: `0B 1B 213B BACKUP-SYSTEM-I` | SAME line, other segment number |
| `@BACKUP-SYSTEM` after the install | boot 244: `BACKUP-SYSTEM ver I05 881107` (no `@` came back within 60 s; the prompt line was not captured) | m21: `BACKUP-SYSTEM ver I05 881107`, `Ba-sy:` | SAME banner |

**Real SINTRAN, boot 244 of MON lane low** (2026-12-26; base8 md5 `76b596e9e24c9029ed741b1387aa7eae`, floppy md5
`39598299...`, SYSTEM; WSL `~/mlow-keep/b244-*`). Typed: `ENTER-DIRECTORY,,FLOPPY-DISC-1,0`,
`(210337I05-XX-01D:FLOPPY-USER)INST-BASY-I05`, then Y, RETURN, Y, and RETURN at the floppy and continue prompts.
The terminal type was not set first.
| Earlier builds | - | m19: stops before the first question, at 317B DIRECTORY-STATISTICS of the floppy. m17 (no floppy): stops at 317B on `SET-FIL-ACC (BPUN)BACKUP-E:BPUN RWD,RWD,RWD` | - |
| No floppy, the installer on SYSTEM, `N` at the first question, ESC at the second | boot 98: the `Undefined variable referenced` lines, both questions, the ESCAPE text ending `>> with the command: @(210337:FLOPPY-USER)INST-BASY-`, @ | m23: the same | SAME (every byte from `<< Installation` to the end of the ESCAPE text) |
| No floppy, `Y` at the first question, ESC at the second | boot 136: `--> Wait approx. 1 - 2 min.`, then the second question and the ESCAPE text | m23: the same | SAME (every byte) |
| `SET-FIL-ACC (BPUN)BACKUP-E:BPUN RWD,RWD,RWD` and `LIST-FILES (BPUN)BACKUP,TERMINAL` after that | boot 136: `NO SUCH FILE NAME`, and an empty list | m23: `NO SPACE IN DEFAULT DIRECTORIES` for both | DIFFERS. base8 has no user BPUN (only BPUN-FILES); the test root has a user BPUN with 0 pages. Whether that is the cause is NOT VALIDATED |

**The sintranx m21 runs:** sintranx a5404df, Release build md5 `c12c35de8d86ffdbbf2c9080eaa2041a`, 2026-12-26.
Each on a private copy of the test root, SYSTEM. The first was the first step of a chain of three installs
(BACKUP-SYSTEM, then Linkage-Loader H02, then FORTRAN-500 K02, on one root). The second was the same install
alone, to keep the installer's working files.

## 7. Known problems

- **sintranx m21: RT-LOADER has no SET-SEGMENT-FILE.** The mode job's `BACKUP-LOAD-I:OUT` reads, in order:
  - four `@abort dmasl` / `dmafr` / `dmato` / `dmasrv` lines, each `ILLEGAL PARAMETER` (the RT programs do not exist
    yet on a first install);
  - `@unfix dmaseg`, `@schedule 503b`, `@rt-loader`, then `REAL TIME LOADER,  SINTRAN III VSX - L`;
  - `clear-segment,dmaseg` and `delete-seg-name,dmaseg,,`, each `SEGMENT NAME NOT DEFINED`;
  - `set-seg-file 0`: `RT-LOADER: the command SET-SEGMENT-FILE is not built`;
  - then `new-segment,dmaseg,2,,,,,` goes to SINTRAN as `ILLEGAL COMMAND`, and `*** BATCH JOB ABORTED ***`.

  The rest of the mode file never runs: the DMASEG segment, READ-PROGFILE of BACKUP-SERV-I, the four
  DECLARE-PROGRAM and CHANGE-RT-DESCRIPTION lines, and the RTOFF lines. The installer's working mode file
  X-COM-036:MODE holds only `@ENABLE-TERM-HANDLING,B,,,` and `@MODE (SYSTEM)BACKUP-LOAD-I:MODE "BACKUP-LOAD-I:OUT"`.
  Whether the aborted batch job is why the installer's last questions never came is not checked.
  The RT-LOADER command list is in ndmonlib `src/support/mon_rt_loader.c`.
- **Lane 2 has run SET-SEGMENT-FILE once**, as `SET-SEGMENT-FILE 1` after defining segment file 1, with no message
  (new-planc repository, `docs/measurements/ue-installer-commands-lane2-2026-12-21.md`, section 5.38).
  Boot 244 now shows `set-seg-file 0` inside RT-LOADER answered with no message (section 6).
- sintranx m19: MON 317B did not run DIRECTORY-STATISTICS for a floppy directory. m21 gets past it.

## 8. Not measured yet

- md5 of the two :PROG files on the real pack; the `Ba-sy:` prompt on real SINTRAN for I05.
- Why sintranx m21 prints the two `Copying RESERVE-SYSTEM` lines and real SINTRAN does not.
- (Answered by boot 244: after a mode job that runs to its end, `Remove floppy` and `Press "RETURN" to continue.`
  do come.)

## 9. Sources

- WSL `~/mlow-keep/b244-transcript.txt`, `b244-images.txt`, `b244-files-before.txt`, `b244-files-after.txt`,
  `b244-extract/BACKUP-LOAD-I.OUT`, pack `b244-pack/` (boot 244, real SINTRAN; read for this page).
- WSL `~/app-keep/sys-chbs-m21` (chain run: transcript n.txt, root file lists before.txt and after.txt, MON logs).
- WSL `~/app-keep/sys-bs21-m21` (the second run: n.txt, MON logs, and in `f/` the installer's files
  BACKUP-LOAD-I:MODE, BACKUP-LOAD-I:OUT, X-COM-036:MODE, X-COM-036:SAVE, TERM-HANDLING:SAVE).
- WSL `~/app-keep/sys-bs19-m19` (the m19 run).
- The program file INST-BASY-I05:PROG from the floppy (its text: the question lines and the mode file it writes).
- new-planc repository, `tools/image/lane2-commands/MLA-BS5.cmds` and `MLA-BASY.cmds` (headers).
- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md` (INST-BASY-I05 rows; round 29).

# Installing NOTIS-DS for ND-100 D04 from floppy

> Status: COMPLETE. Real SINTRAN (lane 2, boot 389) and sintranx (run sds32) both run the install to
> "The installation of NOTIS-DS for ND-500 version D04 completed.", and the installed DS-SERVICE-D04:PROG has
> 84 pages, 172032 bytes on both.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

## 1. The floppies

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `210691D04-XX-01D` | `nd-210691-d04-d1-73abcb7e` | `73abcb7e552e5690afdfc0771a2b8fd0` | 1 of 2 |
| `210691D04-XX-02D` | `nd-210691-d04-d2-fd949346` | `fd9493465927bf7e4f1207fc9ae076f4` | 2 of 2 |
| `210691D04-NO-01D` | `nd-210691-d04-d1-6c63dc47` | `6c63dc47a88af1bc62b484646245e825` | language floppy (Norwegian) |

Source: norskdata-software-archive `catalog/floppies.json`. The md5 of each copy was checked before it was mounted,
on both sides. Files on them (user FLOPPY-USER):

| Floppy | Files (bytes) |
|---|---|
| XX-01D | DS-XCOM-A06:PROG (151552), DS-INSTALL-D:XCOM (81031), INSTALL-DS-D:PROG (135168), DDBTABLES-G03:VTM (75320), DS-SEG1-D04:PROG (409600), DS-SEG2-D04:PROG (403456), DS-BDSEG-D04:BPUN (87467) |
| XX-02D | DS-DSSEG-D04:BPUN (119993), DS-DDSEG-D04:BPUN (131163), DS-SERVICE-D04:PROG (172032), DS-SUPPORT-D04:PROG (262144), ISAM-SERVICE-K:PROG (210944), BA-SEG1-D04:PROG (397312), DS-BSSEG-D04:BPUN (119285), DS-SUBSTITUTE:PROG (28672) |
| NO-01D | UE-RENAME-A01:PROG (38912), UE-ERMSG-NO-C06:ERR (247808), NOTIS-DS-NO-D04:PROG (403456), NOTIS-DS-NO-D04:CONF (154126), NOTIS-DS-NO-D04:NDPF (65536), DS-BACKUP-NO-D04:PROG (401408), BA-PICT-NO-D04:CONF (152898) |

Installer program: `(210691D04-XX-01D:FLOPPY-USER)INSTALL-DS-D:PROG`.

## 2. Before you start

- **Pack used (real SINTRAN):** `wp1w-ds.img`, md5 `b5eeb338e2f78058c6b72b5260a5a67f`. That pack already holds
  NOTIS-WP and NOTIS-DS C02 (installed on lane 2 earlier). Machine: ND-120/CX with ND-5000, SMD pack only.
- **Root used (sintranx):** a root made from that same pack by the NOTIS lane's converter (files with
  `ndtool -x --xat -d`, users from the pack's own user entries). Taken from the sintranx test root, not from the pack:
  DEVICES.JSON, the settings, SEGMENTS and SEGMENTS.JSON.
- **Users and space** (`ndtool -u` of the pack): NOTIS-DS 400 pages reserved, 1 used; NOTIS 9400 reserved, 8188 used.
  With 0 pages reserved for NOTIS-DS (an earlier sintranx root), the install takes another path and stops later; see
  section 7.
- **Logged in as / terminal type:** SYSTEM, `SET-TERMINAL-TYPE ,93`.
- The pack has no user ND-OPERATIONS; the installer prints "Illegal user name" for it on both sides (section 3).

## 3. What was typed, and every question with its answer

From the lane-2 transcript of boot 389; sintranx got the same lines.

```
@SET-TERMINAL-TYPE ,93
@ENTER-DIRECTORY,,FLOPPY-DISC-1,0
@LIST-DIRECTORIES-ENTERED,,TERMINAL
DIR INDEX 0 : DISC-75MB-1 UNIT 0 : PACK-ONE
DIR INDEX 40 : FLOPPY-DISC-1 UNIT 0 : 210691D04-XX-01D
@(210691D04-XX-01D:FLOPPY-USER)INSTALL-DS-D
--->  Start Installation of  NOTIS-DS
Please Wait     (Copying Two Files)
Copying File  DS-XCOM:PROG       ...
Copying File  DS-INSTALL-D:XCOM  ...
* Installation of NOTIS-DS  for ND-100  Version D04 *
= All questions have default answers (Def:). =
You may either have one database on each computer or
one for a set of computers. Will the database run
on this machine? (Def: Yes) @:                                  -> RETURN
Do you want to install the NOTIS-DS Backup System
on this machine? (Def: Yes) @:                                  -> N
User to hold the domains/files (Def: NOTIS) @:                  -> RETURN
Please wait ... checking user NOTIS.
Is there already a version of NOTIS-DS on this computer? (Def: Yes) @:   -> RETURN
Which language is it? (Def: "EN")                               -> SW
Which version is it? (Def: "C")                                 -> D
Do you want it to be deleted (not the old database)? (Def: Yes) @:       -> N
User area to hold the DATABASE files (Def: NOTIS-DS) @:         -> RETURN
Please wait ... checking user NOTIS-DS.
                                                                -> RETURN
If you want your existing database to be splitt onto two directories, you can
do this after the installation is finished by following the procedure explained
in the PD-sheet, section 6.
Copying files from the floppies
The file DDBTABLES-G03:VTM will not be copied. Existing version is OK.
Copying  file  from (210691D04-XX-01D:FLOPPY-USER)DS-SEG1-D04:PROG
                 to "(NOTIS)DS-SEG1-D04:PROG"
Copying  file  from (210691D04-XX-01D:FLOPPY-USER)DS-SEG2-D04:PROG
                 to "(NOTIS)DS-SEG2-D04:PROG"
Remove floppy 210691D04-XX-01D from drive 1, unit 0.
Insert floppy 210691D04-XX-02D  in  drive 1, unit 0, and press RETURN.   -> (floppy XX-02D) RETURN
Copying  file  from (210691D04-XX-02D:FLOPPY-USER)DS-SERVICE-D04:PROG
                 to "(NOTIS)DS-SERVICE-D04:PROG"
Illegal user name
       ^ENTER 'ND-OPERATION'
                            ^
Copying  file  from (210691D04-XX-02D:FLOPPY-USER)DS-SUBSTITUTE:PROG
                 to "(NOTIS)DS-SUBSTITUTE:PROG"
Copying  file  from (210691D04-XX-02D:FLOPPY-USER)ISAM-SERVICE-K:PROG
                 to "(NOTIS)ISAM-SERVICE-K:PROG"
Copying  file  from (210691D04-XX-02D:FLOPPY-USER)DS-SUPPORT-D04:PROG
                 to "(NOTIS)DS-SUPPORT-D04:PROG"
Copying  file  from (210691D04-XX-02D:FLOPPY-USER)DS-DSSEG-D04:BPUN
                 to "(NOTIS)DS-DSSEG-D04:BPUN"
Copying  file  from (210691D04-XX-02D:FLOPPY-USER)DS-DDSEG-D04:BPUN
                 to "(NOTIS)DS-DDSEG-D04:BPUN"
Remove floppy 210691D04-XX-02D from drive 1, unit 0.
Insert first language floppy in drive 1, unit 0 and press RETURN.       -> (floppy NO-01D) RETURN
Copying  file  from (210691D04-NO-01D:FLOPPY-USER)UE-ERMSG-NO-C06:ERR
                 to "(SYSTEM)UE-ERMSG-NO-C06:ERR"
The file UE-RENAME-A01:PROG will not be copied. Existing version is OK.
Copying  file  from (210691D04-NO-01D:FLOPPY-USER)NOTIS-DS-NO-D04:NDPF
                 to "(SYSTEM)NOTIS-DS-NO-D04:NDPF"
Copying  file  from (210691D04-NO-01D:FLOPPY-USER)NOTIS-DS-NO-D04:PROG
                 to "(NOTIS)NOTIS-DS-NO-D04:PROG"
Remove floppy 210691D04-NO-01D from drive 1, unit 0.
Do you want to install another language? (Def: No) @:          -> RETURN
Please wait ... writing the file DS-LOAD-D04:MODE
Illegal user name
      ^ENTER 'ND-OPERATION'
                           ^
If errors occur later in the procedure, then correct them in the file
(NOTIS)DS-LOAD-D04:MODE and run the file again.
Do you want to make NOTIS-DS ready for use? (Def: Yes) @:       -> RETURN
@MODE (NOTIS)DS-LOAD-D04:MODE,(NOTIS)DS-LOAD-D04:LIST            -> ESCAPE (typed by the lane-2 script while the mode file ran)
* The installation of NOTIS-DS for ND-500  version D04 completed. *
Include the next lines in the LOAD-MODE (or corresponding) file:
   @MODE (NOTIS)DS-LOAD-D04:MODE,,
   @(NOTIS)DS-SERVICE
   START-SERVER
Delete the file (SYSTEM)DS-INSTALL:XCOM
@
```

Floppy changes: XX-02D at "Insert floppy 210691D04-XX-02D", NO-01D at "Insert first language floppy". On lane 2 the
script changed the floppy in the drive before each of these prompts was printed (the transcript shows the change
before the prompt), then typed RETURN.

## 4. Files the install made

Made with `ndtool -t` of the pack before and after boot 389 (new lines only):

| User | File (name:type) | Bytes | Pages |
|---|---|---|---|
| SYSTEM | DS-INSTALL-D:XCOM | 81031 | 41 |
| SYSTEM | UE-ERMSG-NO-C06:ERR | 247808 | 121 |
| SYSTEM | NOTIS-DS-NO-D04:NDPF | 65536 | 32 |
| SYSTEM | DS-SERVICE-D04:PROG | 172032 | 84 |
| NOTIS | ISAM-SERVICE-K:PROG | 210944 | 81 |
| NOTIS | NOTIS-DS-NO-D04:PROG | 403456 | 116 |
| NOTIS | DS-LOAD-D04:MODE | 1559 | 1 |
| NOTIS | DS-LOAD-D04:LIST | 521 | 1 |

Files changed (not new): `(SYSTEM)SYSTEM-OUTPUT-1:SYMB` 7371 to 8424 bytes; `(SYSTEM)PMA-ERS-BUFFER:DATA` 2168 to
2188 bytes. `(NOTIS)DS-LOAD-EN-C02:LIST` (the C02 install's list) is no longer in the listing at the same place.
The copies the installer printed for DS-SEG1-D04, DS-SEG2-D04, DS-SERVICE-D04, DS-SUBSTITUTE, DS-SUPPORT-D04,
DS-DSSEG-D04 and DS-DDSEG-D04 to user NOTIS do not show in the diff: the listing lines for them are the same before
and after (they were on the pack already). md5 of each file: not measured yet.
`(SYSTEM)MLAMACIMG:DATA` (0 bytes) is made by the lane-2 runner, not by the install.

## 5. How to check it worked

```
@FILE-STATISTICS (SYSTEM)DS-SERVICE-D04:PROG,TERMINAL
FILE 113 : (PACK-ONE:SYSTEM)DS-SERVICE-D04:PROG;1
           (INDEXED FILE)
           PUBLIC ACCESS : READ
           FRIEND ACCESS : READ, WRITE, APPEND
           OWN ACCESS : READ, WRITE, APPEND, DIRECTORY
           OPENED 1 TIME
           CREATED 09.44.08  DECEMBER 16, 1988
           OPENED FOR WRITE 09.44.08  DECEMBER 16, 1988
           84 PAGES , 172032 BYTES IN FILE
```

The same check for `(NOTIS)DS-SERVICE-D04:PROG` gives 84 pages, 172032 bytes, and for `(NOTIS)DS-LOAD-D04:MODE`
1 page, 1559 bytes (boot 389). Starting the service itself was not checked here.

## 6. Real SINTRAN and sintranx

sintranx run sds32 (sintranx build m31, md5 `da072f1bf906a1982a72c7a1004f2122`), the same root and input as run sds31.

| Step | Real SINTRAN (lane 2, boot 389) | sintranx (sds31, sds32) | Same? |
|---|---|---|---|
| Log-in, floppy entered as directory index 40 | as section 3 | the same | SAME |
| Every question, in order | as section 3 | the same | SAME |
| Copies from XX-01D, XX-02D, NO-01D | as section 3 | the same | SAME |
| "Illegal user name / ^ENTER 'ND-OPERATION'" (twice) | printed | printed | SAME |
| End | "The installation of NOTIS-DS for ND-500 version D04 completed.", the LOAD-MODE lines, "Delete the file (SYSTEM)DS-INSTALL:XCOM" | the same | SAME |
| `FILE-STATISTICS (SYSTEM)DS-SERVICE-D04:PROG` | 84 PAGES, 172032 BYTES; access lines; OPENED 1 TIME | sds32: the same; file number 109 (real 113) and the dates differ | SAME (number and dates follow the clocks and the file order) |

## 7. Known problems

- Earlier sintranx roots copied from the sintranx test root gave NOTIS-DS and NOTIS 0 pages reserved. The install then
  printed "Giving NOTIS 8136 pages.", wrote `SET-PAR DATABASE.DEFAULT-DIRECTORY-DATABASE` with no value into
  DS-LOAD-D04:MODE, and DS-SERVICE-D04 stopped at MON 213B on the text "SET-PAR:@DA'" (run sds30). That was the set-up,
  not SINTRAN; with the pack's own reservations it does not happen.
- Before sintranx build m31, `FILE-STATISTICS` of the copy made by COPY-FILE said "the pages of an indexed file are not
  kept" (run sds31); fixed in ndmonlib (plan item M246), checked in sds32.

## 8. Not measured yet

- md5 of each installed file, on both sides.
- Whether `@MODE (NOTIS)DS-LOAD-D04:MODE,,` and `START-SERVER` bring the service up (not run in boot 389 beyond the
  installer's own mode job).
- The reentrant subsystems and segments after the install on sintranx: its root's segments came from the test root,
  not from the pack.

## 9. Sources

- The new-planc repository, `docs/measurements/notis-lane-2026-12-23.md`, sections "NOTIS-DS D04 install on sintranx
  m27 against boot 389" to "The FILE-STATISTICS difference after the DS D04 install".
- Lane-2 boot 389 records, kept in WSL `~/mlow-keep/b389-*` (transcript, session log, MON trace, files before, after
  and diff, input md5 list).
- sintranx runs in WSL `~/notis-lane/sx/sds31` and `~/notis-lane/sx/sds32` (transcript, MON logs, run log).
- norskdata-software-archive `catalog/floppies.json` for the floppy md5s and file lists.

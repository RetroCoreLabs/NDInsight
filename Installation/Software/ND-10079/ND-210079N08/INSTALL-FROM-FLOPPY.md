# Installing the NOTIS-WP N08 User Environment error messages (floppy SW-02D)

> Status: COMPLETE for this one floppy on real SINTRAN (the error-message file is installed).
> sintranx: the same files reported, the two error lines missing (see 6). The rest of the
> NOTIS-WP N08 set: not installed from floppy yet.
> Product: [../README.md](../README.md) (ND-10079 / ND-210079 NOTIS-WP)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `210079N08-SW-02D` | `nd-210079-n08-d2-228ca540` | `228ca540eb48eb12a4e9afc5fb8059e8` | disk 2 of the set |

Files on it (catalogue): UE-INST-C07:PROG and UE-ERMSG-SW-C06:ERR. The installer is
UE-INST-C07, which copies the Swedish User Environment error-message file.

## 2. Before you start

- Real SINTRAN: base8 (md5 `76b596e9e24c9029ed741b1387aa7eae`), SYSTEM. UE-INST-C07:PROG was
  put into SYSTEM before the boot (from the sintranx test root, md5
  `6681016056a60c9467a0844ec81ddde3`), so it is started by its plain name.

## 3. What was typed, and every question with its answer

```
@ENTER-DIRECTORY,,FLOPPY-DISC-1,0          (enters it as DIR INDEX 40 : 210079N08-SW-02D)
@UE-INST-C07
  Installation of UE-ERMSG files from floppy
  Please be aware of that all UE-ERMSG-xx-C:OLD files will be deleted. ...
  Undefined variable referenced
  @COPY-FILE "UE-ERMSG-<floppy_lng>-<version><floppyrev>:ERR" (<cpu>:FLOPPY-USER)UE-ERMSG-<floppy_lng>-<version>:ERR
  Undefined variable referenced
  @SET-FILE-ACCESS UE-ERMSG-<floppy_lng>-<version><floppyrev>:ERR",R,R,RWACD
  Copying the UE-ERMSG-SW-C file.....                 wait some seconds
  Installing of the UE-ERMSG files is finished, take a look at the file
  UE-INST-ERMSG-C:TEMP if the files are not properly installed. ...
@
```

No question is asked (one RETURN was typed after a 60 s wait).

## 4. Files the install made

Real SINTRAN, from the pack's file list before and after:

| User | File | Bytes | Pages |
|---|---|---|---|
| SYSTEM | UE-INST-ERMSG-C:TEMP | 222 | 1 |
| SYSTEM | UE-ERMSG-SW-C:ERR | 264448 | 130 |

Nothing else changed (apart from the system's own output and error-log files). md5 of the
two files: not measured yet (the pack is kept, see 9).

## 5. How to check it worked

`LIST-FILES UE-ERMSG-SW-C,,` gives `FILE 136 : (PACK-ONE:SYSTEM)UE-ERMSG-SW-C:ERR;1`.
`FILE-STATISTICS UE-ERMSG-SW-C06:ERR,TERMINAL` printed nothing (the file is named
UE-ERMSG-SW-C:ERR on the disc, not with the C06 version).

## 6. Real SINTRAN and sintranx

sintranx run sue7 of the NOTIS lane (WSL `~/notis-lane/sx/sue7`), the same volume
210079N08-SW-02D entered as DIR INDEX 40 (the image md5 of that run was not kept):

| Step | Real SINTRAN (boot 178) | sintranx (sue7) | Same? |
|---|---|---|---|
| Banner and warning text | as in 3 | the same | SAME |
| The two `Undefined variable referenced` lines with the COPY-FILE and SET-FILE-ACCESS templates | printed | not printed | DIFFERS |
| `Copying the UE-ERMSG-SW-C file.....` and the closing text | printed | printed | SAME |
| Files made | as in 4 | not measured yet | - |
| m23, installer on SYSTEM, NO floppy entered, RETURN three times | boot 161 had the floppy entered | the banner and warning text the same to the byte, then `The correct directory is not entered.`, an `Undefined variable referenced` line for `@RELEASE-DIRECTORY <cpu>`, `DIRECTORY NAME: `, @ | Not like for like: real SINTRAN without the floppy is not measured |

## 7. Known problems

- ndmonlib docs/BUGS.md M236 (open, cause NOT VALIDATED): the installer's `<floppyrev>` is
  undefined on real SINTRAN and has a value in sintranx, where MON 256B names
  `(210079N08-SW-02D:FLOPPY-USER)UE-ERMSG-SW-C06:ERR` as the source file on the floppy. The MON
  66B calls that return to 103357B are not the difference: they give the same answer on both
  machines (M236, ndmonlib d1ead1d). What does differ: sintranx makes one MON
  256B FullFileName call that real SINTRAN never makes. Real SINTRAN (boot 178,
  `b178-emulator.err`) makes 256B five times, the first answered error 56B and the rest with
  skip; sintranx (sue7 `run.log`) makes four for `UE-INST-ERMSG-C:TEMP` (the first answered
  NO SUCH FILE NAME) and then a fifth, type ERR, which it finds as UE-ERMSG-SW-C06 on the floppy.
  The program asks with the short floppy name `(210079:FLOPPY-USER)UE-ERMSG-SW-C` (MON lane low
  read it in memory at X, call #122, from 001275B; not read for this page); the longer
  `(210079N08-SW-02D:FLOPPY-USER)UE-ERMSG-SW-C` in sintranx's `run.log` is sintranx's own debug
  line, written after it has expanded the short name. That extra call is where the C06 comes from.
  Why real SINTRAN takes the other path is open; the NOTIS lane reads the two runs as the same up
  to a 117B read and a 62B call (not checked here). Which
  file sintranx makes: not measured yet.

## 8. Not measured yet

- md5 of the two files on both sides; the sintranx file list.
- Why real SINTRAN reports undefined variables and still copies the file.
- The other floppies of the NOTIS-WP N08 set.

## 9. Sources

- WSL `~/mlow-keep/b178-session.log`, `b178-transcript.txt`, `b178-images.txt`,
  `b178-files-diff.txt`, pack `b178-pack/ND5000.IMG.gz` (boot 178 of MON lane low, read for this page).
- WSL `~/notis-lane/sx/sue7/transcript.bin`, `drive.txt` (sintranx run).
- Floppy record: norskdata-software-archive `catalog/floppies.json`; image in WSL
  `~/notis-lane/fl/wpn08-228c` (md5 listed in `~/notis-lane/KEEP-floppies.md5`).

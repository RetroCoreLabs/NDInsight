# Installing the NOTIS-WP N08 User Environment error messages (floppy SW-02D)

> Status: COMPLETE for this one floppy on real SINTRAN (the error-message file is installed).
> sintranx: the same files reported, the two error lines missing (see 6). The rest of the
> NOTIS-WP N08 set is not described here.
> Product: [../README.md](../README.md) (ND-10079 / ND-210079 NOTIS-WP)

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `210079N08-SW-02D` | `nd-210079-n08-d2-228ca540` | `228ca540eb48eb12a4e9afc5fb8059e8` | disk 2 of the set |

Files on it (catalogue): UE-INST-C07:PROG and UE-ERMSG-SW-C06:ERR. The installer is
UE-INST-C07, which copies the Swedish User Environment error-message file.

## 2. Before you start

- Log in as SYSTEM.
- In the run below `UE-INST-C07:PROG` was put on user SYSTEM first (md5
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
two files: not measured yet.

## 5. How to check it worked

`LIST-FILES UE-ERMSG-SW-C,,` gives `FILE 136 : (PACK-ONE:SYSTEM)UE-ERMSG-SW-C:ERR;1`.
`FILE-STATISTICS UE-ERMSG-SW-C06:ERR,TERMINAL` printed nothing (the file is named
UE-ERMSG-SW-C:ERR on the disc, not with the C06 version).

## 6. Real SINTRAN and sintranx

Both with the volume 210079N08-SW-02D entered as DIR INDEX 40:

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Banner and warning text | as in 3 | the same | SAME |
| The two `Undefined variable referenced` lines with the COPY-FILE and SET-FILE-ACCESS templates | printed | not printed | DIFFERS |
| `Copying the UE-ERMSG-SW-C file.....` and the closing text | printed | printed | SAME |
| Files made | as in 4 | not measured yet | - |
| The installer on SYSTEM and NO floppy entered, RETURN three times | not run yet | the banner and warning text, then `The correct directory is not entered.`, an `Undefined variable referenced` line for `@RELEASE-DIRECTORY <cpu>`, `DIRECTORY NAME: `, @ | - |

## 7. Known problems

- On real SINTRAN the installer's own variable `<floppyrev>` has no value, so it prints the two
  `Undefined variable referenced` lines and names the file `UE-ERMSG-SW-C:ERR`, without the revision
  number. The file is copied all the same.
- On sintranx the variable has a value: the installer makes one more FullFileName call (MON 256B) there,
  which finds `UE-ERMSG-SW-C06:ERR` on the floppy. Real SINTRAN makes five 256B calls, the first answered
  with error 56B; sintranx makes four and then this fifth. Why the program takes another path on real
  SINTRAN is not known.

## 8. Not measured yet

- md5 of the two files; the file list on sintranx.
- Why real SINTRAN reports undefined variables and still copies the file.
- The other floppies of the NOTIS-WP N08 set.

## 9. Sources

- Floppy record: norskdata-software-archive `catalog/floppies.json`.

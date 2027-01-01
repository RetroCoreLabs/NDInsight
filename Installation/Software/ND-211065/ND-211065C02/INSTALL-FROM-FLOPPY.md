# Installing NOTIS-RP C02 from floppy

> Status: COMPLETE on real SINTRAN (ran to "E N D", NOTIS-RP-EN-C in the reentrant list).
> sintranx: PARTIAL (stops at monitor call 244B before the first question, see 7).
> Product: ND-211065 (NOTIS-RP). No product page in this folder yet.

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `211065C02-EN-01D` | `nd-211065-c02-d1-4c149ba1` | `4c149ba1966d2810c323d63772767265` | 1 (the catalogue gives no total) |

Files on the floppy (user FLOPPY-USER, from the catalogue): `INST-RP-100-C02:PROG` (installer),
`RP-SETUP-C02:XCOM`, `NOTIS-RP0-EN-C02:PROG`, `NOTIS-RP1-EN-C02:PROG`, `UE-ERMSG-EN-B03:ERR`.
Only this one floppy was mounted, and the install finished with it.

## 2. Before you start

- **Pack:** SINTRAN III VSX/500 L pack that already had User Environment C
  and NOTIS-WP / NOTIS-TF loaded (they are in the reentrant list before the install, segments
  133B-153B).
- **Logged in as:** SYSTEM, terminal type 93.
- **Nobody may be using any version of NOTIS-RP** (the installer says so).
- **Space the installer asks for** (its own text):
  - user SYSTEM: room for 10 new files and 205 free pages;
  - user NOTIS: room for 4 new files and 157 free pages;
  - 2 segments and 149 pages on the segment file(s).

## 3. What was typed, and every question with its answer

```
@SET-TERMINAL-TYPE ,93
@ENTER-DIRECTORY,,FLOPPY-DISC-1,0
@(211065C02-EN-01D:FLOPPY-USER)INST-RP-100-C02
Installation of NOTIS-RP version C on ND-100   16-DEC-88
Initializing                           WAIT approx. 60 seconds.......
TERMINAL-STATUS (T), CONTINUE (CR) or ABORT (A) >                  -> RETURN
Which language(s) should be installed (type ? for explanation). >  -> EN
  (resource list, "Checking resources", "Copying the NOTIS-RP files",
   "Loading the NOTIS-RP subsystem" follow with no questions)
Hit CR, when you have read this. ...  >                            -> RETURN
CLEANUP................................Wait approx. 30 seconds ......
============================= E N D =================================
@
```

The whole run, from typing the installer name to "E N D", took about two minutes of machine time
(the installer prints "completed at 09:36:05"; it started after 09:34:27).

## 4. Files the install made and changed

From a file list of the pack before and after:

| File | What happened |
|---|---|
| `(NOTIS)NOTIS-RP0-EN-C02:PROG` | new, 397312 bytes |
| `(NOTIS)NOTIS-RP1-EN-C02:PROG` | new, 399360 bytes |
| `(NOTIS)RP-100-DUMP-C:MODE` | new, 967 bytes |
| `(SYSTEM)UE-ERMSG-EN-B03:ERR` | new, 90880 bytes |
| `(SYSTEM)RP-100-DUMP-C:LOG` | new, 1205 bytes (the installer's log) |
| `(SYSTEM)INSTALL-RP-C:TEMP` | new, 288 bytes (left after the install) |
| `(SYSTEM)X-COM-001:MODE` | new, 184 bytes |
| `(SYSTEM)SEGFIL0:DATA` | changed (segment file) |
| `(SYSTEM)RTFIL:DATA` | changed |
| `(SYSTEM)SYSTEM-OUTPUT-1:SYMB` | changed |
| `(SYSTEM)PMA-ERS-BUFFER:DATA` | changed |

New reentrant subsystem: `NOTIS-RP-EN-C`, segment 154B, start 0B, restart 1B.

## 5. After the install: the load-mode command

The installer's closing text (as printed):

```
The file RP-100-DUMP-C:MODE on user NOTIS should be run from the
HENT-MODE  file whenever a  cold start is performed.
Include the following command in HENT-MODE:

     @MODE (PACK-ONE:NOTIS)RP-100-DUMP-C:MODE,,

If you have any problems starting NOTIS-RP, take a look at
the logfile (SYSTEM)RP-100-DUMP-C:LOG.
```

Adding the line to HENT-MODE and a cold start after it were not tried.

## 6. How to check it worked

```
@LIST-REENTRANT
              0B      1B    154B   NOTIS-RP-EN-C
```

The line `NOTIS-RP-EN-C` on segment 154B was present after the install on real SINTRAN. Starting
NOTIS-RP and using it was not measured.

## 7. Real SINTRAN and sintranx

The same pack, floppy and typed lines:

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Banner and "Initializing" | printed | printed | SAME |
| Next step | asks `TERMINAL-STATUS (T), CONTINUE (CR) or ABORT (A) >` | stops: `GetDirEntry (244B) from the ND-100, directory 50B (211065C02-EN-01D on FLOPPY-DISC-1 unit 0): the host gives no directory record for an entered directory` | DIFFERS |

## 8. Known problems

- sintranx: monitor call 244B (GetDirEntry) gave no directory record for an entered floppy. The User Environment C02
  installer stops at the same call ([page](../../ND-210518/ND-210518C02/INSTALL-FROM-FLOPPY.md)).

## 9. Not measured yet

- The HENT-MODE line and a cold start with it; starting and using NOTIS-RP; the content of
  `(SYSTEM)RP-100-DUMP-C:LOG`; the answer to `?` at the language question; languages other than EN.

## 10. Sources

- norskdata-software-archive `catalog/floppies.json` (the floppy records).

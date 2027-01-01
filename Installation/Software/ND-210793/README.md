# ND-210793 — NOTIS-BG for ND-500 (English)

> Status: IN-PROGRESS — real floppy decoded, real VTM-based install confirmed

| Field | Value |
|-------|-------|
| ND article number | `ND-210793` |
| Product name | NOTIS-BG for ND-500 (Business Graphics), English version |
| Functional category | Office — NOTIS suite |
| CPU target | ND-500 |
| Related products | Same `DDBTABLES:VTM` + `VTM-COMPOUND:PROG` pattern documented in [VTM-TERMINAL-INTERFACES.md](../../../Developer/Workflow/VTM-TERMINAL-INTERFACES.md) |

## What is known — real floppy, decoded

Floppy `210793C01-EN-02D` (downloaded via NDwiki, imaged by Torfinn "Tingo" Ingolfsen) mounts
cleanly:

```
DDBTABLES-E-E04:VTM        VTM terminal-type configuration file
DDB078:VTM                 a second, smaller VTM table
VTM-COMPOUND:PROG           real VTM-COMPOUND installer/table-builder — confirms the pattern already
                            documented generically in VTM-TERMINAL-INTERFACES.md §3 with a real
                            in-the-wild product using it
BG-PRINTERS-C01:SYMB       printer configuration source
BG-EX01-EN-C01:CDBG        real example chart file 1 (binary format, not decoded)
BG-EX02-EN-C01:DABG        real example chart-data file (binary format, not decoded)
BG-EX03-EN-C01:CDBG        real example chart file 3 (binary format, not decoded)
```

`CDBG` and `DABG` are NOTIS-BG's own binary chart-definition and chart-data file types — opened
with `ndtool -x` and confirmed to be compiled/binary (not text), so their content was not
transcribed, only their existence and file-type extensions.

## Documentation
- No PD sheet, no PI sheet located.

## Provenance & open items
- Source: one real floppy image, downloaded via NDwiki and decoded in this session
  (`ndfs -t`/`ndtool -x`).
- **TODO:** `VTM-COMPOUND:PROG`'s interactive session was not run/decoded — see
  [VTM-TERMINAL-INTERFACES.md](../../../Developer/Workflow/VTM-TERMINAL-INTERFACES.md) for the
  generic procedure this program follows.

## NOTIS-BG C04 for ND-100 (rebuilt floppy set, 2026-12-04)

The ND-100 build of NOTIS-BG in the Software Archive set is version C04. No install floppy and no install
description for C04 exist in this repository or on any disk we read. What does exist is an installed copy on
a hard disk image (`scsi-1.img`, disk name PACK-ONE, users NOTIS and SYSTEM) [IMG]. The files were copied from
that installed copy to the K-102 test image, and three floppies were then built from them so the set can be
carried to another machine. Nothing on these floppies came from a Norsk Data install floppy, and they have no
installer program. They are plain file stores that you copy from by hand.

Result on the K-102 machine (copied file by file, not from the floppies): NOTIS-BG starts. Reported by Ronny
on 2026-12-04, not measured by a script. Not yet tested: installing from the three floppies on an empty machine.

### The floppies

The three images are 616 pages (1261568 bytes), the same size as the real double density floppies, with the
files under user FLOPPY-USER and the disk name the same as the file name without `.img`. Rights are copied from
the installed files. Each image passes `ndtool --fsck` with no errors and no warnings, and every file reads back
identical to the source, including holes.

| Floppy (disk name) | Files | Pages used |
|---|---|---|
| `NOTIS-BG-C04-01D` | the 7 big programs `BG-PR0..PR3`, `BG-UI0..UI2`, and `BG-100-DUMP-C:MODE` | 534 |
| `NOTIS-BG-C04-02D` | `BG-RAST`, the fonts, `BG-148`, the 7 example files, the printer file, the error file, and the two error text files `UE-ERMSG-EN-C09`, `UE-ERMSG-EN-D00` | 447 |

The disk name `NOTIS-BG-C04-01D` is 16 characters, like `210793C01-EN-02D`. Whether `@ENTER-DIRECTORY` accepts
every name ndtool makes is shown by the test, not by this page.

Not on the floppies: `NOTIS-BG-SW-B02:PROG` (an old Swedish B version left on the installed disk, not part of C04).

Full file list with destination user (the user the file must end up on):

| File | Goes to user | Pages |
|---|---|---|
| BG-100-DUMP-C:MODE | NOTIS | 1 |
| BG-PR0-EN-C04:PROG | NOTIS | 118 |
| BG-PR1-EN-C04:PROG | NOTIS | 64 |
| BG-PR2-EN-C04:PROG | NOTIS | 64 |
| BG-PR3-EN-C04:PROG | NOTIS | 34 |
| BG-UI0-EN-C04:PROG | NOTIS | 117 |
| BG-UI1-EN-C04:PROG | NOTIS | 67 |
| BG-UI2-EN-C04:PROG | NOTIS | 69 |
| BG-RAST-C04:PROG | NOTIS | 81 |
| BG-100-FONTS-C04:DATA | NOTIS | 24 |
| BG-148-EN-C04:NDPF | NOTIS | 44 |
| BG-EX01-EN-C04:CDBG | NOTIS | 2 |
| BG-EX02-EN-C04:DABG | NOTIS | 4 |
| BG-EX03-EN-C04:CDBG | NOTIS | 2 |
| BG-EX04-EN-C04:DABG | NOTIS | 3 |
| BG-EX05-EN-C04:CDBG | NOTIS | 2 |
| BG-EX06-EN-C04:DABG | NOTIS | 3 |
| BG-EX07-EN-C04:PABG | NOTIS | 1 |
| BG-PRINTERS-C04:SYMB | SYSTEM | 1 |
| BG-ERRORS-A:SYMB | SYSTEM | 0 |
| UE-ERMSG-EN-C09:ERR | SYSTEM | 153 |
| UE-ERMSG-EN-D00:ERR | SYSTEM | 127 |

### Install by hand

1. As SYSTEM, make user NOTIS with a quota of at least 720 pages (1500 on the K-102 image). The files must stay
   on a user called NOTIS: the programs open `(NOTIS)BG-148-EN-C` and `(NOTIS)BG-100-FONTS-C:DATA` [IMG, strings
   in the programs].
2. Put floppy 1 in the drive and enter it (same device and unit as for your other floppies):
   `@ENTER-DIRECTORY NOTIS-BG-C04-01D,F-D-1,0`. The device name `F-D-1` and unit 0 are the ones used on the
   ND-5000 test machine and are not verified for other machines.
3. Copy the files. The destination comes first, and the quotes wrap the new destination only, never the
   source floppy file:

```
@COPY-FILE "(NOTIS)BG-100-DUMP-C:MODE",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-100-DUMP-C:MODE
@COPY-FILE "(NOTIS)BG-PR0-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-PR0-EN-C04:PROG
@COPY-FILE "(NOTIS)BG-PR1-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-PR1-EN-C04:PROG
@COPY-FILE "(NOTIS)BG-PR2-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-PR2-EN-C04:PROG
@COPY-FILE "(NOTIS)BG-PR3-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-PR3-EN-C04:PROG
@COPY-FILE "(NOTIS)BG-UI0-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-UI0-EN-C04:PROG
@COPY-FILE "(NOTIS)BG-UI1-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-UI1-EN-C04:PROG
@COPY-FILE "(NOTIS)BG-UI2-EN-C04:PROG",(NOTIS-BG-C04-01D:FLOPPY-USER)BG-UI2-EN-C04:PROG
```

4. Swap to floppy 2, enter it the same way, and copy:

```
@COPY-FILE "(NOTIS)BG-RAST-C04:PROG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-RAST-C04:PROG
@COPY-FILE "(NOTIS)BG-100-FONTS-C04:DATA",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-100-FONTS-C04:DATA
@COPY-FILE "(NOTIS)BG-148-EN-C04:NDPF",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-148-EN-C04:NDPF
@COPY-FILE "(NOTIS)BG-EX01-EN-C04:CDBG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX01-EN-C04:CDBG
@COPY-FILE "(NOTIS)BG-EX02-EN-C04:DABG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX02-EN-C04:DABG
@COPY-FILE "(NOTIS)BG-EX03-EN-C04:CDBG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX03-EN-C04:CDBG
@COPY-FILE "(NOTIS)BG-EX04-EN-C04:DABG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX04-EN-C04:DABG
@COPY-FILE "(NOTIS)BG-EX05-EN-C04:CDBG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX05-EN-C04:CDBG
@COPY-FILE "(NOTIS)BG-EX06-EN-C04:DABG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX06-EN-C04:DABG
@COPY-FILE "(NOTIS)BG-EX07-EN-C04:PABG",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-EX07-EN-C04:PABG
@COPY-FILE "(SYSTEM)BG-PRINTERS-C04:SYMB",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-PRINTERS-C04:SYMB
@COPY-FILE "(SYSTEM)BG-ERRORS-A:SYMB",(NOTIS-BG-C04-02D:FLOPPY-USER)BG-ERRORS-A:SYMB
@COPY-FILE "(SYSTEM)UE-ERMSG-EN-C09:ERR",(NOTIS-BG-C04-02D:FLOPPY-USER)UE-ERMSG-EN-C09:ERR
@COPY-FILE "(SYSTEM)UE-ERMSG-EN-D00:ERR",(NOTIS-BG-C04-02D:FLOPPY-USER)UE-ERMSG-EN-D00:ERR
```

5. Rights. A copy gets the owner's default rights, not the rights of the source. The installed files use
   RWACD for all three on the programs and fonts, and `R` public with `RWACD` own on the error text files. The
   full table is in [NOTIS-BG-DRAW-TPE-MANUAL-COPY-STEPS.md](../NOTIS-BG-DRAW-TPE-MANUAL-COPY-STEPS.md). Set them
   with `@SET-FILE-ACCESS`. Whether the default rights are already enough is not verified.
6. Load the programs: `@MODE (NOTIS)BG-100-DUMP-C:MODE`. It loads 8 reentrant programs
   (`BGEN0C..2C`, `PREN0C..3C`, `BGRASTC`) into free segments. Free segments are not verified on a new machine.
   Put the line in the cold start mode file, the same as for the other reentrant products.
7. Edit `BG-PRINTERS-C04:SYMB` on SYSTEM. The device names in it (`PLOTTER`, `PHILIPS` and so on) do not exist on
   a test machine. The format is: logical name, SINTRAN file name, GPGS driver number, optional plotter speed.
   Driver 62 is Tektronix 4105 and 206 is Epson, from the B04 sheet (ND-10758) [PD]. The first device in the file is
   the default output device. For a TDV 2200 graphic screen see the open items below.
8. Start: `@NOTIS-BG`. The older B04 sheet starts with `@NOTIS-BG-ENG`, so the start command of C04 has to be
   confirmed on the machine (it started on the K-102 image).

### Test with the example charts

From the ND-500 install description ([ND-210793-3-EN.md](../../Installation-Description/ND-210793-3-EN.md),
section 8 "Using the Example Files"), which names the same example files:

1. Copy `BG-EX01..07` to your own user.
2. `@NOTIS-BG`
3. Menu `ARCHIVE/FETCH`: drawer `SINTRAN`, document `BG-EX01-EN-C04:CDBG`. Then fetch the data table
   `BG-EX02-EN-C04:DABG` the same way.
4. Press SHIFT + PRINT to see the chart.

`:CDBG` is a chart description, `:DABG` a data table and `:PABG` a page description. They are binary, not text
(checked with `ndtool -x`, not decoded). The user manual (ND-63.033) is not in this repository, only its
catalogue entry.

### What was tested on the K-102 machine, 2026-12-04

All on the RetroTerm TDV 2200 against the K-102 image, user NOTIS, chart `BG-EX01` and data `BG-EX02` fetched
from drawer SINTRAN, folder NOTIS (this works: the chart description and the table of cars show on the screen).

- SHIFT+PRINT gives "This terminal has no graphic option. You may use PRINT but not SHIFT+PRINT" on terminal
  types 103, 100, 90 and 80 [TEST]. Cause found 2026-12-05, see the next section. On type 78 (Tektronix 4105) BG starts and SHIFT+PRINT opens a "Defaults" menu,
  but RetroTerm cannot draw the Tektronix 4100 commands BG sends, so the screen fills with junk text [TEST].
- The terminal type was 100 before, during (asked from BG's own Services, Sintran menu) and after a BG run
  [TEST]. BG leaves no set-up file on the disk [TEST]. (It does ask the terminal at start-up: see the next
  section. That was missed in this first test.)
- Install sheet ND-10758, Instruction 1: terminals "ND-246 or ND-320 with graphic option", XON/XOFF, 7 bits,
  even parity, 2 stop bits, and the terminal line's data field (DFLAG 1000, CNTIREG 44005). On the K-102 test line
  DFLAG reads 000000 000001 000001 and the name CNTIREG is refused with "?" [TEST]. Not changed.
- Type 78 was added to `DDBTABLES-G06:VTM` on the K-102 image (all other types byte-identical to the original,
  [TEST]); the original is kept as `SAVE-DDBTAB-G06:VTM`. Details: [VTM guide](../VTM-TERMINAL-TABLES-INSTALL-GUIDE.md).

### Open items

- Is the C04 build 32-bit or 48-bit floating format? Not verified. The B04 sheets exist for both
  (ND-10724 48-bit, ND-10758 32-bit).
- Install from the three floppies on an empty machine (never done).
- Which GPGS driver number to use for the TDV 2200 graphic screen: the GPGS-F manual (1995) has 20 =
  Tektronix 4010 and 63 = TDV 2200 with graphic option; BG's own list names 20 for the NOTIS terminal. Not
  tried. See [GKS and GPGS](../../../Developer/Graphics/GKS-AND-GPGS-GRAPHICS-LIBRARIES.md).
- Why the ND-500 build could not be defined on the ND-5000 test pack: the domain description file on floppy 1
  names the disk `210793C02-EN-01D` while the label is `10793C02-EN-01D` (leading 2 missing). Seen in the error
  `ERROR IN PLACE SEGMENT ... (210793C02-EN-01D:FLOPPY-USER)BG-500-EN-C02PSEG`. The ND-500 install was given up
  on 2026-12-04.

## Why SHIFT+PRINT says "no graphic option" (solved 2026-12-05)

NOTIS-BG sends `US ESC " 17 h` at start-up and waits about 2 seconds for the terminal to answer.
A real TDV 2200/9 S with the graphic option answers with its identify text
(`TD720 FW067 V1.4 (C) Copyright Digital Engineering, Inc. 1984` and CR). RetroTerm sent nothing, so
BG kept "no graphic option" for the whole session. This happens on a 7-bit and an 8-bit line alike.

- Where BG decides: `BG-UI2-EN-C04:PROG`, data word `d488` set in the routine at `2571`, read at
  `2da3` when SHIFT+PRINT is pressed. Byte logs and addresses: [captures/2026-12-04](captures/2026-12-04/README.md).
- The full description of the board, its commands, the 8-bit line and what RetroTerm must do is in the
  RetroTerm repository: `docs/spec/TDV2200/TDV2200-GRAPHIC-OPTION-TD720.md`.
- Separate from the message: on a 7-bit line BG's request for 8-bit unmodified I/O (monitor call 336B,
  function 12B) fails with error 356. An 8-bit line needs CNTREG bits 11-12 = 00 in the image and save
  area (`*CHANGE-DATAFIELD <line>,I,N,Y,Y` in SINTRAN-SERVICE) and a SINTRAN restart; SINTRAN then sets
  TINFO 58BIT itself. BG's install sheet ND-10758 asks for 7 bits + parity (CNTREG 44005).
- Two RetroCore faults found on the way (fixed in the RetroCore source 2026-12-04, not committed): the
  terminal card masked every sent byte to 7 bits and added a parity bit on 8-bit receive
  (`NDBusTerminal.cs`); the telnet server turned every byte above 127 into `?` (`NetworkServer.cs`).
- BG reads the VTM table `DDBTABLES-G03:VTM` and sets the terminal type itself (monitor call 17B); after
  a BG run `GET-TERMINAL-TYPE` shows -5020 (100 plus feature bits).
- A dropped TCP connection logs out the `@` prompt and SINTRAN-SERVICE, but NOTIS-BG keeps running
  (it inhibits escape, DFLAG 020001).
- After a boot only the console may log in until `SET-AVAILABLE` is typed there.

With a terminal that answers, BG draws the charts on a 7-bit line: byte logs and pictures in
[captures/2026-12-05](captures/2026-12-05/), for example `frames/c1-07-chart.png` (BG-EX01 with BG-EX02).

---
**Parent:** [../README.md](../README.md) (Software catalog)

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
   full table is in [NOTIS-BG-DRAW-TPE-MANUAL-COPY-STEPS.md](NOTIS-BG-DRAW-TPE-MANUAL-COPY-STEPS.md). Set them
   with `@SET-FILE-ACCESS`. Whether the default rights are already enough is not verified.
6. Load the programs: `@MODE (NOTIS)BG-100-DUMP-C:MODE`. It loads 8 reentrant programs
   (`BGEN0C..2C`, `PREN0C..3C`, `BGRASTC`) into free segments. Free segments are not verified on a new machine.
   Put the line in the cold start mode file, the same as for the other reentrant products.
7. Edit `BG-PRINTERS-C04:SYMB` on SYSTEM. The device names in it (`PLOTTER`, `PHILIPS` and so on) do not exist on
   a test machine. The format is: logical name, SINTRAN file name, GPGS driver number, optional plotter speed.
   Driver 62 is Tektronix 4105 and 206 is Epson, from the B04 sheet (ND-10758) [PD]. The first device in the file is
   the default output device. The driver number for a TDV 2200 graphic screen is not verified.
8. Start: `@NOTIS-BG`. The older B04 sheet starts with `@NOTIS-BG-ENG`, so the start command of C04 has to be
   confirmed on the machine (it started on the K-102 image).

### Test with the example charts

From the ND-500 install description ([ND-210793-3-EN.md](../Installation-Description/ND-210793-3-EN.md),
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
  types 103, 100, 90 and 80 [TEST]. On type 78 (Tektronix 4105) BG starts and SHIFT+PRINT opens a "Defaults" menu,
  but RetroTerm cannot draw the Tektronix 4100 commands BG sends, so the screen fills with junk text [TEST].
- The terminal type was 100 before, during (asked from BG's own Services, Sintran menu) and after a BG run
  [TEST]. BG asks the terminal nothing at start-up and leaves no set-up file on the disk [TEST].
- The terminal type word has no graphic-option bit [MANUAL: ND-30.003.007, CTYTP]. How BG decides is NOT KNOWN.
  The BG program has two separate messages, "no graphic option" and "Unknown graphic terminal. You may continue
  but the result is unpredictable" [IMG, BG-UI0-EN-C04:PROG]. Decision on 2026-12-04: read the BG program
  (Ghidra) to find the test.
- Install sheet ND-10758, Instruction 1: terminals "ND-246 or ND-320 with graphic option", XON/XOFF, 7 bits,
  even parity, 2 stop bits, and the terminal line's data field (DFLAG 1000, CNTIREG 44005). On the K-102 test line
  DFLAG reads 000000 000001 000001 and the name CNTIREG is refused with "?" [TEST]. Not changed.
- Type 78 was added to `DDBTABLES-G06:VTM` on the K-102 image (all other types byte-identical to the original,
  [TEST]); the original is kept as `SAVE-DDBTAB-G06:VTM`. Details: [VTM guide](../VTM-TERMINAL-TABLES-INSTALL-GUIDE.md).

### Open items

- What makes BG allow SHIFT+PRINT (see above).
- Is the C04 build 32-bit or 48-bit floating format? Not verified. The B04 sheets exist for both
  (ND-10724 48-bit, ND-10758 32-bit).
- Install from the three floppies on an empty machine (never done).
- Which GPGS driver number gives output on the RetroTerm TDV 2200 graphic screen.
- Why the ND-500 build could not be defined on the ND-5000 test pack: the domain description file on floppy 1
  names the disk `210793C02-EN-01D` while the label is `10793C02-EN-01D` (leading 2 missing). Seen in the error
  `ERROR IN PLACE SEGMENT ... (210793C02-EN-01D:FLOPPY-USER)BG-500-EN-C02PSEG`. The ND-500 install was given up
  on 2026-12-04.

## What BG-UI0 does with the terminal type (read in Ghidra, 2026-12-04)

Program: `BG-UI0-EN-C04:PROG`, ND-100, written in PLANC (the runtime routines 5LEAV and 5ERET and the
skip-return slot after every call are all there). No debug symbols: the file has no names, and no
`:SYMB` file for BG is on the K-102 image. Names in Ghidra were given by hand from what the code does.
Every line below was read from the instructions; "not known" marks what was not found.

- BG asks SINTRAN for the terminal type with monitor call 16B and keeps only the low byte (type number).
  It does not use the flag bits of the word that GET-TERMINAL-TYPE prints.
- BG then reads the VTM tables file (the same kind of file as `DDBTABLES-G06:VTM`) and looks the type up.
  File header: version 1, entry count, entries from byte 120, 64 bytes each, at most 100, type 999 ends the list.
- Each entry has five blocks (offset, length, zero; offset and length are in words). BG looks at blocks 1 to 4
  and only asks "is the offset not zero".
- BG allows graphics only when block 3 or block 4 exists AND a second test passes. In the original file
  and in the edited file only types 100 and 103 have all four blocks. Types 90, 93, 106, 110, 113 have two.
  All others have one.
- Type 78 (added on 2026-12-04) has ONE block. BG cannot allow graphics for it, whatever the block holds.
- The second test is: byte 1 of a data area in BG is 75 or more (75 is the letter K). That byte is the SINTRAN III
  version letter. BG calls monitor call 262B (GetSystemInfo, 12-word buffer), copies word 4 (bytes 8 and 9: a
  number and the version letter) and tests byte 9. In the 262B probe on a SINTRAN L system byte 9 was 76 (L)
  (see `Developer/MON/calls/262B_GetSystemInfo.yaml`). BG also compares the same letter with H (72) in another place.
  The K-102 machine prints "SINTRAN III - VSX/500 K" at connect (read 2026-12-04). K is 75, so the test passes if
  262B reports the same letter. NOT checked: the actual 262B answer on that machine.
- A second variable decides which block is used (plain or graphic, normal or the other variant); what sets it is not known.
- BG itself also calls SetTerminalType (monitor call 17B) with a 16-bit value taken from two bytes of the table area
  (routine at ram:cc57 in Ghidra). When this runs and with which value is not known.
- BG builds the table file name as `DDBTABLES-<version>:VTM` with the version text "G03" built into the program
  (BG also holds the message "(AMBIGUOUS FILE) DDBTABLES-xxxxxx:VTM FILE DOES NOT EXIST"). Test 2026-12-04: a copy
  of the G06 file named `DDBTABLES-G03:VTM` in the NOTIS user showed "OPENED FOR READ" at the time BG started, so BG
  opens that name in the current user. With the copy in place SHIFT+PRINT still said "no graphic option" on types 100
  and 103. The copy was deleted again afterwards (checked).
- Running BG changes the terminal type word: before BG `GET-TERMINAL-TYPE` showed 100, after BG it showed -5020
  (100 plus the feature bits). BG sets it itself with SetTerminalType (monitor call 17B). `SET-TERMINAL-TYPE` alone
  leaves the plain number, with no feature bits.
- Where BG picks message 14 ("no graphic option") instead of message 15: FOUND 2026-12-04, measured live on the K-102
  machine (debugger attached, type 100, user NOTIS on logical device 39 = 47 octal). The chain, each step read from memory:
  1. Routine at ram:c716-c725 sets flag c66c to 1 when the version letter is K or later (here 1: read at C726/C728).
  2. When c66c is 1 BG calls a small wrapper (ram:d632) around monitor call 336B (IOMTY, I/O multifunction for terminals)
     with function code 10 decimal = 12 octal, array length 2. Function 12B = "set 8-bit unmodified input/output"
     (Monitor Calls manual ND-860228-2, page 511; rule: only legal for terminals with 8-bit character length).
  3. SINTRAN answers error 0xEE = 356 octal = "Not 8 bits character length" (A register read at ram:c73b).
  4. BG tests the answer at ram:c73c (jump if zero). Not zero, so ram:c73d stores 0 into c66c (read: c66c = 0 at C73E).
  5. With c66c = 0 the decision at ram:c79a leaves c66b = 0. (WRONG as first written: "and the graphic check at
     ram:c443 prints message 14". Read again the same evening: the routine at c443 prints nothing, and with c66b = 1
     on an 8-bit line the message still comes. Steps 1-4 are measured and stand; where the message is chosen is NOT
     found. See captures/2026-12-04/README.md, "Third run".)
  So the missing thing is NOT in the VTM table and NOT the version letter: the terminal LINE is not set to 8-bit
  character length. SINTRAN sets TINFO bit 58BIT at start-up only if the line's control register CNTREG has character
  length 8 (VSX System Documentation ND-820023-1, section 12.5 and the TBUSPEED text). CNTREG bits 11-12 give the
  length: 00 = 8 bits, 01 = 7 bits (ND-06.016.01, control register, page 182); bit 14 = even parity added.
  The NOTIS-BG manual 10758B (instruction 1) tells the installer to set 7 bits + even parity, CNTREG 44005 octal,
  which is 7 bits. That value gives error 356 on this version C04.
  Measured 2026-12-04 with `@SINTRAN-SERVICE`, `*CHANGE-DATA 39D,I,Y,Y,Y`, then `CNTREG/` (shows three columns:
  memory, disk image, save area; Enter keeps the value, ESC leaves; nothing was typed as a new value):
  CNTREG = 044205 in memory, 044005 in the image and in the save area. DFLAG = 000000 in memory, 000001 in the image
  and the save area. TSPEED = 000210 (9600 baud) in all three. Both CNTREG values are 7 bits + parity (bit 14 set,
  bits 12-11 = 01). Memory differs from the image by bit 7 of CNTREG and bit 0 of DFLAG: what changes them at run
  time is NOT known.
  Not measured: whether an 8-bit setting makes BG show graphics. A guess, not tested: CNTREG 5 octal (8 bits, no
  parity, 2 stop bits) in the image and save area, then a SINTRAN restart so TINFO.58BIT is set (the VSX document
  says the bit is set at start-up).
  Test 2026-12-04, memory only (`*CHANGE-DATAFIELD 39D,I,Y,N,N`, then `TINFO/` 0 -> 40 octal; image and save area
  untouched; the manual says the data field commands take effect at the next restart, but TINFO is read live): with
  58BIT set, input on that line was damaged at once. `CHANGE-DATAFIELD 39D,I,Y,N,N` arrived as `HANG-DAAD39DYNN`:
  every character whose ASCII code has an odd number of one-bits (C E T F I L, space, comma) was dropped, the even ones
  (H A N G D, digits) passed. Reason: the card adds a parity bit as bit 7 on those characters (line is still 7 bits +
  parity in CNTREG), and an 8-bit line rejects any character that arrives with bit 7 set (VSX document section 12.5:
  "Bit 7 = 1: reject char, echo bell"). So an 8-bit line needs BOTH the 8-bit flag AND a card that delivers clean
  8-bit characters with no parity bit. TINFO was put back to 0 from terminal 9 and re-read (000000).
  RetroCore terminal card (`Emulated.HW/ND/CPU/NDBUS/NDBusTerminal.cs`), read 2026-12-04, two points that matter once
  the line is 8 bits: (1) the transmit path masks every byte with 0x7F whatever the character length is (data write,
  line 788), so bit 7 of a byte can never reach the terminal; (2) the receive path at character length 8 sets bit 7
  to an even-parity bit even when the control register has parity off (`DeliverToReceiver`, case 8). Neither of these
  causes error 356 (SINTRAN decides that from its own data field, not from the card), but both would damage 8-bit data.
  Both are FIXED in the RetroCore source 2026-12-04 (not committed, not yet in the exe running on the K-102 machine):
  the send mask now follows the character length (8 bits = 0xFF, 7 = 0x7F, 6 = 0x3F, 5 = 0x1F), and the 8-bit receive
  path delivers the byte unchanged. Rule from ND-06.016.01 (IOX 305 write data, "Read Data Register"): the data bits
  are the number given by control bits 11-12. 6 new tests in `Emulated.Tests.ND100/ControllerTerminal/
  TestNDBusTerminalCharacterLength.cs`; 3 of them fail against the old code (checked), all 12 terminal tests pass.
  **CORRECTED the same evening: the 8-bit line does NOT make the message go away.** With both fixes and line 39
  at 8 bits, SHIFT+PRINT (sent as the single byte A2) still answers "This terminal has no graphic option", although
  BG-UI0's flags are then all set (c66b = c66c = c66d = c66e = c66f = c670 = 1, read from its data space). None of
  the places in BG-UI0 that read c66b prints the message, so the message is decided elsewhere, not found yet. Details
  and the byte logs: [captures/2026-12-04/README.md](captures/2026-12-04/README.md). What follows is the first run,
  kept as it was seen.
  **Seen 2026-12-04 on a test copy of the K-102 machine (own folder, ports 9202/4202, new exe with the card fix):
  with an 8-bit line BG prints its menu text (SHIFT+PRINT could not be pressed in this run). NO chart has been drawn
  and the screen is NOT right:** on a TDV 2200 screen every screen command showed as text starting with `?`
  (`?2;7m`, `?;H`). Cause, proved on a real socket by a unit test (RetroCore `TestTerminalTcpEightBit`): the
  telnet server of RetroCore turned every byte above 127 into `?` (0x3F) in both directions; `41 9B 80 E6 FE 7F`
  arrived as `41 3F 3F 3F 3F 7F`. BG on an 8-bit line starts its commands with one byte above 127. Fixed in the
  RetroCore source the same day (`NetworkServer.cs`, uncommitted); BG has NOT been run again after that fix.
  Steps that were run: CNTREG of
  line 39 set to 5 octal (8 bits, no parity, 2 stop bits; the other bits kept) in the IMAGE and SAVE-AREA columns
  with `CHANGE-DATAFIELD 39D,I,N,Y,Y`; machine restarted; after the restart TINFO of line 39 read 000040 (58BIT set
  by SINTRAN from CNTREG); login of `SYSTEM` typed on line 39 came back intact (letters T and E, odd parity, were
  accepted and echoed); `@NOTIS-BG`, terminal type 100, drew the menu bar `BG: Create Work-area Archive Services`.
  The first run used RetroTerm in VT100 mode (wrong terminal); the second used TDV 2200 and showed the `?` text.
  A dropped TCP connection did NOT log the terminal out or stop BG on the test copy: a new connection landed in
  the running BG. Not explained yet. What is known: SINTRAN's default is NO logout (`@TERMINAL-MODE`, fourth
  answer "logout on missing carrier?", all answers are NO at login, ND-60.128.5), and a program may take over
  line faults itself (terminal line report, flag 5TLREP); whether BG does is not checked.
  After a boot, only the console may log in until `SET-AVAILABLE` is typed there (here done through the DAP
  console write on terminal 192, sent as carriage returns, several tries needed).
  NOT changed, left open: at 7 bits WITH parity the card still puts an even-parity bit in bit 7 of received data,
  which the manual does not describe (it says the register holds only the data bits). The K-102 SINTRAN runs on such a
  line and strips bit 7 itself, so it needs its own measurement before anyone changes it.

---
**Parent:** [../README.md](../README.md) (Software catalog)

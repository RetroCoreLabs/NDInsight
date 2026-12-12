# VTM terminal tables: what they are, why they are needed, how to install them

> Status: IN-PROGRESS. Written 2026-12-04 while adding Tektronix type 78 to a test machine for NOTIS-BG.
> Every statement carries a tag: **[MANUAL]** read in a manual or product sheet in this repository,
> **[IMG]** read from a disk or floppy image with a read-only tool, **[TEST]** done on a machine and seen,
> **[INF]** worked out by the writer and not read anywhere, **NOT VERIFIED** nobody has checked it.

## 1. What VTM is, in plain words

VTM is the screen library that NOTIS, the compilers' screen handling and other screen programs call to draw on a
terminal. Every terminal model has its own escape codes for moving the cursor, clearing the screen, bold text,
line drawing and function keys. A program does not know those codes. It asks VTM, and VTM looks them up in a
table file for the terminal type set in SINTRAN [MANUAL: ND-30.003.7 System Supervisor, section 6.4.1].

So the table file is the whole reason the same program works on a Tandberg TDV 2200, a DEC VT100 and a
Facit Twist. Without a table for your terminal type, screen programs either ask "TERMINAL TYPE?" (type 0, the
unset dummy) or stop with "Terminal type is unknown" [MANUAL, and strings inside `VTM-COMPOUND` and
`BG-UI0-EN-C04:PROG`, IMG].

The table file is `DDBTABLES:VTM` with a revision letter and number, for example `DDBTABLES-G06:VTM`. It
contains the code table of many terminal types in one file. It is not a program and it is not loaded by itself:
the screen program opens it by name when it starts [MANUAL].

## 2. Text terminals and graphic terminals: two different jobs

| | Text (screen-oriented) terminal | Graphic terminal |
|---|---|---|
| What it draws | A grid of characters (24 lines of 80 columns, or 25 on the TDV 2200/9S 25) | Lines, points and filled areas on a dot screen, as well as text |
| Who knows the codes | VTM, from the terminal type table | A separate graphics driver, not VTM |
| How the program picks it | The terminal type number in SINTRAN (`QSET-TERMINAL-TYPE`) | A driver number given to the graphics package, for example in `BG-PRINTERS` |
| ND examples | Types 53, 83, 93, 103 (TDV 2200 NOTIS), 113 (TDV 1200), 6 (VT100) | NOTIS terminal with a graphic option (Tektronix 4010/4014 compatible, 720 x 336 dots), Tektronix 4105 and 4125 |

Sources: terminal types [MANUAL: ND-30.003.7 Table 18]; the graphic option as a Tektronix 4010/4014
compatible add-on to the ND-NOTIS terminal [MANUAL: [ND-103200-A1-EN.md](../Product-Info/ND-103200-A1-EN.md)];
GPGS driver numbers [MANUAL: NOTIS-BG sheet [ND-10758](../../Reference-Manuals/Notis/10758B_NOTIS-BG_for_ND-100_Business_Graphics_32_bits_floating_format.md),
Instruction 6: 62 Tektronix 4105, 206 Epson, 306 Philips, XX04 HP plotter].

### How VTM handles both [INF, from the pieces above, not read as one statement anywhere]

- For **text**, VTM does the whole job: the type number picks a table, and the table gives every code.
- For **graphics**, VTM is not the drawing library. A graphic package such as NOTIS-BG, NOTIS-DRAW or GKS
  sends its own drawing codes through a GPGS driver. What VTM adds is the terminal type: the package reads it
  and decides whether the terminal can show graphics at all.
- Evidence for the last point: `BG-UI0-EN-C04:PROG` contains the text "VTM ver. G03" and the messages
  "This terminal has no graphic option. You may use PRINT but not SHIFT+PRINT" and "Unknown graphic terminal.
  You may continue but the result is unpredictable" [IMG]. On the K-102 test machine with terminal type 103
  (TDV 2200/9S 25 ND-NOTIS) the first message appeared [TEST, reported by Ronny 2026-12-04].
- Type 78 is only for a real **Tektronix 4105** terminal. The ND-500 NOTIS-BG install description says that
  terminal needs an extra table, `DDB078:VTM`, added with `VTM-COMPOUND`
  [MANUAL: [ND-210793-3-EN.md](../Installation-Description/ND-210793-3-EN.md), section 6.1]. The ND-100 NOTIS-BG
  sheet ND-10758 (revision 802) says: "The terminal types 80 and 90 are allowed" and "customers using
  Tektronix 4105 must use VTM-Compound to add terminal type 78" [MANUAL: [10758B](../../Reference-Manuals/Notis/10758B_NOTIS-BG_for_ND-100_Business_Graphics_32_bits_floating_format.md),
  Information Report]. Types 80 and 90 are named "ND-NET" and 100 "2200/9S 25 ND-NET" in `DDBTABLES-G06:VTM` [IMG]. **TESTED 2026-12-04
  on the K-102 machine, user NOTIS, NOTIS-BG C04: types 80, 90 and 100 all still answer "This terminal has no
  graphic option. You may use PRINT but not SHIFT+PRINT" [TEST].** So the terminal type number alone does not
  switch the graphic option on. The VTM type word (CTYTP) has no graphic bit: its high bits are ND type, VDU,
  backspace, form feed, cursor position and ESC input [MANUAL: ND-30.003.007, CTYTP bit assignment]. How BG
  decides is NOT KNOWN; BG asks the terminal nothing [TEST, protocol trace]. ND-10758 Instruction 1 says the
  terminal itself must be an ND-246 or ND-320 WITH graphic option, with XON/XOFF, 7 bits, even parity, 2 stop
  bits, and the terminal line's data field set (`*CHANGE-DATAFIELD <LDN>D I Y Y Y`, DFLAG 1000, CNTIREG 44005)
  [MANUAL]. On the K-102 test line (LDN 48) DFLAG reads 000000 000001 000001 and the field name CNTIREG is
  refused with "?" [TEST]; nothing was changed. The BG user manual ND-63.033.2 is not in the repository.

## 3. Versions and file names

| Version | Table file | Notes |
|---|---|---|
| A | one file per type, `DDBnnn-A:VTM`, standard set in `DDB999-A:VTM` | oldest [MANUAL: ND-211464 PD sheet] |
| B | `DDBARRAYS-B:VTM` | one composite file [MANUAL] |
| C onward | `DDBTABLES-n:VTM` (C, D, E, G formats) | "quite similar data": `@RENAME-FILE DDBTABLES-C:VTM DDBARRAYS-B:VTM` turns C into B [MANUAL] |

The letter is the table format (C, D, E, G) and the number is the revision. The single-type files carry a
suffix for the character width: `-O`, `-7S`/`-7B` (7 bit single or double), `-8S`/`-8B` (8 bit), `-N` (national)
[MANUAL: [ND-210455 README](ND-210455/README.md)]. Which program version works with which table revision is
NOT VERIFIED beyond the letter.

Two compounding programs exist for the standard set [MANUAL: ND-211464 PD sheet]:
`VTM-COMPOUND-E<rev>` for C, D and E tables, `VTM-COMPOUND-G<rev>` for G tables. The program needs the file
`VTM-ALL-TYPES:VTM` (the type descriptors) on the same user, or it stops with
`THE FILE "VTM-ALL-TYPES:VTM" DOES NOT EXIST ON THIS USER` [MANUAL: [ND-10719-1-EN.md](../Installation-Description/ND-10719-1-EN.md), and TEST].

## 4. Where the files are (all read from images, 2026-12-04)

| Product | Floppy | Holds |
|---|---|---|
| ND-210455 (standard tables) | `210455G03-XX-01D` | `VTM-COMPOUND-G03`, `VTM-COMPOUND-E08`, `VTM-ALL-TYPES` (3712 bytes), `DDBTABLES-C08/D08/E08/G03` [IMG] |
| ND-210455 | `210455G02-XX-01D` | `VTM-COMPOUND-G02`, `VTM-ALL-TYPES` (3545 bytes), `DDBTABLES-G02` [IMG] |
| ND-210455 | `210455G04-XX-01D` | listed in the product page; the image is not in the local archive [see [README](ND-210455/ND-210455G04/README.md)] |
| ND-211464 (DEC VT200) | `211464A00-XX-01D` | `DDB128-0`, `DDB128-7S`, `DDB129-0`, `VTM-ALL-TYPES` (3 pages), both compounders [MANUAL] |
| NOTIS-BG ND-500 | `210793C01-EN-02D` | `DDB078:VTM` (Tektronix 4105, 625 bytes), `VTM-COMPOUND:PROG` (1984 version, 110592 bytes), `DDBTABLES-E-E04:VTM` [IMG] |

The `VTM-COMPOUND` on the BG floppy is dated November 1984 (text inside the program) and is older than the
`-E` and `-G` programs. Using it on a G table is NOT VERIFIED and should be avoided; use the `-G` program.

## 5. Install, step by step

The general procedure is in [VTM-TERMINAL-INTERFACES.md](../../Developer/Workflow/VTM-TERMINAL-INTERFACES.md)
section 3. This is the one for adding a table to an existing system, as SYSTEM:

1. Copy the files to SYSTEM (or the user that runs the compounder): `VTM-COMPOUND-G<rev>:PROG`,
   `VTM-ALL-TYPES:VTM` and the table to add, for example `DDB078:VTM` [MANUAL].
2. Back up the table first. SINTRAN file names stop at 16 characters, so
   `@COPY-FILE "(SYSTEM)DDBTABLES-G06-B:VTM",(SYSTEM)DDBTABLES-G06:VTM` [TEST].
3. Run `@VTM-COMPOUND-G<rev>`. Menu: `2` (add terminal types), `2` (DDBTABLES-n:VTM), the format letter
   (`G`; if it answers AMBIGUOUS DDB-FILE give the whole revision), the type number or the file name of the
   table to add, `777` (no more), `9` (exit) [MANUAL, from the E example in the PD sheet; the G run is NOT
   VERIFIED].
4. Set the terminal type: `@SET-TERMINAL-TYPE`, then CR for your own terminal and the type number. Any user can
   do this for their own terminal, SYSTEM for any. `@GET-TERMINAL-TYPE` reads it back. **The manual's
   "QSET-TERMINAL-TYPE" and "QGET-TERMINAL-TYPE" are an OCR slip: the "Q" is the "@". `QGET-TERMINAL-TYPE`
   gives TOO LONG PARAMETER** [TEST, 2026-12-04].
5. Start the screen program and test.

### What happened on the K-102 machine, 2026-12-04 [TEST]

Things that went wrong, so they are not repeated:

- The program version letter is one character. At "WHICH FILE" choose 2 and type `G` (not `G06`; `06` gives
  AMBIGUOUS FILE NAME). `DDBTABLES-G` is matched as a prefix, so **a backup called `DDBTABLES-G06-B` on the same
  user makes `G` ambiguous.** Name backups something else (`SAVE-DDBTAB-G06`).
- The main menu of `VTM-COMPOUND-G03` is numbered 1 generate, 2 add, 3 delete, 4 BRF/NRF, 5 list, 6 edit DDB999,
  7 exit. The old paper menus differ. Follow the screen.
- At "WHICH FILE" a type number is looked up as a file called `DDB<nnn>-7S:VTM` (7-bit small buffer, the default).
  With only `DDB078:VTM` on SYSTEM the answer was `THE TYPE DOES NOT EXIST`. After copying it to
  `DDB078-7S:VTM`, typing `78` was accepted and the exit listing showed `78:Tektronix 4105` [TEST]. The
  suffixes of the single-type files on the standard floppies are `-O`, `-7S`, `-7B`, `-8S`, `-8B`, `-N` [IMG].
- On the first run `VTM-COMPOUND` asks "What is your terminal type?" while the terminal type is 0 and lists the
  types from `VTM-ALL-TYPES`. Answer with the type of the terminal you sit at.
- With the terminal set to 78 the echo of typed commands was mangled (`@??SET-TERMINAL-TYPE`) on the RetroTerm
  TDV 2200 emulation. Set it back with `SET-TERMINAL-TYPE` to a type RetroTerm can draw.

Optional: option 4 of the main menu makes a loadable `:BRF` (ND-100 1-bank or 2-bank) or `:NRF` (ND-500) file
of the table, so a program can carry its own tables [MANUAL].

## 6. The terminal types we know

The standard table is Table 18 of the System Supervisor (about 70 types, 0 to 99), reproduced in
[VTM-TERMINAL-INTERFACES.md](../../Developer/Workflow/VTM-TERMINAL-INTERFACES.md) section 2. The graphic ones in
it are 72 Lynwood-Alpha-graphic, 78 Tektronix 4105, 81 Ramtek 6221, 94 Tektronix 4125 and 96 RACAL Norsk
bit-mapped screen [MANUAL]. Types 2 and 11 are line-oriented printing terminals, not screens, and VTM programs run on them in line
mode [MANUAL].

Types compounded into the standard sets (the ones that actually have a table):

- ND-211464 PD sheet list: 2, 3, 11, 36, 52, 53, 57, 79, 80, 83, 90, 91, 92, 93, 99, 100, 103, 105, 106, 110,
  113 [MANUAL].
- `DDBTABLES-G06:VTM` on the K-102 test machine holds 18: 2, 3, 6, 53, 80, 83, 90, 93, 100, 103, 106, 110, 113,
  121 (Wordplex 80/90), 131 and 132 (DEC VT220), 134 (VT100 132 columns), 135 (ANSI standard) [IMG, names read
  from the file]. Type 78 is not among them [IMG].
- ND-211464 adds 128 and 129 (DEC VT200, multinational and national) [MANUAL].

The ND terminal models behind the types are described in
[ND-103200-A1-EN.md](../Product-Info/ND-103200-A1-EN.md) (ND-NOTIS terminal, graphic option),
[ND-322-A1-EN.md](../Product-Info/ND-322-A1-EN.md) and [ND-110214-A1-EN.md](../Product-Info/ND-110214-A1-EN.md).

## 7. Open items

- What makes NOTIS-BG C04 offer SHIFT+PRINT? Types 80, 90 and 100 do not (tested 2026-12-04). NOT KNOWN. Needs ND-63.033.2 or a real graphic-option terminal trace.
- Type 78 is now in `DDBTABLES-G06:VTM` on the K-102 image (added 2026-12-04). Whether that is wanted for a
  RetroTerm TDV 2200 is NOT VERIFIED; it is only for a Tektronix 4105.
- Does `VTM-COMPOUND-G03` work on a `DDBTABLES-G06` file? NOT VERIFIED.
- Is `DDB078:VTM` valid for G tables? The BG ND-500 paper names version G03 for it [MANUAL], the floppy copy
  is a 625-byte binary without a readable name [IMG].
- The G04 floppy image `210455G04-XX-01D` is not in the local archive.
- The G03 table file lists no readable terminal names the way the G06 file does; it is not decoded.

# 10 - Printers for SINTRAN and NOTIS: models, set-up, control codes, and what an emulated printer must do

This page tells which printers SINTRAN and NOTIS support, how to set one up and print a small NOTIS-WP document (Part 1), and what a
printer gets from the ND: the interface, the control codes of the line printer and of the Diablo 630, and how to see where a print
job starts and ends (Part 2). Part 2 is for anyone who emulates a printer or turns ND printouts into another format.

Marks: **[VERIFIED]** = taken from an ND manual or read from SINTRAN's code, with the source given. **[VERIFY]** = general
knowledge, to be checked against a datasheet before you rely on it. Octal is written like `430` (octal) or `14o`, hex like `0x0C`.

Related pages: line-printer registers
[08-CDC-9380-LINE-PRINTER-INTERFACE.md](08-CDC-9380-LINE-PRINTER-INTERFACE.md);
how the spooler works inside
[07a-CARVED-INTERNALS-FINDINGS.md](07a-CARVED-INTERNALS-FINDINGS.md); printing on a
terminal [09-PRINTING-VIA-TERMINAL-AND-RETROTERM.md](09-PRINTING-VIA-TERMINAL-AND-RETROTERM.md);
a Diablo step by step [11-DIABLO-SETUP-SINTRAN-AND-NOTIS.md](11-DIABLO-SETUP-SINTRAN-AND-NOTIS.md);
NOTIS printing `../../Reference-Manuals/Notis/NOTIS-PRINTING-AND-A4-PAGES.md`.

---

# PART 1 - USER GUIDE

## 1. What printers are supported [VERIFIED]

Two layers support printers: **SINTRAN** (the driver and the spooler) and **NOTIS**
(its own table of printer definitions).

SINTRAN line-printer interface types (read from the code, see
`../Devices/LINE-PRINTER-CONFIG-INSPECTION.md`): **1 = DMA (Fujitsu)**,
**2 = Parallel (CDC/DP, e.g. CDC 9380 at device 430)**, **3 = Serial**. Plus
matrix/character printers on a terminal line (`PRINTER`) and the Versatec
plotter. See [02-HARDWARE-DEVICES.md](02-HARDWARE-DEVICES.md).

NOTIS-WP supported printer models (from `10079K_NOTIS-WP.md`):

| Class | Models | Quality |
|-------|--------|---------|
| Daisy-wheel | Data Products DP-55 (ND-235), Diablo 1610 / 1650 / 630, TEC-F10 | letter quality (best) |
| Matrix | Philips GP 300 L (ND-408/410/447), Epson MX-80 (ND-423), RX-80 (ND-224), HX-20 | NLQ / draft |
| Line printer | `LINE-PRINTER` / CDC 9380 (only ones that allow over-printing) | draft, fast |
| Plotter (NOTIS-BG) | HP 7475A (ND-218, HP-GL), Philips ND-447/448, Versatec | vector / raster graphics |

The **Philips GP 300 / GP 300 L** (ND-408/410/447) is a **9-wire dot-matrix** printer with an NLQ mode, **not** a
daisy-wheel (NDWiki), and NOTIS-BG drove it for graphics, which a daisy-wheel cannot print. The **DP-55** is called a "Daisy wheel printer" in
`10079K_NOTIS-WP.md` line 935.

NOTIS-WP and NOTIS-TF support no laser printer. Typesetters were used only from the separate
NORTEXT product (section 5.4). The best text printer for NOTIS is the **Diablo
daisy-wheel**; NOTIS-TF sends shadow-bold and font/pitch codes to it.

### 1.1 Norsk Data's own printer catalogue [VERIFIED]

Product numbers and models from ND's product sheets:

| ND no. | Model | Class |
|--------|-------|-------|
| **ND-232** (+233 feeder, 234 cover) | **Diablo 1650 TEXT PRINTER, RS-232** - "word processor quality", proportional spacing, plotting, backward print, two-colour | daisy-wheel (the letter-quality target) |
| ND-424 (also ND-423) | Epson MX-80 | matrix |
| ND-408/410/447 | Philips GP 300 L | matrix (NLQ, multi-font) |
| ND-104701 / ND-103380 | Epson LX-80 | matrix |
| ND-110090 / ND-741259 | Epson LX-86 | matrix |
| ND-475 | GENICOM 3024 | matrix |
| ND-110278 | ND Matrix Printer ADP 515 | matrix |
| ND-616 CN (ND-12.043/044; fonts ND-211419) | ND 616 CN Printer (downloadable fonts) | matrix/colour |
| ND-460 TTP (ND-12.064) | ND Personal Printer 460 TTP | thermal-transfer personal |
| ND-433X | Line Printer, 1000 lpm | line |
| ND-452 | Line Printer | line |
| ND-110383 | ND Line Printer 815 BPA | line |
| ND-425X/426X/427X | TERMINET 340 (current-loop / parallel / RS-232) | line |
| ND-418X/419X | Tally 1612, 160 cps | matrix |
| ND-652 / ND-106520 | Versatec Controller (DMA) | electrostatic raster |
| ND-218 | HP 7475 plotter | vector plotter |
| ND-10644 ... ND-10885 | NORTEXT-100 Typesetter Output modules (Lasercomp, LN202, CG8400/8600, APS, Digiset, Metroset, AGFA P400, Harris 7450, Unisetter, Philips GP-300) | phototypesetter (NORTEXT only) |

ND's catalogue has **no** printer called "DIALOG", "TELFIPS" or "ASTRID"; those names in
`WP-PRINTERS` are logical names, not hardware (section 5.0).

## 2. Setting up a printer [VERIFIED]

### 2.1 Central spooled printer (the normal case)

SINTRAN side (as user SYSTEM), see [03-CONFIGURATION.md](03-CONFIGURATION.md):

1. Bind a peripheral file to the printer's device number:
   `@SET-PERIPHERAL-FILE "LINE-PRINTER",5` (device 5 = line printer 1).
2. Create extra versions so there are spooling files (buffers):
   `@CREATE-FILE LINE-PRINTER;10,0` (1 real + 9 spooling files).
3. If it is a special-interface line printer, set its type in SINGEN
   ("Define printer type": 1 DMA / 2 Parallel / 3 Serial) or bind the spooling
   index in the service program:
   `*SET-SPOOLING-DEVICE-NUMBER 1,5 Y Y Y`.
4. Start the spooler: `@START-SPOOLING LINE-PRINTER`.

NOTIS side: add the printer to the printer-definition text file
**`WP-PRINTERS:TEXT`** (columns: Printer Type | SINTRAN file name | Logical name
| Feed T/S/D | Default start | Font/Nationality), edited during **`INSTALL-WP`**.
Pick the default in NOTIS-WP **Menu no. 4**. The logical NOTIS name must map to
the SINTRAN peripheral/spooling file name.

### 2.2 Printer on the user's own terminal (local) [VERIFIED]

For a printer on the ND-NOTIS terminal auxiliary port:

1. SINTRAN: `@SET-TERMINAL-FILE "EPSON"` (routes to the terminal's printer port),
   and disable that line's login if it is a dedicated printer line
   (`*REMOVE-FROM-BACKGROUND-TABLE <ldn>`).
2. NOTIS: add the name (e.g. `EPSON`, or `TERMINAL`) to `WP-PRINTERS:TEXT`.

Warning (from the manual): local terminal printing is unbuffered - "your terminal
will hang unless you have a local printer". See
[09-PRINTING-VIA-TERMINAL-AND-RETROTERM.md](09-PRINTING-VIA-TERMINAL-AND-RETROTERM.md).

## 3. Edit a small document in NOTIS-WP and print it [VERIFIED]

```
@NOTIS-WP-ENG                 ; start the editor (terminal type must be 53)
                              ; WP: appears at the Home position

; --- create and type a document ---
; press the down-arrow / HOME to reach the WORK AREA, then type:

^H1=My First Letter;          ; a page header (print directive)
^JM;C;                        ; centre-justify the next lines
Dear Reader,
^JM;S;                        ; back to stretch (smooth right margin)
This is a small document written in NOTIS-WP on an ND-100.
It will be printed on the line printer.

; --- store it (Home command W) ---
; go to HOME position, type:
W "MY-LETTER"                 ; stores MY-LETTER:TEXT

; --- print it (PRINT key, or Home command O) ---
; the dialog:
DEVICE NAME:                  ; Enter = default printer, or type LINE-PRINTER
AREA:                         ; Enter = whole document
NO. OF COPIES:1               ; only honoured if the printer has a spooling file
PAGE LIST:                    ; Enter = all pages
FORMAT? Y                     ; Y = apply the ^ directives and menus
```

For a plain paginated document this is all you need - NOTIS-WP's own PRINT
formats it. For sophisticated layout (chapters, TOC, index) press **SHIFT+PRINT**
to run **NOTIS-TF** first, proof the `:OUT` file in Inspect mode, then print with
**C**. Either way the bytes end up at a SINTRAN spooling/peripheral file and the
SINTRAN spooler drives the printer.

---

# PART 2 - WHAT A PRINTER GETS FROM THE ND

## 4. What an emulated printer must do

To SINTRAN and NOTIS an emulated printer has to look like one of the real controllers: the same registers, status bits and
interrupts. Then the normal driver and spooler work without any change. Two rules follow:

- Always be ready: no "out of paper", no "not ready" (section 6).
- Take the characters as they come, and find the page breaks and the end of the job in the stream (sections 7 and 8).

## 5. The printers compared

For text the **Diablo 630** command set gives the most: letter quality, exact positions and the word-processing attributes. The
CDC 9380 line printer is the simplest to emulate, and HP-GL (HP 7475A) is the one for NOTIS-BG drawings.

### 5.0 Which Diablo, and the names that are not printers

- **ND's letter-quality printer is the Diablo 1650, sold as ND-232** ("TEXT PRINTER, Diablo 1650 for RS 232 Interface", ND product sheet
  ND-232-B1-EN). It is built on "Diablo's field proven Model
  1355/WP printer mechanism", gives **"word processor quality" output that
  "can include two-colour printing and graphics"**, with options for
  **"true proportional spacing and right margin justification, plotting, backward
  printing, and remote diagnostics"**. Interface: **RS-232-C**, switchable
  110/300/1200 baud, optional to 9600. Accessories: ND-233 cut-sheet feeder,
  ND-234 acoustic cover.
- **"DIALOG-15xx/16xx/17xx", "TELFIPS-300/700" and "ASTRID" are not ND printers.** The NOTIS manual says that the logical names in
  `WP-PRINTERS` are chosen at each site and are "independent of the real
  Sintran-III file name". They are example names in the sample printer-definition file. "DIALOG-1650" is most likely
  a name for the ND-232 Diablo 1650.

### 5.1 Diablo 630

- **Quality:** letter quality, "equivalent to an IBM Selectric"; the line printer and the Epson and
  Philips matrix printers give draft or NLQ.
- **Positions:** horizontal steps of 1/120 inch (HMI) and vertical steps of 1/48 inch (VMI), absolute horizontal and vertical tabs,
  proportional spacing, half-line feeds for super/subscript, bold `ESC O`, shadow `ESC W`, auto-underline `ESC E`/`ESC R`. Full table in
  section 7.2.
- **A common standard:** many daisy-wheel and later laser printers have a "Diablo 630 mode".
- **Documented:** the Diablo 630 API, SPI and HPRO5 manuals are on bitsavers/archive.org, and the open-source
  **Diab2PS** program turns Diablo 630 streams into PostScript.
- **NOTIS knows it:** `^BT` shadow-bold and the WP attribute codes of NOTIS-TF are for the Diablo. NOTIS-WP lists Diablo 1610/1650,
  and the K release note (line 970) says "The Diablo 630 printer
  will now be handled properly."

The plain Diablo **SPI** set does **not** have bold, shadow and underline; they belong to the **630 ECS/API (Word-Processing)
set**. A NOTIS-WP stream almost certainly uses that one.

### 5.2 The daisy-wheel family

The daisy-wheels have a common core (`ESC US n` HMI 1/120",
`ESC RS n` VMI 1/48"):

| Printer | What is known | Notes |
|---------|--------|-------|
| **Diablo 630 ECS/API** | codes read from the Diablo manuals | the reference |
| Diablo 1610 / 1650 | same core, WP-attribute bytes less documented | covered by the 630 set |
| Qume Sprint | a parallel standard with equal features; **no programming manual found** | where it differs is not known |
| TEC-F10 / C.Itoh | "Diablo-630-like", but programs of the time treat it as a printer of its own, so it differs somewhere | where is not known |
| Data Products DP-55 | ND calls it a daisy-wheel; **no command manual found** | its codes are not known |

For Qume, F10 and DP-55 only a captured NOTIS-WP byte stream, or the maker's manual, can tell the codes.

### 5.3 The other printers

- **CDC 9380 line printer (device 430):** registers in [08-CDC-9380-LINE-PRINTER-INTERFACE.md](08-CDC-9380-LINE-PRINTER-INTERFACE.md).
  SINTRAN has a driver for it. Text only, one font; bold and underline by over-printing.
- **HP 7475A / HP-GL (ND-218):** the plotter for NOTIS-BG. Its stream is vectors: lines, arcs, stroked text, 6 pens. A
  documented standard.
- **Epson RX-80 / ESC/P:** documented, with bit-image graphics (60-240 dpi), 9-pin draft quality.
- **Versatec (603-606):** 200 dpi electrostatic raster; takes a bitmap and has almost no commands.

### 5.4 Typesetters

Typesetters were driven only from NORTEXT-100, a separate product from ND COMTEC, never from NOTIS-WP or NOTIS-TF. The brochure "TYPESETTER
OUTPUT - NORTEXT-100 Typesetter output modules" (ND-10644-A1-EN) lists a **separate
"output module" program** for each machine - Monotype Lasercomp
(ND-10644), CG8400/CG8600 (ND-10820/21), Linotron LN202 German/Scandinavian
(ND-10822/10874), APS + APS Micro5 (ND-10823), Digiset T20/T40 (ND-10824/10880),
Metroset (ND-10825), AGFA P400 (ND-10875), Unisetter (ND-10876), Harris 7450
(ND-10882), and Philips GP-300 (ND-10885). Each "is adjusted to fit the
specialities of one certain typesetter" and turns NORTEXT-100 typographic
codes into that typesetter's format through font, typesetter and conversion
tables. They need the NORTEXT-100 Editor (ND-10800).

The typesetters' own input formats were mostly secret. For the Linotron 202, Bell Labs had to take the machine apart to find out how to drive it. Their
output is film or photo paper, not text.

### 5.5 Sources

Diablo 630 API/SPI/HPRO5 manuals (bitsavers/archive.org); Diab2PS
(github.com/wwarthen/Diab2PS); en.wikipedia.org/wiki/Diablo_630 and /Qume; ESC/P and HP-GL
references; Linotron 202 (cs.princeton.edu/~bwk/202/);
en.wikipedia.org/wiki/Compugraphic; ND's hardware list
(ndwiki.org/wiki/Hardware_list).

## 6. The interface

### CDC 9380 line printer: device 430 (434 for printer 2) [VERIFIED, page 08]

| IOX | Reg | Dir | Function |
|-----|-----|-----|----------|
| 430 | 0 | read | Read Data (loopback, test only) |
| 431 | 1 | write | **Write Data** (one character into the buffer) |
| 432 | 2 | read | **Read Status** |
| 433 | 3 | write | **Write Control** |

Control word (write, IOX 433) bits: b0 int-on-ready, b1 int-on-error, b2
**activate** (print buffered char), b3 test, b4 device/interface clear. Status
word (read, IOX 432) bits: b3 **ready for transfer**, b4 error, b5 not-ready, b6
out-of-paper, b11-12 band.

SINTRAN's driver works character by character: `write data -> activate -> wait ready-interrupt ->
next char` (read from the code, `../Devices/LINE-PRINTER-CONFIG-INSPECTION.md`). A real line printer sets
"ready for transfer" only when the mechanism has taken the character, after some milliseconds. An emulated one can set ready at once and give the
level-10 interrupt right after each `activate`; then the file is printed as fast as the CPU runs the driver. SINTRAN looks at ready, error
and paper, so those bits must be right.

The DMA line printer (type 1) hands over whole buffers instead of single characters.

### Diablo: a serial line

The Diablo is a **serial** printer. SINTRAN drives it as a **type-3 serial line printer**, or as a printer on a terminal
line through `WP-PRINTERS`. Its controller is then the asynchronous serial interface (the
4/8 line controller, see [02-HARDWARE-DEVICES.md](02-HARDWARE-DEVICES.md)), not the block at 430.

## 7. The control codes

### 7.1 CDC 9380 line printer [VERIFIED, page 08]

The interface passes these on; the effect on the page is in the last column:

| Code (octal) | Meaning | On the page |
|--------------|---------|------------|
| 40-176 (printable ASCII) | character | printed at the current column, move one column on |
| 11 (HT) | horizontal tab / space in CDC controller | advance to next column stop |
| 12 (LF) | line feed | next line, same column origin |
| 14 (FF) | form feed | **end of page** - new page |
| 15 (CR) | carriage return | column := 0 (enables **overprint** of the same line) |
| 20-33 | VFU channels (LP9, form control) | vertical skip to a form channel; treat 20 as FF-like |
| 0-37 others | illegal, ignored by the interface | ignore |

Bold and underline on this printer are **over-printing**: a line, `CR`, and the same line again at the same
positions (bold), or underscores over it (underline).

### 7.2 Diablo 630 ECS/API

From the Diablo 630 API (90440-00A), SPI (90449-01A) and HPRO5 (90441-01A)
manuals on bitsavers/archive.org, compared with the Diab2PS
source. `ESC` = 0x1B. Marks: **[V]** = read from a Diablo manual
or the Diab2PS source; **[V-ECS]** = from the Word-Processing/ECS set (check
the exact byte in the API manual); **[?]** = less sure, check
before use. `(n)` = one following count/position byte (not an ASCII digit).

Motion and positioning:

| Function | Bytes | Meaning | Ver |
|----------|-------|---------|-----|
| Set HMI (horizontal motion index) | `ESC US (n)` = 1B 1F n | HMI = (n-1) x **1/120 inch** | [V] |
| Set VMI (vertical motion index) | `ESC RS (n)` = 1B 1E n | VMI = (n-1) x **1/48 inch** | [V] |
| HMI from pitch switch | `ESC S` = 1B 53 | cancel programmed HMI | [V] |
| Absolute horizontal tab | `ESC HT (n)` = 1B 09 n | move to print column n | [V] |
| Absolute vertical tab | `ESC VT (n)` = 1B 0B n | move to line n | [V] |
| Set / clear / clear-all H-tab | `ESC 1` / `ESC 8` / `ESC 2` | tab stop management | [V] |
| Left / right margin | `ESC 9` / `ESC 0` | set at current column | [?] |
| Form length (lines/page) | `ESC FF (n)` = 1B 0C n | 1-126 | [V] |
| Proportional spacing on / off | `ESC P` / `ESC Q` = 1B 50 / 1B 51 | PS carriage | [V] |
| Forward / backward print | `ESC 5` / `ESC 6` | R-to-L printing | [V] |

Base ASCII controls and vertical specials:

| Function | Bytes | Effect | Ver |
|----------|-------|------------|-----|
| CR / LF / FF / BS | 0D / 0A / 0C / 08 | col:=0 / next line (one VMI) / page break / back one HMI | [V] |
| HT / VT | 09 / 0B | to preset horizontal / vertical tab stop | [V] |
| Microspace backspace 1/120" | `ESC BS` = 1B 08 | fine back step (PS) | [V] |
| Reverse (negative) line feed | `ESC LF` = 1B 0A | paper up one line | [V] |
| Half-line feed up (superscript) | `ESC U` = 1B 55 | raise 1/2 line | [V] |
| Half-line feed down (subscript) | `ESC D` = 1B 44 | lower 1/2 line | [V] |

Word-processing attributes (630 ECS/API set; the plain SPI set does not have them):

| Function | Bytes | Effect | Ver |
|----------|-------|------------|-----|
| Auto-underline on / off | `ESC E` / `ESC R` = 1B 45 / 1B 52 | underline run | [V-ECS] |
| Bold (double-strike) on | `ESC O` = 1B 4F | bold (letter O, not zero) | [V-ECS] |
| Shadow print on | `ESC W` = 1B 57 | heavier bold | [V-ECS] |
| Bold / shadow off | `ESC &` = 1B 26 | end emphasis | [V-ECS] |
| Ribbon secondary (red) / primary (black) | `ESC A` / `ESC B` | colour run (NOTIS-TF ^BT can use 2nd pass) | [V] |
| ECS glyph-row shift | `SI` / `SO` = 0F / 0E | second wheel row (symbols/Greek/fractions) | [V] |

Reset / graphics:

| Function | Bytes | Note | Ver |
|----------|-------|------|-----|
| Remote reset / initialise | `ESC CR P` = 1B 0D 50 | ~1 s to complete | [V] |
| HyPlot vector graphics on / off | `ESC 3` / `ESC 4` = 1B 33 / 1B 34 | 120x48 dot grid; BS/LF become fine steps. Diab2PS does NOT implement this - check in the API manual | [?] |

The pitch is set in HMI/VMI units, so super- and subscript (half-line feeds), proportional spacing and microspacing give exact positions
on the page.

### 7.3 What the printer does NOT see

NOTIS `^...;` directives and NOTIS-TF macros are worked out **before** printing.
The printer gets only plain characters and the control codes above.

## 8. Where a print job starts and ends

The interface has no "start of job" or "end of job". These are the signs of it:

- **Start:** the first `Write Data` (IOX 431), or the first `activate`, after a quiet period.
- **Page break:** `FF` (14o), or the top-of-form channel (20o). A file normally ends with a `FF`.
- **End:** a pause in the stream. Between two queued files SINTRAN takes the next
  entry from the queue, opens the file and starts the driver, which takes longer than the gaps within a file. Control-word bit 4 (interface clear) may
  also come between files; whether the spooler sends it there is not known.

The spooler's own monitor calls mark the exact limits, and can be watched from a debugger. From
[07a-CARVED-INTERNALS-FINDINGS.md](07a-CARVED-INTERNALS-FINDINGS.md):

- `GetSpoolingEntry` (**MON 55**, worker 106212B) takes the next entry from the queue: the start of a job. The entry has the file name, user
  and job name (fields `SPFNA`/`SPUME`/`SPJNx` off `LSPOQ=162122B`).
- `SPCLO` (**MON 40**, worker 067572B) closes a spooling file: the end of a job.

Printing straight to the printer or through a terminal file does not use these calls.

## 9. Page size and pitch

A line printer has a fixed pitch, typically 10 characters per inch and 6 lines per inch, with up to 132 columns **[VERIFY]**. In NOTIS the "Font" column of
`WP-PRINTERS` gives a number for each printer (e.g. `8.0`, `11.7`). The default page of NOTIS-TF is made for A4 at 12 characters per inch (see the NOTIS
page).

## 10. What is not known

- The exact characters and lines per inch, and the column count, that SINTRAN and NOTIS take as default for each printer.
- Whether the spooler sends interface clear (control b4) between queued files.
- The Diablo 630 bytes marked **[V-ECS]** and **[?]** in section 7.2, and where Qume, TEC-F10 and DP-55 differ from the Diablo.
- The generic line-printer driver code and the exact order in which the spooler closes a file
  ([07a-CARVED-INTERNALS-FINDINGS.md](07a-CARVED-INTERNALS-FINDINGS.md)).

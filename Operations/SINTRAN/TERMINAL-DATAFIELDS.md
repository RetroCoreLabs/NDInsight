# SINTRAN III terminal datafields, and making every terminal type 93 or 103 at boot

What a terminal's datafield holds, every flag bit that the manuals and the symbol tables
name, and how to make every terminal start as a Tandberg TDV 2200/9S NOTIS terminal
(type 93) or TDV 2200/9S-25 NOTIS (type 103) after each start of SINTRAN.

Every fact carries its source. Anything not read in a source or measured is marked
**GUESS, NOT VALIDATED**.

Sources used (all inside this repository):

| Short name | File |
|---|---|
| SUPERVISOR | `Operations/SINTRAN/ND-30.003.007 EN SINTRAN III System Supervisor.md` |
| DATAFIELDS | `Reference-Manuals/ND-60.112.01 SINTRAN III System documentation Appendix A - Data Fields.md` |
| VSX-DOC | `Reference-Manuals/ND-820023-1-EN SINTRAN III-VSX System Documentation.md` |
| MONCALLS | `Developer/MON/Monitor Calls.md` (ND-860228-2, "ND Terminal Types", pages 638-639) |
| IO-SYSTEM | `Reference-Manuals/ND-06.016.01_NORD-100_Input_Output_System.md` |
| SYMBOLS | `SINTRAN/NPL-SOURCE/SYMBOLS/M06/SYMBOL-1-LIST.SYMB.TXT` (same values in J, K03, L07 and the other M06 lists) |
| DRIVER | `SINTRAN/NPL-SOURCE/NPL/MP-P2-TERM-DRIV.NPL` (terminal driver source) |

---

## 1. The short answer: why type 93 turns into -5027, and why Backspace then works

**What happens.** After `@SET-TERMINAL-TYPE ,93` the command `@GET-TERMINAL-TYPE` gives back
`93`. After any program that uses VTM (the Virtual Terminal Manager - PED, NOTIS, S3-CONF and
other screen programs) has run on that terminal, `@GET-TERMINAL-TYPE` gives a negative number
instead, and from then on Backspace really deletes on the screen (Ronny's observation on the
real ND-110, 2026-12-19).

**Why the number changes.** The terminal type word (CTTYP, in the input datafield) holds more
than the model number. Bits 0-7 are the model; bits 10-15 are "attribute" bits that say what the
terminal can do. When only the model number is set, VTM fills in the attribute bits on its
first call. `@GET-TERMINAL-TYPE` prints the whole word as a signed number, so with bit 15 set it
comes out negative. SUPERVISOR section 6.4.1 (page 271) shows exactly this: `-5029` "is the same
as terminal type 91", and section 6.4.4 (page 280): "It is not necessary to set anything but the
terminal type before running an application using VTM. The remaining attributes will then be
modified automatically."

**CTTYP bits** (SUPERVISOR 6.4.4, "CTYTP bit assignment", page 279):

| Bit | Value (octal) | Value (decimal) | Name | Meaning when set |
|---|---|---|---|---|
| 15 | 100000 | 32768 | ND | bits 0-7 hold an official ND terminal type |
| 14 | 040000 | 16384 | VDU | the terminal is a screen, not a printing terminal |
| 13 | 020000 | 8192 | BS | ASCII Back Space is handled correctly |
| 12 | 010000 | 4096 | FF | ASCII Form Feed gives a new page or clears the screen |
| 11 | 004000 | 2048 | CPOS | the terminal has cursor positioning |
| 10 | 002000 | 1024 | ESC | the terminal can send ESC sequences on input |
| 9-8 | - | - | - | zero |
| 7-0 | - | - | type | the model number (table in section 5) |

**The packed values for 93 and 103.** These are printed in the manuals, not worked out here:

| Type | Model (MONCALLS page 639) | CTTYP octal | CTTYP decimal (unsigned) | As `@GET-TERMINAL-TYPE` prints it |
|---|---|---|---|---|
| 93 | Tandberg TDV-2200/9S ND-NOTIS | `166135` | 60509 | `-5027` |
| 103 | Tandberg TDV 2200/9S 25 NOTIS | `166147` | 60519 | `-5017` |

`166135` for a TDV 2200/9S is also used in SUPERVISOR appendix H.7 (page 420). The signed
numbers are plain arithmetic on the octal values (166135B = 60509; 60509 - 65536 = -5027).
The attribute part `166000B` = bits 15, 14, 13, 11, 10 set: ND, VDU, BS, CPOS, ESC - and FF
**not** set.

**Measured 2026-12-19** on an emulated SINTRAN III VSX/500 M machine: a copy of the same
SINTRAN M disk the real ND-110 runs, on an emulated ND-100CX. Terminal 8, logged in as SYSTEM:

| Typed | `@GET-TERMINAL-TYPE` prints |
|---|---|
| (nothing set yet) | `0` |
| `@SET-TERMINAL-TYPE ,93` | `93` |
| then `@PED`, leave with SLUTT | `- 5027` |
| `@SET-TERMINAL-TYPE ,-5017` | `- 5017` (a negative number is accepted as it is) |
| `@SET-TERMINAL-TYPE ,103`, then `@PED`, leave | `- 5017` |

So VTM on version M writes exactly the values in the table above, and the M version's VTM
table has both 93 and 103. Not yet measured on the real ND-110 hardware itself.

**Why the BS bit matters for Backspace / rubout.** The manual's meaning of bit 13 is "Back
Space is handled correctly" (SUPERVISOR page 279). Ronny sees Backspace start to really delete
once the bits are set. **Where in SINTRAN bit 13 is read is NOT found yet.** The terminal driver
source (DRIVER) never tests a CTTYP bit: it only clears CTTYP to 0 (DRIVER lines 1865
`0=:CTTYP` "should term type be reset?" and 2054), and a search of every NPL file in
`SINTRAN/NPL-SOURCE/NPL/` finds CTTYP only in the driver, the TAD code and the start-up code
(PH-P2-OPPSTART lines 2675 and 2825, which copy a default `ZCTTYP`). So the switch between
"echo `^`" and "back-space, space, back-space" is not in the driver; it must be in the code that
does line editing (the command processor's input routine or the IOTRANS echo code). **GUESS, NOT
VALIDATED** - next place to look: the command processor carve under
`tools/sintran-segment-carver/versions/L-VSX-500/re/command-processor/` for a test of bit 13
(`20000B`) on word -17 of the terminal datafield.

**The fix.** Set the *packed* value at boot, so the attribute bits are there before any program
runs:

```
@SET-TERMINAL-TYPE 36 -5027
```

or permanently in the datafield with the service program: `CTTYP/166135` (section 6).
ND's own example sets the packed value the same way (SUPERVISOR appendix H.7: `CTTYP/166065`
for the console, a TDV 2200/9 type 53, and `CTTYP/166135` for a TDV 2200/9S on terminal 36).

---

## 2. The terminal datafield: two halves

Each terminal has two datafields, one for input (keyboard to computer) and one for output
(SUPERVISOR 6.4.4, page 276). They are named `DTxxR` (input) and `DTxxW` (output), xx = 01-64
(DATAFIELDS section 28.5). Most settings a supervisor changes (TSPEED, CTTYP, DFLAG, ROUSPEC,
CESC, TINFO) are in the **input** half.

Offsets are octal, relative to the datafield's start address (word 0).

### 2.1 Input datafield (non-VSX layout, DATAFIELDS page 47)

| Offset | Name | Meaning / initial value |
|---|---|---|
| -41 | PECH7 (10 words) | echo table 7 |
| -31 | PBRK7 (10 words) | break table 7 |
| -21 | ROUSPEC | address of a routine called for every input character (section 3.7) |
| -20 | NCBRK | characters since the last break character |
| -17 | CTYP / CTTYP | terminal type (section 1) |
| -16 | CCESC / CESC | escape character, initial 33B (section 3.8) |
| -15 | BRKMAX | maximum number of characters before break |
| -14 | TSPEED | line speed (section 3.5) |
| -13 | CNTREG | control register copy for the interface, initial 44005 (section 3.6) |
| -12 | DFLAG | flag word (section 3.1) |
| -11 | ECHOTAB | echo table, initial ECHO |
| -10 | BRKTAB | break table, initial BRK6 |
| -7 | LAST | last character read |
| -6 | TMSUB | time-out routine, TTIMR |
| -5 | TMR | time-out counter |
| -4 | TTMR | time-out start value, -3 |
| -3 | HDEV | hardware device number (IOX address) |
| -2 | STDRIV | start driver, STTIN |
| -1 | DRIVER | interrupt driver, TYENT |
| 0 | RESLINK | reservation link |
| 1 | RTRES | reserved by (RT program) |
| 2 | BWLINK | waiting queue link |
| 3 | TYPRING | type bits and protection ring, initial 110040 (section 3.3) |
| 4 | ISTATE | I/O state |
| 5 | MLINK | monitor queue link |
| 6 | MFUNC | monitor function, IORES |
| 7 | IOTRANS | transfer routine, TTGET |
| 10 | STDEV | start device, TEXIT |
| 11 | SETDV | set device, CLBUF |
| 12 | DFOPP | the opposite (output) datafield, DTxxW |
| 13 | DERROR | error code |
| 14 | BUFST | buffer start |
| 15 | MAX | buffer size, 40+40 |
| 16 | BHOLD | characters in buffer |
| 17 | HENTE | fetch pointer |
| 20 | CFREE | free places |
| 21 | FYLLE | fill pointer |
| 22 | BSTATE | background state (section 3.9) |
| 23 | TSTATE | time-slice state (section 3.10) |
| 24 | DBPROG | background program, BAKxx |
| 25 | DBADDR | |
| 26 | RIFIL | |
| 27 | BCHISTS | |
| 30 | DER0 (2 words) | |
| 32 | DER2 (6 words) | |
| 38 | BREGLOCK | (printed as 38 in the manual - not an octal number; check the page image) |
| 40 | DBPREG | |
| 41 | DBCTPRI | |
| 42 | FLAGB | flag word B (section 3.4) |

### 2.2 Output datafield (non-VSX layout, DATAFIELDS page 49)

| Offset | Name | Meaning / initial value |
|---|---|---|
| -10 | SCREEN | |
| -7 | EMPTFLAG | initial 1 |
| -6 | TMSUB | TTOMIR |
| -5 | TMR | |
| -4 | TMFR | -10 |
| -3 | HDEV | IOX address (+4 relative to input, e.g. 310+4 for terminal 1) |
| -2 | STDRIV | DWRIT |
| -1 | DRIVER | DWRIT |
| 0-13 | as the input part | TYPRING 110000, IOTRANS TTPUT, STDEV DMOUT, DFOPP DTxxR |
| 14-21 | buffer words | |
| 22 | MINBHOLD | 40 |
| 23 | ROFIL | |
| 24 | BCHOSTS | |
| 26 | CBUADR | (26-43 only for a background terminal) |
| 27 | NOCHAR | |
| 30 | CNOCHAR | |
| 31 | XNOCHAR | |
| 32 | ZOPRG | |
| 35 | ZOARG | |
| 40 | ZOSRG | |
| 43 | SBHOLD | |

### 2.3 The VSX layout (split datafield)

In SINTRAN VSX (versions K and later) the datafield is split: a small part stays resident in
the DPIT, the rest lies outside it (VSX-DOC appendix C.3.2, pages 289-291).

Resident part: -4 TDFPHPAGE, -3 TDFLGADDR, -2 STDRIV, -1 DRIVER, 0 RESLINK, 1 RTRES, 2 BWLINK,
3 TYPRING, 4 ISTATE (0 active, 1 I/O wait, 2 buffer wait, -1/-2 no-wait), 5 MLINK, 6 MFUNC.

Input part outside the DPIT - the same as 2.1 with these changes:

| Offset | Name | Note |
|---|---|---|
| -45 | TINFO | new; terminal information bits (section 3.2) |
| -44 / -34 | PECH7 / PBRK7 | moved down |
| -24 | INSMSG | |
| -23 | RSISTE | first character not yet echoed |
| -22 | BRECHOFL | break/echo flags |
| -16 | CESC | local (disconnect) character in bits 15-8, escape character in bits 7-0 |
| 0 | TDRADDR | |
| 1 | XDFOPP | |
| 2 | XOPPDF | |
| 4 | XONCR | XON character |
| 5 | XOFCR | XOFF character |
| 6 | - | not used |
| 43 | EUSADD | user escape |
| 44 | LUSADD | local function |

The CTTYP (-17), TSPEED (-14), CNTREG (-13), DFLAG (-12) and ROUSPEC (-21) offsets are the same
in both layouts, which is why the same `CHANGE-DATAFIELD` names work on every version.

Output part: as 2.2, plus 6 PDISPLAY and 25 ONSMSG (VSX-DOC page 291).

Not read yet: VSX-DOC page 292, "Terminal Data Field, SINTRAN Image and Save Areas, Input Part".

---

## 3. Every flag bit

Bit numbers come from the symbol tables (SYMBOLS - each name is defined there as `name=0000nn`,
nn the bit number in octal; shown here in decimal). The symbol table truncates names to five
characters; the full names are from DATAFIELDS page 91 and DRIVER.

### 3.1 DFLAG (input datafield, -12)

| Bit | Octal mask | Name (symbol) | Meaning | Source of meaning |
|---|---|---|---|---|
| 0 | 1 | 5ECHO | the driver may echo | DATAFIELDS p91; DRIVER line 65 |
| 1 | 2 | 5BREAK | break flag | DATAFIELDS p91 (no DFLAG symbol in SYMBOLS: 5BREA=1 there is a different word) |
| 2 | 4 | 5SPEC | special break character; do not echo the next character | DATAFIELDS p91; SYMBOLS 5SPEC=2 |
| 3 | 10 | 5HDUP / 5MDUP | half duplex - the terminal is NOT to get echo | SYMBOLS 5HDUP=3; SUPERVISOR p281 "bit 3: set if terminal is NOT to get echo" |
| 4 | 20 | 5FIMO | fixed line modem | DATAFIELDS p91; SYMBOLS 5FIMO=4 |
| 5 | 40 | 5RQI | SINTRAN III communication | DATAFIELDS p91; SYMBOLS 5RQI=5 |
| 5 | 40 | 5CTRLO | CTRL-O state (driver use) | DRIVER lines 50-58; SYMBOLS 5CTRL=5 - shares bit 5 with 5RQI |
| 6 | 100 | 5WRQI | SINTRAN III communication | DATAFIELDS p91; SYMBOLS 5WRQI=6 |
| 6 | 100 | 5ALEC | the whole buffer has been echoed by the driver | DRIVER lines 85-87; SYMBOLS 5ALEC=6 - shares bit 6 |
| 7 | 200 | 5XON | print XON next | DATAFIELDS p91; SYMBOLS 5XON=7 |
| 8 | 400 | 5XOFF | print XOFF next | DATAFIELDS p91; SYMBOLS 5XOFF=10B |
| 9 | 1000 | 5XDEVICE | the terminal sends XOFF/XON and SINTRAN obeys them (stops its output) | SYMBOLS 5XDEV=11B; DRIVER line 173 `XOFTR: IF DFLAG BIT 5XDEVICE  % XOFF/XON CHECKING FOR THIS TERMINAL?`, lines 179-187 stop/restart output; SUPERVISOR p281 "XON/XOFF handled on output" |
| 10 | 2000 | 5OXON | output is stopped by an XOFF from the terminal (driver state) | SYMBOLS 5OXON=12B; DRIVER lines 180, 1280-1291 |
| 11 | 4000 | 5CAPITAL | convert input to capitals (echo too) | SYMBOLS 5CAPI=13B; DRIVER line 36; SUPERVISOR p281 |
| 12 | 10000 | 6XOFF | buffer almost full, XOFF has been sent | DATAFIELDS p91; SYMBOLS 6XOFF=14B |
| 13 | 20000 | 5IESC | ESC does not break | SYMBOLS 5IESC=15B; SUPERVISOR p281 |
| 14 | 40000 | 5LBRK | missing carrier / line error | SYMBOLS 5LBRK=16B; DRIVER lines 303, 1082, 1212 |
| 15 | 100000 | 5RDEVICE | SINTRAN sends XOFF/XON to the terminal when its input buffer is nearly full | SYMBOLS 5RDEV=17B; DRIVER lines 1243-1256; SUPERVISOR p281 "bit 15: handles XON/OFF on input" |

**Disagreement found and settled.** DATAFIELDS page 91 names bit 15 "5LBLOG, logout on missing
carrier". The symbol table says `5LBLO=5` (bit 5) and the code uses it on **FLAGB**, not DFLAG
(`PH-P2-OPPSTART.NPL` line 2673 `BONE 5LBLOG=:X.FLAGB`, `MP-P2-TAD.NPL` line 175). Bit 15 of
DFLAG is `5RDEVICE` in the symbols and the driver, which matches SUPERVISOR page 281. So the
page-91 entry for bit 15 is wrong or is from an older version; **trust SUPERVISOR and the
source**: DFLAG `1000B` = obey XON/XOFF from the terminal, `100000B` = send XON/XOFF to the
terminal.

SUPERVISOR page 281 warns: do not set bit 15 when the terminal is on a FIFO interface (ND-102730
/ ND-102740), because SINTRAN then cannot use the FIFO on output. The usual value is
`DFLAG/1000` (SUPERVISOR p281 example and appendix H.7).

The command `@TERMINAL-MODE` (capital letters, delay after CR, stop on full page, logout on
missing carrier) changes some of these bits (SUPERVISOR p280).

### 3.2 TINFO (input datafield, -45, VSX only; memory copy only)

| Bit | Name (symbol) | Meaning | Source |
|---|---|---|---|
| 0 | 5FIFO | FIFO terminal interface (ND-102730/102740) | SYMBOLS 5FIFO=0; SUPERVISOR p282 |
| 1 | 5ENABLE | "master display" set | SYMBOLS 5ENAB=1; DRIVER line 338 |
| 3 | - | terminal used as a printer; no background program on it | SUPERVISOR p282 |
| 4 | - | EPSON printer on the terminal | SUPERVISOR p282 |
| 5 | 58BIT | 8-bit mode | SYMBOLS 58BIT=5; DRIVER line 1871 |
| 6 | 5UMOD | unmodified input, no parity | SYMBOLS 5UMOD=6; SUPERVISOR p282 |
| 7 | 5CRDLY | carriage-return delay | SYMBOLS 5CRDL=7; DRIVER line 334; SUPERVISOR p282 |
| 9 | 5ERRMSG | error message pending | SYMBOLS 5ERRM=11B; DRIVER line 661 |
| 10 | 5VSPEED | variable speed allowed | SYMBOLS 5VSPE=12B; DRIVER line 1162 |
| 11 | 5SPNFOUND | speed not found | SYMBOLS 5SPNF=13B; DRIVER line 1191 |
| 12 | - | Telefix terminal (modem) | SUPERVISOR p282 |
| 13 | 5FRER | framing error | SYMBOLS 5FRER=15B; DRIVER line 1093 |
| 14 | 5PAER | parity error | SYMBOLS 5PAER=16B; DRIVER line 1093 |
| 15 | 5BFUL | buffer full | SYMBOLS 5BFUL=17B; DRIVER line 61 |

TINFO is "only stored in the memory part" (SUPERVISOR p281), so `CHANGE-DATAFIELD` with
image/save-area does not make a TINFO change permanent.

### 3.3 TYPRING (word 3, both halves)

Bits 0-7 are the protection ring. Named bits (SYMBOLS):

| Bit | Symbol | Meaning |
|---|---|---|
| 2 | 5CLDV | (meaning not read) |
| 3 | 5NORES | no reservation (name only) |
| 4 | 5BAD | (TAD: bad) |
| 5 | 5TERM | it is a terminal |
| 6 | 5IBDV | (meaning not read) |
| 7 | 5INVR | invert (name only) |
| 8 | 5FLOP | floppy |
| 9 | 5MT | magnetic tape |
| 10 | M144B | (meaning not read) |
| 11 | 5SPLTDF | split datafield (VSX; VSX-DOC line 6837 says bit 13, the symbol table says 5SPLI=13B = bit 11) |
| 12 | 5ISET | (meaning not read) |
| 13 | 5CONCT | connected |
| 14 | 5RFILE | remote file |
| 15 | 5IOBT | I/O bit (meaning not read) |

The bit numbers 2-7 overlap the ring field; the manual diagram (VSX-DOC line 1167) is unclear in
the OCR copy. **Check against the page image before using these.** Initial values: input
`110040B`, output `110000B` (DATAFIELDS p47/p49). Do not change TYPRING.

### 3.4 FLAGB (input datafield, +42)

| Bit | Symbol | Meaning (DATAFIELDS p48) |
|---|---|---|
| 0 | 5NOSLICE (symbol 5NOSL=7?) | fixed priority - **the symbol table says 5NOSL=7, the manual says bit 0; not settled** |
| 1 | 5ESCON | escape allowed in command mode (SYMBOLS 5ESCO=1) |
| 2 | 5ESC2SET | escape typed, not yet served (SYMBOLS 5ESC2=2) |
| 3 | 5LOGOUT | (SYMBOLS 5LOGO=3) log out |
| 4 | 5ABJOB | abort job (SYMBOLS 5ABJO=4) |
| 5 | 5LBLOG | log out on missing carrier (SYMBOLS 5LBLO=5; PH-P2-OPPSTART line 2673 sets it for every terminal at start: "ALWAYS LOGOUT ON MISSING CARRIERE") |
| 5 | 5OLBRK | missing carrier on output (DATAFIELDS p48 - shares bit 5 per the manual; no symbol found) |

The manual's FLAGB list (p48: 0 5NOSLICE, 1 5ESCON, 2 5ESC2SET, 3 5LOGOUT, 4 5ABJOB, 5 5OLBRK)
does not match the symbols for bits 0 and 5. Treat FLAGB as not for hand editing.

### 3.5 TSPEED (input datafield, -14)

SUPERVISOR table 19 (page 278). Input speed and output speed are added for split speed. A warm
start is needed for a TSPEED change to take effect (SUPERVISOR p278). `177777B` = keep the speed
set by the interface switches (SUPERVISOR p277).

| Bits/s | Input part | Output part | Same both ways |
|---|---|---|---|
| 19200 | 0 | 0 | 0 (only the ND-102740 FIFO interface) |
| 9600 | 10 | 200 | 210 |
| 4800 | 11 | 220 | 231 |
| 2400 | 14 | 300 | 314 |
| 1800 | 12 | 240 | 252 |
| 1200 | 13 | 260 | 273 |
| 600 | 6 | 140 | 146 |
| 300 | 15 | 320 | 335 |
| 200 | 5 | 120 | 125 |
| 150 | 16 | 340 | 356 |
| 134.5 | 4 | 100 | 104 |
| 110 | 17 | 360 | 377 |
| 75 | 3 | 60 | 63 |
| 50 | 2 | 40 | 42 |
| 100 | 1 | 20 | 21 (not on ND-102740) |

All values octal. By the table, 9600 out and 1200 in is 200 + 13 = 213. The manual's own
examples do not agree with that: page 279 writes "108 + 260T = 2708" and then sets 210, and
appendix H.7 uses `TSPEED/270` (by the table, 260 + 10 = 1200 out, 9600 in). **These examples
are unclear in the OCR copy; check the page images before copying them.**

Terminals come in groups of four sharing one speed setting: change TSPEED for all four in the
group (SUPERVISOR p278, "Appendix X"). DATAFIELDS page 91 gives an older table for the 11122
current-loop and 1147 V.24 cards (2400 = 167 there, not 314); use table 19 for ND-100/ND-110
interfaces.

### 3.6 CNTREG (input datafield, -13)

The control word the driver writes to the terminal interface (DRIVER lines 179, 1097, 1223).
Bits from IO-SYSTEM pages 176 and 182:

| Bit | Meaning |
|---|---|
| 0 | enable interrupt (on input data / ready) |
| 2 | used by the driver to stop and restart (XON/XOFF) - DRIVER lines 179/186 clear and set it |
| 3 | test mode (loop back) |
| 4 | (V.24 card) start time-out for breaking connection |
| 7 | (V.24) pin 19 - DRIVER line 1244 "RESET PIN 19 (V.24)" |
| 12-11 | character length: 00 = 8, 01 = 7, 10 = 6, 11 = 5 bits |
| 13 | 0 = 2 stop bits, 1 = 1 stop bit |
| 14 | 1 = add even parity / check parity |

Initial value `44005B` = bits 14, 11, 2, 0: 7 bits + even parity, 2 stop bits, interrupt on
(arithmetic on the bit table above). Do not change CNTREG by hand unless the line needs another
character format.

### 3.7 ROUSPEC (-21)

Address of a routine called for every input character; 0 = none. Standard SINTRAN sets it to
`XOFTR`, the routine that handles CTRL-Q / CTRL-S (SUPERVISOR p282). ND's example mode file
sets `ROUSPEC/0` (appendix H.7), which turns that routine off.

### 3.8 CESC (-16)

Local character in bits 15-8 (default 0, CTRL-@), escape character in bits 7-0 (default 33B)
(SUPERVISOR p282). Change with `@DEFINE-ESCAPE-CHARACTER`.

### 3.9 BSTATE (+22) and 3.10 TSTATE (+23) - read only

BSTATE (DATAFIELDS p48): 0 not logged in, 1 command, 2 user program, 3 escape typed, 4 error
printout, 5 remote processing, 6 rubout, 7 remote file transfer.

TSTATE (DATAFIELDS p48): 0 outside time slice (priority 20), 1 inside (40), 2 after break (60),
3 after break, priority not yet raised, 4 medium (50), 5 waiting for medium (50).

---

## 4. Which commands change what

| Command | Changes | Lasts |
|---|---|---|
| `@SET-TERMINAL-TYPE <term> <type>` | CTTYP in memory | until the next warm start or until something clears it |
| `@GET-TERMINAL-TYPE <term>` | nothing (prints CTTYP signed) | - |
| `@SINTRAN-SERVICE-PROGRAM`, `CHANGE-DATAFIELD <term> I Y Y Y` | memory, image and save-area copies | survives warm and cold start |
| `@TERMINAL-MODE` | DFLAG bits | memory |
| `@ENABLE-ESCAPE-FUNCTION` / `@DISABLE-ESCAPE-FUNCTION` | escape on/off | memory |

All from SUPERVISOR 6.4.1-6.4.4. The three `Y` answers to `CHANGE-DATAFIELD` are "memory?",
"image?", "save-area?". In `CHANGE-DATAFIELD` the values are octal; after each `name/` the
program prints the three current values and you type the new one; `.` ends (SUPERVISOR p279).

**The driver can clear CTTYP by itself.** DRIVER line 1864-1865: when a terminal datafield is
taken over and a "reset terminal type" flag is not set, CTTYP is set to 0. Line 2054 does the
same for a datafield set up for a connection. **Exactly when these run (log-out? telnet or TAD
connect?) is NOT VALIDATED** - this is the likely reason a pooled network terminal loses its
type between sessions.

---

## 5. Terminal types near 93 and 103

From MONCALLS pages 638-639 and SUPERVISOR table 18 (page 270):

| Type | Model | CTTYP octal |
|---|---|---|
| 53 | Tandberg TDV-2200/9 ND-NOTIS | 166065 |
| 80 | Tandberg TDV-2200/9 ND-NET | 166120 |
| 83 | Tandberg TDV-2200/9 V2 ND-NOTIS | 166123 |
| 90 | Tandberg TDV-2200/9S ND-NET | 166132 |
| **93** | **Tandberg TDV-2200/9S ND-NOTIS** | **166135** |
| 100 | Tandberg TDV 2200/9S 25 ND-NET | 166144 |
| **103** | **Tandberg TDV 2200/9S 25 NOTIS** | **166147** |
| 113 | Tandberg TDV 1200/1 ND-NOTIS | 166161 |
| 6 | DEC VT100 | (see MONCALLS) |

Type 0 means "not set"; VTM programs then ask the user for a type (SUPERVISOR p270).
Type 103 is the 25-line variant (an extra status line) of type 93.

`DDBTABLES:VTM` on SINTRAN M contains 93 and 103: **measured 2026-12-19** on the emulated M
machine (PED completed both types, section 2). The VTM tables install guide lists 53, 83, 93 and 103 as ND examples
(`Installation/Software/VTM-TERMINAL-TABLES-INSTALL-GUIDE.md` line 31). If a VTM program on the
machine accepts 93 at its "terminal type?" prompt, the table has it.

---

## 6. Setting every terminal to 93 (or 103) at boot

What runs at start (SUPERVISOR 3.2.2-3.2.3): after a warm start SINTRAN runs the *initial
commands* (a 256-character buffer, see them with `@LIST-INITIAL-COMMANDS`); the last of them
is normally `APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1`, which runs the batch file
`(SYSTEM)LOAD-MODE:BATC`. **On Ronny's ND-110 neither the initial commands nor the LOAD-MODE
file has been read** (telnet refused) - check both with `@LIST-INITIAL-COMMANDS` and
`@COPY-FILE TERMINAL:=(SYSTEM)LOAD-MODE:BATC` before editing.

Terminal numbers on the real ND-110 (from the session that set this work): console 1, serial
lines 36-39 and 48-51.

### Choice A - lines in LOAD-MODE (memory copy, set again at every warm start)

Add to `(SYSTEM)LOAD-MODE:BATC`, after the `ENTER SYSTEM ...` line and before the system is
made available. The packed value goes in as a negative decimal number:

```
@SET-TERMINAL-TYPE 1 -5027
@SET-TERMINAL-TYPE 36 -5027
@SET-TERMINAL-TYPE 37 -5027
@SET-TERMINAL-TYPE 38 -5027
@SET-TERMINAL-TYPE 39 -5027
@SET-TERMINAL-TYPE 48 -5027
@SET-TERMINAL-TYPE 49 -5027
@SET-TERMINAL-TYPE 50 -5027
@SET-TERMINAL-TYPE 51 -5027
```

For type 103 use `-5017`. **NOT VALIDATED on the machine:** that `@SET-TERMINAL-TYPE` takes a
negative number from a batch job. A real ND boot file is reported to set type 53 as `-5067` this
way (relayed by the coordinator; the file itself was not read here). Try one line by hand first
and read it back with `@GET-TERMINAL-TYPE`.

If the bare form `@SET-TERMINAL-TYPE 36 93` is used instead, Backspace will not work until the
first VTM program has run (section 1).

### Choice B - permanent in the datafield (survives every start)

Run once as SYSTEM, or save as a mode file (for example `(SYSTEM)TERMINAL-SETUP:MODE`) and run
it with `@MODE`. Modelled on SUPERVISOR appendix H.7 (page 420). Only CTTYP is set here; TSPEED,
DFLAG and ROUSPEC are left as they are, because the right values for each line were not read
from the machine.

```
@CC (SYSTEM)TERMINAL-SETUP:MODE - all terminals TDV 2200/9S NOTIS (type 93)
@SINTRAN-SERVICE-PROGRAM
@CHANGE-DATAFIELD 1 I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 36D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 37D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 38D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 39D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 48D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 49D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 50D I Y Y Y
CTTYP/166135
.
@CHANGE-DATAFIELD 51D I Y Y Y
CTTYP/166135
.
@EXIT
```

For type 103 write `CTTYP/166147`. The `D` after the terminal number makes it decimal; without
it the number is read as octal (SUPERVISOR p279 uses `55D`, `38D`). In the H.7 example the
console is written `1` (the same in both bases). The service program asks "memory? image?
save-area?"; the three `Y` on the command line answer them (SUPERVISOR p277).

Note: if the driver clears CTTYP when a line is taken over (section 4), Choice B gives the type
back at every start but may not survive that clearing; Choice A sets it again at every warm
start. Using both is safe.

### Pooled telnet / TAD terminals (1031, 670, 672, 768 seen in `@WHO`)

These numbers belong to the network (telnet or TAD) pool, not to a serial line. A new session
can land on any of them, and the code that sets up such a session clears CTTYP (DRIVER line
2054, and `MP-P2-TAD.NPL` line 194 copies a type from the connecting side). So a type set at
boot for a pool number is **not expected to last** to the next session (**GUESS, NOT VALIDATED**
- needs a test: set one, log out, connect again, read `@GET-TERMINAL-TYPE`). The practical way
for a network login is to set the type at log-in time, for example in the user's own
log-in mode file, with `@SET-TERMINAL-TYPE,,-5027` (empty first parameter = own terminal).

---

## 7. Open questions

1. Answered on emulated SINTRAN M (2026-12-19): PED on type 93 gives `-5027`, on 103 `-5017`.
2. Where SINTRAN reads CTTYP bit 13 (BS) to choose BS-space-BS over `^` - not in the terminal
   driver source; search the command processor.
3. `@SET-TERMINAL-TYPE ,-5017` typed at the terminal is accepted on M (measured 2026-12-19);
   inside a batch/mode job not yet tried.
4. When exactly do DRIVER lines 1865 and 2054 clear CTTYP (log-out, network connect)?
5. FLAGB bit 0 / 5NOSLICE (manual bit 0, symbol 7) and TYPRING bit 11/13 for 5SPLTDF.
6. The TSPEED example values `260T` / `TSPEED/270` in SUPERVISOR pages 279 and 420.
7. Read VSX-DOC page 292 (image and save-area input part).
8. Read the real `LOAD-MODE:BATC` and initial commands on the ND-110.

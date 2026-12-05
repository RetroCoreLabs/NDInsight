# Graphics libraries on Norsk Data: GKS and GPGS

Two device-independent graphics libraries matter on ND machines:

- **GKS**, the Graphical Kernel System, the international standard ISO 7942. Norsk Data sold
  it as "GKS 2D for ND-500".
- **GPGS-F**, a Dutch-Norwegian FORTRAN library maintained in Trondheim. NOTIS-BG, Norsk
  Data's business graphics program, is built on it.

A program written for either one calls subroutines such as "draw a line". The library turns
the call into the bytes that one particular terminal or plotter understands. Which terminal
is chosen by a number.

**How to read the labels.** Every fact carries one of these:

- **ND** - read in a Norsk Data document in this repository (named in the sources).
- **BIN** - read in a program file from an ND disk image.
- **DISK** - from a search of all ND disk images we hold.
- **WEB** - from a named source on the internet.
- **GUESS** - not checked. Do not build on it.

The web sources were read by research helpers on 2026-12-05. Items they could not open are
listed as such.

---

## Part 1 - GKS

### History

| When | What | Label |
|---|---|---|
| August 1974 | IFIP working group 5.2 asks Richard Guedj to start a graphics standards effort. | WEB (1) |
| May 1976 | The Seillac I workshop in France separates viewing from modelling and proposes a "kernel" system. | WEB (1) |
| 1977, 1979 | The American "Core" proposal is published by the ACM SIGGRAPH planning committee. Core was 3D and had a current pen position; GKS was 2D, smaller and had neither. | WEB (1) |
| September 1978 | The German standards body DIN (Jose Encarnacao) presents GKS to ISO in Bologna. | WEB (1) |
| October 1979 | ISO working group, Budapest: GKS alone is chosen. The Norwegian proposal IDIGS, grown out of GPGS-F, was also on the table. | WEB (1); IDIGS from search summaries only |
| 1980 to 1982 | Review rounds: Tiefenbach (about 300 issues), Melbourne Florida, Abingdon, Steensel. Draft 7.x. | WEB (1) |
| December 1982 | Draft International Standard 7942 completed. | WEB (1) |
| 24 June 1985 | ANSI X3.124-1985 approved. | WEB (2), search summary |
| 15 August 1985 | **ISO 7942** published. | WEB (1) |
| 1987 | CGM, the picture file format, ISO 8632. It was split out of GKS in 1980. | WEB (3) |
| 1988 | Language bindings ISO 8651: part 1 FORTRAN, 2 Pascal, 3 Ada. Part 4 (C) in 1991. | WEB (3) |
| 1988 | GKS-3D, ISO 8805. | WEB (3) |
| 1989 | PHIGS, ISO 9592, the 3D system pushed by ANSI. Not upward compatible with GKS. | WEB (3) |
| 1994 | ISO/IEC 7942-1:1994 ("GKS-94") replaces the 1985 edition. | WEB (4) |

People: F. R. A. Hopgood, D. A. Duce, J. R. Gallop and D. C. Sutcliffe (Rutherford Appleton
Laboratory, UK) edited the drafts and wrote *Introduction to GKS*. P. ten Hagen co-chaired
the editorial board. Enderle, Kansy and Pfaff wrote the German textbook (WEB 1).

### What the standard contains

Source: *Introduction to GKS*, chapters 7, 8, 12 and appendix B (WEB 1).

**Levels.** An output digit and an input letter, nine levels from 0a to 2c.

| Part | Meaning |
|---|---|
| Output 0 | All drawing calls, fixed attribute bundles, one output device at a time |
| Output 1 | Adds settable attributes, several active devices, and segments (stored picture parts) |
| Output 2 | Adds segment storage that does not belong to one device |
| Input a | No input |
| Input b | REQUEST input only (the program waits for the operator) |
| Input c | REQUEST, SAMPLE and EVENT input |

**Workstation.** GKS's word for one device: a display surface plus its input devices. A
program opens one with `GOPWK(WKID, CONID, WKTYPE)`. `WKTYPE` is a number each library
chooses for itself, so the numbers differ between libraries.

**FORTRAN names.**

| Group | Calls |
|---|---|
| Control | `GOPKS` `GCLKS` `GOPWK` `GCLWK` `GACWK` `GDAWK` `GCLRWK` `GUWK` `GESC` |
| Drawing | `GPL` lines, `GPM` markers, `GTX` text, `GFA` filled area, `GCA` cell array, `GGDP` extra shapes |
| Attributes | `GSPLI` `GSPMI` `GSTXI` `GSFAI` (bundle index); `GSLN` `GSLWSC` `GSPLCI` `GSCHH` `GSCHUP` `GSTXFP` `GSFAIS`; `GSCR` colour |
| Coordinates | `GSWN` window, `GSVP` viewport, `GSELNT`, `GSCLIP`; `GSWKWN` `GSWKVP` for the device |
| Segments | `GCRSG` `GCLSG` `GRENSG` `GDSG` `GSSGT` `GSVIS` `GSHLIT` `GSSGP` `GSDTEC`; `GASGWK` `GCSGWK` `GINSG` |
| Input | Six kinds: LOCATOR, STROKE, VALUATOR, CHOICE, PICK, STRING. Request: `GRQLC` `GRQSK` `GRQVL` `GRQCH` `GRQPK` `GRQST`. Event: `GWAIT` `GFLUSH` |
| Metafile | `GWITM` `GGTITM` `GRDITM` `GIITM` |

**Coordinates.** World coordinates (the program's own units) are mapped to normalised device
coordinates (0 to 1), and from there to the device's dots.

### Where to read it

- *Introduction to GKS*, 2nd edition 1986, free in HTML with the full FORTRAN name table:
  <http://www.chilton-computing.org.uk/acd/literature/books/gks/overview.htm>
- Hopgood's history report: <http://www.chilton-computing.org.uk/acd/literature/reports/p003.htm>
- ANSI X3.124-1985 full text is on bitsavers under `pdf/ansi/X3/` (found by search, not opened).
- ISO 7942-1:1994 is sold by ISO only.

### GKS libraries of the time

| Library | Maker | Notes | Label |
|---|---|---|---|
| GKSGRAL | GTS-GRAL, Darmstadt, Germany | FORTRAN. IBM, VAX, Cray, Apollo, Unix. Used at CERN from 1990. | WEB (5) |
| RAL GKS | Rutherford Appleton Laboratory and ICL, UK | Draft 7.4, the text that became ISO. | WEB (6) |
| DEC GKS | Digital | VAX/VMS, level 0b by August 1984. | WEB, search summary |
| NOVA*GKS | Nova Graphics International, USA | Level 2B in 1985, "IBM PC to the Cray". | WEB (7) |
| GK-2000 | Precision Visuals, USA | 1985. | WEB (7) |
| PLOT 10 GKS | Tektronix | Manual September 1985. | WEB, search summary |
| GDDM-GKS | IBM | VM/CMS and MVS. | WEB |
| XGKS | University of Illinois, later Unidata | 1987-88, level 2C, Unix with X11, C and FORTRAN. | WEB |
| NCAR GKS | NCAR, USA | Level 0A, Unix. | WEB |
| GR's GKS | Forschungszentrum Juelich, Germany | Still maintained, MIT licence, has a FORTRAN binding. | WEB (8) |

The same terminal has a different number in each library:

| Device | GKSGRAL | RAL GKS |
|---|---|---|
| Tektronix 4010 | 101 | 201 |
| Tektronix 4014 | 101 | 203 |
| DEC VT240 (ReGIS) | 1020 | 1720 |

Free libraries that could run an old FORTRAN GKS program today: GR's GKS (maintained, no
Tektronix driver), XGKS (fullest level, unmaintained since 2013), NCAR GKS (output only).

### GKS at Norsk Data

| Fact | Label |
|---|---|
| Product **ND 210753, "GKS 2D for ND-500"**. A FORTRAN 77 subroutine library following ISO 7942, level 2B, "will be extended to 2C". Includes segment storage, circles, ellipses and splines. | ND (a) |
| Needs FORTRAN for ND-500 (ND 210190). | ND (a) |
| Drivers: HP 7475 plotter, Tektronix 4014, Tektronix 4105, and ND 103240 (the ND 103200 terminal with graphic option ND 103210). "Other drivers will be available later." | ND (a) |
| Manuals: ND-GKS User Manual ND-65.019.1 EN, ND-GKS Reference Manual ND-65.020.1 EN. Neither is in this repository; no scan found online. | ND (a) |
| Who wrote ND-GKS, and whether it was licensed from someone: **not known**. | - |
| Its file names on disk: not stated. | - |
| The Technovision CAD workstation ND 9752 has "128 Kbyte EPROM GKS firmware" in its graphics controller. That controller is a Sigmex 6145, a British product. | ND (b), (c) |
| A user guide for the CERN program library on the ND-570 at the University of Bergen (1987) mentions GKS and Mini-GKS. | WEB, National Library catalogue; text locked |
| GKS files on our disk images: **none**. No file or user name contains GKS. | DISK |

### A Norwegian-made GKS?

No finished Norwegian GKS library was found.

- One lead: the weekly *Teknisk Ukeblad*, 1983 number 31, page 31, has the fragments "RUNIT
  arbeider i disse dager med en ...", "En GKS-versjon vil etter planen vaere ...", "GPGS-F"
  and "i 1984". So RUNIT in Trondheim planned something with GKS for 1984. The page can only
  be read at the National Library, so the full sentences are not known (WEB, 9).
- Norway's own line was GPGS-F and its proposed successor IDIGS (Ketil Boe, "Proposal of
  Graphics Standard", NORSIGD 1980), which competed with GKS at ISO (WEB, search summaries).
- Nothing was found tying a GKS library to Norsk Regnesentral, SI, NTH or Tandberg Data.
- UNIRAS, a commercial graphics package with "a complete GKS", was site-licensed at the
  University of Trondheim and SINTEF by 1991. The same notice says UNIRAS and GPGS-F
  complement each other (WEB 10).

---

## Part 2 - GPGS and GPGS-F

### History

| When | What | Label |
|---|---|---|
| early 1970s | GPGS, the "General Purpose Graphic System", is designed by the computing centre of Delft University of Technology and the science faculty of the Catholic University of Nijmegen. | WEB (11), first-edition preface |
| 10 January 1974 | The Norwegian user group NORSIGD (Norsk samarbeid innen grafisk databehandling) is founded. | WEB (12) |
| September 1975 | First edition of the GPGS-F guide. The standard FORTRAN version "has been developed by NORSIGD ... at the Computing Centre at the University of Trondheim (RUNIT, now DELAB)". | WEB (11) |
| 1977 | SIGGRAPH paper on GPGS by L. C. Caruthers, J. van den Bos and A. van Dam. | WEB (13) |
| 1979 | RUNIT reports on drivers for the Tektronix 4663 plotter (Morten Zachrisen) and the HP 7221 plotter (Asbjoern Thomassen). | WEB, National Library catalogue |
| 1982 | The version inside NOTIS-BG: "GPGS VERSION 8200". Version numbers are year then month. | ND (d), WEB (11) |
| April 1995 | 8th edition of the GPGS-F User's Guide, version 9503, signed Magnar Granhaug. | WEB (11) |
| 2004 | A driver for SVG is added (number 95). | WEB (12) |

Owner: "SINTEF DELAB / NORSIGD retain all ownership rights" (1995). "GPGS eies av NORSIGD, og
leies ut til foreningens medlemmer" (2004, 2009, 2012) (WEB 11, 12).

GPGS and GKS: the 1995 manual does not contain the word GKS. No source says one was built on
the other.

### Machines

| Machine | Label |
|---|---|
| ND-100 and ND-500/5000 under SINTRAN | WEB (11), appendix D |
| VAX/VMS, Unix | WEB (11) |
| IBM 360/370 and PDP-11 (assembler versions); Univac 1108, PDP-10, a Harris minicomputer (FORTRAN) | WEB (13) |

On an ND machine the output goes to a SINTRAN logical device number or a FORTRAN file, and
the fonts are in the file `(GPGS)GPGS-FONTS-xxx:DATA` (WEB 11).

### The device drivers

A program picks its device with `CALL NITDEV(number)`. Up to four can be open; `SELDEV` picks
the active one. Table from the 8th edition, appendix E (WEB 11).

| No. | Device | No. | Device |
|---|---|---|---|
| 0 | Stored picture segments | 57, 64, 74 | DEC VT125, VT240, VT340 |
| 1 | Dummy | 58 | Tektronix 4112 |
| 3, 8 | Metafile, text and binary | 59 | Tektronix 41xx/42xx colour |
| 4 | HP 7475 plotter | **62** | **Tektronix 4105** |
| 5 | HP 7220 | **63** | **Tandberg TDV 2200 with graphic option** |
| 6 | Raster printers | 65, 66, 69 | Westward terminals |
| 9, 18, 80, 83 | HP 7470, 758x, 7550, 7440 | 67 | Tektronix 4129/4237 |
| 10, 12 | Tektronix 4663, 4662 plotters | 68, 70 | Tandberg Topaz 2400, 2500 |
| 11 | HP 7221 | 71 | Tandberg 1200 |
| 13, 19, 40, 81, 86, 88 | CalComp plotters | 72 | X11 |
| 14 | Kongsberg Kingmatic | **73** | **ND Technostation** |
| 15, 85 | Versatec | **75** | **Norsk Data OWS-55/85** |
| **20** | **Tektronix 4010-4013 "and a lot of compatibles"** | 82 | Canon LBP-8 |
| **21** | **Tektronix 4014-4015** | 87 | Laser printers in Tektronix mode |
| 22 | Tektronix 4114 | 90 | PostScript |
| 33 | Apollo display | **91** | **ND 720/730 laser printers** |
| 35 | CGM picture file | 92 | Graphtec |
| 51 | HP 2648 | 93 | HP-GL/2 |
| 53, 54 | Tektronix 4027, 4025 | 95 | SVG |
| **55** | **Tandberg TDV 2215 (block-graphics characters)** | | |

What the manual says about three of them (WEB 11):

- Driver 20: no options, one text size, line styles and markers drawn by software.
- Driver 62: 10 or 12 bit coordinates, a 7-colour table, filled polygons, 141 patterns.
- Driver 63: circles drawn by the terminal, 9 text sizes, patterns, reading dots back.

The manual does not give the bytes any driver sends.

### The subroutine names

From the 8th edition, appendix G (WEB 11):

| Group | Calls |
|---|---|
| Start and devices | `GPGS` (first call), `NITDEV`, `RLSDEV`, `SELDEV`, `CLRDEV`, `DEVOPT`, `INQDRV`, `UPDAT` |
| Viewing | `WINDW`, `WINDW3`, `VPORT`, `VPORT3`, `CLICTL` |
| Picture segments | `BGNPIC`, `ENDPIC`, `DELPIC`, `VISPIC`, `SAVPIC`, `RESPIC`, `RETAIN`, `INSERT`, `INSLIB` |
| Drawing | `LINE`, `LINER`, `LINE3`, `LINI`, `POLY`, `CIRC`, `CURV`, `ELIP`, `MARKER` |
| Text | `CHARS`, `CHARA`, `CHARI`, `CHARE`, `CHARF`, `CSIZES`, `CFONT` |
| Transformations | `IDEN`, `XLAT`, `ROTA`, `SCAL`, `SHEA`, `TRAN`, `COMP`, `PERS`, `AXON` |
| Input | `REQLOC`, `REQHIT`, `REQVAL`, `REQBUT`, `REQTXC`, with `SMP...` and `GET...` forms |
| Version | `INQGPV` returns the version as year and month |

Both 2D and 3D are supported. Add-on packages: GRAPHISTO (charts) and SURRENDER (3D
surfaces).

### GPGS inside NOTIS-BG

| Fact | Label |
|---|---|
| The NOTIS-BG error texts are "** GPGS ERROR 17" and "** GPGS VERSION 8200". | ND (d) |
| The program file `(NOTIS)BG-PR0-EN-C04:PROG`, the printing and plotting part of NOTIS-BG C04, contains the texts "*** GPGS error number ... in routine ..." and "Driver not implemented or at least not loaded". The other seven C04 program files do not contain "GPGS". | BIN |
| The NOTIS-BG link library `BG-PART5-B03` holds the GPGS entry points (`GPGS`, `NITDEV`, `RLSDEV`, `SELDEV`, `CLRDEV`, `BGNPIC`, `ENDPIC`, `WINDW`, `VPORT`, `LINE` and more). | ND (e) |
| NOTIS-BG's own list of "GPGS-driver numbers": NOTIS terminal 20, Tektronix-4105 62, Epson 206, Philips 306, HP plotter XX04 (XX = logical device number). | ND (d) |
| In the 1995 GPGS manual, 20 is the Tektronix 4010 driver. | WEB (11) |
| So NOTIS-BG sends plain Tektronix 4010 line-drawing codes to the "NOTIS terminal". | GUESS - no capture of NOTIS-BG drawing exists yet |
| 206 and 306 are driver 6 (raster printers) with a printer code in front, and XX04 is driver 4 (HP 7475) with a device number in front. | GUESS |
| Whether the screen parts of NOTIS-BG (the `BG-UI` and `BG-RAST` files) draw through GPGS: not checked. | - |
| A GPGS product from Norsk Data, with a product number: not found. | - |
| GPGS as its own files on our disk images (a user `GPGS`, a font file): **none**. | DISK |

### Other graphics traces on the disk images

Search of 2026-12-05: 1511 image files, of which 367 open as ND file systems with about
45,000 files. The other 1144 are not readable as ND file systems and were not searched.

| What | Where | Note |
|---|---|---|
| `GRAPHIC-TERM-B00:FONT` and `:TEST` | floppy 210523G02, on 9 images | Not opened yet |
| "GRAFS, Norsk versjon, 5-5-81", five floppies | folder `Frode/GRAFS Norsk versjon` of the image archive | What GRAFS is, is not known |
| NOTIS-DRAW B04 with `DRAW-PDRIVER-B04:PROG` | the image `MacDisk.img` | See `../../Installation/Software/ND-211019/README.md` |
| Plot-10 for NORD-10, ND-10012 (48-bit) and ND-10032 (32-bit) | named in `../../Installation/Software/README.md` | No files found |

### People and places to ask

- Magnar Granhaug: GPGS-F maintainer in 1995; at ProxyCom AS, Trondheim, in 2004.
- Ketil Boe: led the Norwegian GPGS-F work.
- Morten Zachrisen, Asbjoern Thomassen, Arnhild Gillebo Taxt: RUNIT, 1979.
- NORSIGD board 2004: Ketil Aamnes, Wolfgang Leister (Norsk Regnesentral), Reidar Rekdal,
  Tor Dokken (SINTEF), Svein Taksdal (NVE).
- Who wrote NOTIS-BG at Norsk Data: not found.

Books at the National Library of Norway that can only be read from a Norwegian internet
address: Ola Nordal, *Verktoey og vitenskap: datahistorien ved NTNU* (2010), pages 171-173;
Bjoern Blomsnes, *Vurdering av en del grafiske datasystemer* (1983), pages 59, 75, 77;
Boe and Moen, *Grafisk databehandling* (Tapir, 1982).

---

## Sources

**Norsk Data documents in this repository**

- (a) [GKS 2D for ND-500 product sheet](../../Installation/Product-Info/ND-210753-A1-EN.md)
- (b) [ND 9752 Technostyle product sheet](../../Installation/Product-Info/ND-9752-A1-EN.md)
- (c) `Reference-Manuals/ServiceManuals/ND-NDSH02-03-EN.md`, chapter 13
- (d) [NOTIS-BG installation, ND-100](../../Installation/Installation-Description/ND-10724-2-EN.md)
  and [ND-500/5000](../../Installation/Installation-Description/ND-210793-3-EN.md)
- (e) [Link library name index](../Workflow/LINK-LIBRARY-NAME-INDEX.md)

**Web**

1. Hopgood, Duce, Gallop, Sutcliffe, *Introduction to GKS*: <http://www.chilton-computing.org.uk/acd/literature/books/gks/overview.htm>
   and <http://www.chilton-computing.org.uk/acd/literature/reports/p003.htm>
2. NIST FIPS 120-1: <https://nvlpubs.nist.gov/nistpubs/Legacy/FIPS/fipspub120-1.pdf>
3. PHIGS primer references: <http://www.chilton-computing.org.uk/acd/literature/books/phigs/p001.htm>
4. <https://en.wikipedia.org/wiki/Graphical_Kernel_System>
5. CERN GKS guide: <http://labmaster.mi.infn.it/wwwasdoc.web.cern.ch/wwwasdoc/gks_html3/node11.html>
6. Starlink SUN/83: <https://starlink.eao.hawaii.edu/docs/sun83.pdf>
7. SIGGRAPH exhibitor archive: <https://history.siggraph.org/?p=185169>, <https://history.siggraph.org/?p=184237>
8. <https://github.com/sciapp/gr/>
9. National Library of Norway, Teknisk Ukeblad 1983 no. 31: <https://api.nb.no/catalog/v1/items/631000031aedea680b3328a90c15954c>
10. RUN-NYTT 1/1991: <https://uninett.datamuseum.no/run-nytt/run-nytt-1991-1.pdf>
11. NORSIGD, *GPGS-F User's Guide*, 8th edition, 1995: <http://www.norsigd.no/GPGS_manual/GPGS_manual.pdf>.
    A copy downloaded 2026-12-05 (347 pages) is kept beside this page:
    [GPGS-F-Users-Guide-8th-edition-1995.pdf](GPGS-F-Users-Guide-8th-edition-1995.pdf).
    The manual states that SINTEF DELAB / NORSIGD retain all ownership rights.
12. NORSIGD Info 1/2004, 1/2009, 1/2012: <http://www.norsigd.no/norsigd_info/nsi-1-04.pdf>,
    <http://www.norsigd.no/norsigd_info/nsi-1-09.pdf>, <https://www.norsigd.no/norsigd_info/nsi-1-12.pdf>
13. SIGGRAPH 77 paper record: <https://history.siggraph.org/?p=103192>

Related: the graphic option of the Tandberg TDV 2200 and the Technovision CAD workstations
are described in the RetroTerm repository, under `docs/spec/TDV2200` and
`docs/spec/Technovision`.

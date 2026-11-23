# IBM Mainframe Links (3270 terminal emulation, HASP, SNA job entry)

This is the hub page for everything in this repository about connecting Norsk Data
machines to IBM mainframes: pretending to be an IBM terminal (3270), and sending batch
jobs to the mainframe and getting the printout back (Remote Job Entry, "RJE").

**Status of this page:** it is an index built from a text search of the repository. Each
entry says what the file is *claimed* to cover, from its title or the matching lines.
Nothing here has been checked against a running system. Nothing in this repository
documents our own 3270 emulation or job-push work yet - see "Not documented yet".

**Start here for the technical answer:** [HOW-SINTRAN-TALKED-TO-IBM.md](HOW-SINTRAN-TALKED-TO-IBM.md) - how the SINTRAN driver and emulators talked to IBM, with a source and a check for every claim.

## Words used on this page

- **3270** - IBM's full-screen terminal. A 3270 emulator makes an ND machine look like one.
- **RJE (Remote Job Entry)** - sending a batch job to a big remote computer and receiving
  its printed output.
- **HASP** - IBM's job-submission protocol used for RJE over a serial line.
- **SNA** - IBM's network design. The "SNA" products below talk to IBM through it.
- **IDT** - NORD Intelligent Data Terminal, ND's name for the family of emulator packages.

## 1. How it works in SINTRAN (manuals)

| File | What it covers |
|---|---|
| [SINTRAN III Communication Guide, chapter 3](../../../Reference-Manuals/ND-60.134.2%20EN%20SINTRAN%20III%20Communication%20Guide.md) | Commands for RJE. Software packages emulating RJE terminals for CDC, Honeywell, IBM, Siemens and Univac. Same chapter family covers the 3270 terminal emulator. |
| [SINTRAN III Documentation Catalogue](../../../Reference-Manuals/ND-40.004.7%20EN%20Documentation%20Catalogue.md) | Lists the IBM-link manuals ND sold. |
| [SINTRAN III - How to order it](../../../Reference-Manuals/ND-30.053.01%20SINTRAN%20III%20-%20How%20to%20order%20it.md) | Which packages could be ordered. |
| [Release Information, versions J to N](../../../SINTRAN/Release-Documentation/) | HASP DMA interface counts and Remote Job Entry queue limits. Example: N version lists HASP DMA 1 and 2 input/output (RWRT25 to RWRT28). |
| [SINTRAN Print: remote and network printing](../../../SINTRAN/Print/06-REMOTE-AND-NETWORK-PRINTING.md) | Section 3: printing to a non-NORD mainframe through an RJE emulator. |

## 2. What ND sold (product sheets and delivery lists)

Product sheets, in [Product-Info](../../Product-Info/README.md):

| Sheet | Product |
|---|---|
| [ND-10016](../../Product-Info/ND-10016-A1-EN.md) | ND IDT 3270 Emulator. Remote job entry terminal emulator for IBM 3270 systems, up to 32 users on one host. |
| [ND-10183](../../Product-Info/ND-10183-B1-EN.md) | HASP-II (ND-100). |
| [ND-210306](../../Product-Info/ND-210306-A1-EN.md), [ND-210953](../../Product-Info/ND-210953-A1-EN.md), [ND-211277](../../Product-Info/ND-211277-A2-EN.md), [ND-211278](../../Product-Info/ND-211278-A2-EN.md), [ND-211279](../../Product-Info/ND-211279-A2-EN.md), [ND-211282](../../Product-Info/ND-211282-A2-EN.md) | Matched the search for 3270 / RJE / HASP. UNVERIFIED which product each one is - open them to confirm before relying on this line. |

Delivery lists and structure sheets, in [Installation-Description](../../Installation-Description/README.md#sna--ibm-mainframe-gateways):

| File | Product |
|---|---|
| [ND-211278-S1-EN](../../Installation-Description/ND-211278-S1-EN.md) | SNA 3270 Emulator II |
| [ND-211279-S1-EN](../../Installation-Description/ND-211279-S1-EN.md) | SNA 3270 Program Access II |
| [ND-211280-S1-EN](../../Installation-Description/ND-211280-S1-EN.md) | SNA RJE Support II |
| [ND-895269-S1-EN](../../Installation-Description/ND-895269-S1-EN.md) | OWS SNA 3270 Emulator II (user guide) |
| [ND-895455-2-EN](../../Installation-Description/ND-895455-2-EN.md) | SNA NOTIS-MEMO Bridge: links IBM MEMO mail to ND NOTIS-ID mail over SNA 3270 |

Software catalogue: [Installation/Software/README.md](../../Software/README.md), section 8
"Terminal Emulators / IDT / RJE" (IBM 3270 Emulator ND-10016, IDT HASP work stations
ND-10028 and ND-10063, HASP-II ND-10183 and ND-10184).

Other host emulators in the same family (not IBM, listed so nobody searches twice):
CDC ([ND-10026](../../Product-Info/ND-10026-A2-EN.md), [ND-10069](../../Product-Info/ND-10069-A1-EN.md)),
Univac ([ND-10029](../../Product-Info/ND-10029-A1-EN.md)),
Siemens ([ND-10178](../../Product-Info/ND-10178-A1-EN.md)).

## 3. The code inside SINTRAN

| File | What it holds |
|---|---|
| [MP-P2-HASP-ETC.NPL](../../../SINTRAN/NPL-SOURCE/NPL/MP-P2-HASP-ETC.NPL) | SINTRAN source for the HASP, IBM and 3271 drivers. It has a dispatch table with entries named IBM1, IBM2, I3271, HASP1 to HASP9 and I3270. Not yet read in full. |
| [NPL-SOURCE README](../../../SINTRAN/NPL-SOURCE/README.md) | Lists the HASP file under the memory and peripheral group. |
| Carved segment 134 `SNA3270` | 113 pages, carved from the L-VSX-500 and M-VSX-500 images: `tools/sintran-segment-carver/versions/L-VSX-500/segments/134-SNA3270.bin` and the same under `M-VSX-500`. Not analysed. |
| [Segment index, L-VSX-500](../../../tools/sintran-segment-carver/versions/L-VSX-500/segments/README.md) | Where segment 134 is listed. |

### What the NPL source shows (read from the matching lines, not the whole files)

The IBM link in the SINTRAN source looks like character-oriented bisync (BSC) and HASP on
a modem or HDLC interface, not SNA. UNVERIFIED: this is a reading of the source comments.

| File | Lines | What is there |
|---|---|---|
| [MP-P2-HASP-ETC.NPL](../../../SINTRAN/NPL-SOURCE/NPL/MP-P2-HASP-ETC.NPL) | 175-212 | IBM 3780/2780 handler (`IBM0`, `IBM1`, `IBM2`): transparent mode, block check characters, 2780 record terminator |
| same | 265-279 | IBM-3270 emulator handler (`I3270`, `I3271`); mode 6 is 3271 text mode |
| same | 342 onward | second copy of the handlers for the HDLC interface; lines 706 and 771 are the "HDLC - BSC/DMA" output (level 12) and input (level 13) drivers |
| same | `HASP0` to `HASP9` | HASP work-station handler |
| [RP-P2-1.NPL](../../../SINTRAN/NPL-SOURCE/NPL/RP-P2-1.NPL) | 596 | timer routines for BSC-DMA/HDLC |
| same | 960-972 | terminate-condition table per host: 4 = IBM-3780/2780, 6 = HASP work station, 11 = IBM-3270 (others: CDC, Univac, MSV2, VIP, Stansaab, UTS-400) |
| [MP-P2-X21-DRIV.NPL](../../../SINTRAN/NPL-SOURCE/NPL/MP-P2-X21-DRIV.NPL) | 458 | mention of the HASP-DMA data field |
| [16-MRES-CDR1.NPL](../../../SINTRAN/NPL-SOURCE-2/NPL/16-MRES-CDR1.NPL) | 43-68 | version J copy of the same dispatch table, for comparing versions |

Other grep hits for 3270 in the NPL are octal addresses (for example `032700`) and IBM
floppy sector formats in `21-BUFFERS.NPL`; neither is about a link. No SDLC was found.

## 4. The emulator program itself (found on the hard-disk images)

A search of the SINTRAN disk images (read-only listing) found one file that the name says
is an emulator:

| What | Value |
|---|---|
| File | `SNA-3270-SW-C032:PROG` |
| SINTRAN user | `UTILITY` (and one copy under `RONNY`) |
| Size | 249,856 bytes, the same on every copy |
| Images holding it | 9 of the 41 images listed: tor-disk, MacDisk, SCSI-K, scsi-k, scsi-1, disk.image, test.IMG, ECC75-TEST, COPYTEST |
| Versions | Eight copies under `UTILITY` are byte-identical. The copy under `RONNY` on COPYTEST.IMG has the same size and different bytes. |

NOT checked: the file has not been opened; whether it is really a 3270 emulator is judged
from its name only. Companion files (`:MODE`, `:SYMB`, `:BRF`) were not looked for on the
other images. Whether the system segment `SNA3270` is on those disks was not checked.
Twelve images failed to open as NDFS ("invalid NDFS master block") and four zip files
were not opened, so more copies may exist. The grep also saw "3270" in
`B-REV-2:MODE` and `DUMP-REENTRANT:MODE` on MacDisk and in some symbol lists; those were
not read.

The floppy archive (WSL `norskdata-software-archive`, 1,140 images, all opened and
searched read-only) holds NO diskette for the IBM products in section 2. Their product
records exist but have no image attached. The diskette labels to hunt for elsewhere, taken
from the delivery lists: `211278A05-XX-01D` to `03D` (SNA 3270 Emulator II),
`211279A00-XX-01D` (SNA 3270 Program Access II), `211677A04-EN-01D` plus one more
(NOTIS-MEMO Bridge). The archive lists the OWS 3270 emulator as ND-230084 and the
NOTIS-MEMO Bridge as ND-211677, not the numbers on our sheets.

Leads from the archive search (strings seen, nothing extracted; paths are inside that archive):

| Image | What was seen |
|---|---|
| `images/a10f64ef515ee50d1875d8831f09be04/DISK23.img.gz` (in "broken/") | text "HASP EMULATOR" and a note that Hasp-DMA / Hasp-IIDMA sometimes gets SYN as input. Looks like source or notes for HASP. Open it first. |
| `images/8e13636b4b058f65b3868efbeec01951/AUX-SINTRAN.img.gz` | kernel source with the HASP and IBM-3270 terminate-condition text and BSC driver code |
| SPRINT and Multi-Machine Operator images (`6920eb39...`, `6c4c5e8b...`, `77b0ce1a...`) | message text naming programs `SNATAD`, `SNA-GW-Supervisor`, `SRJESX`; the programs themselves were not seen |
| `0db455da...`, `1cf2eacd...` | option-list text "SNA Basic Module", "SNA 3270 Emulator", "SNA RJE" |

The "SNA gateway" and "SRJESX" names are useful search words for the gateway module that
the emulator needs.

### DISK23.IMG opened (2026-11-22): a patch disk, not an emulator

`ndtool` refuses it ("Invalid NDFS image"). Read as raw bytes (315,392 bytes): two empty
1 KB blocks, about 94 blocks filled with `0xE5` (a freshly formatted, empty directory
area), then data from block 96 on. The data is a run of SINTRAN patch text for the H
version: `@DMAC` / `@FMAC` command files, `)CLOAD` and `)9ASSM` assembler commands, and
reports headed `SIN-H nnn`. It holds no program and no HASP emulator code of its own.

HASP-related reports on it (text read, not tested):
- **SIN-H 148 B** - "Hasp-DMA/Hasp-IIDMA will sometimes get SYN as input." Symptom: the
  first character of an input record is SYN (octal 062), HASP goes to a format error and
  sends 4 PAD characters, then the IBM side sends NAK (octal 075) on timeout. Cause given:
  the maximum read length returned from a `MAGTP` call was picked up the wrong way; now
  it always reads the maximum word count (`IMAXW`). Fix patches `CALAB-275` and `CALAB-265`.
- **SIN-H 83 B** - "Problems with the HASP DMA communication." Timeout waiting for ACK
  because the answer comes too fast; turning the line around at user level takes too long,
  so it moves into the driver. The same report says a patch in the HASP emulator is also
  needed, named **IDT-48 / IDT-70**, and an operator reminder in the patch file says
  "REMEMBER IDT-48 OR IDT-70 IN THE HASP EMULATOR". The driver patch (`CALAB-61`) reads
  the DMA data field (`DMFLD`), `TYPRING`, `SVXERR` and `IFUNC` and sets the error on the
  output data field.

What this tells us: the HASP emulator is a separate program with its own patch numbers
(IDT-48, IDT-70) that is loaded with the HASP-DMA kernel driver. The emulator itself is
still not found. The image also shows the real wire problem: SYN, NAK and PAD
characters, so the driver does handle bisync framing, as the NPL source suggests.

## Not documented yet

- Any record of our own 3270 emulation, or of a job pushed to an IBM machine. No file in
  this repository says we built or ran one. If that work exists, it is in another
  repository or has not been written down.
- What is inside `SNA-3270-SW-C032:PROG`, and how it relates to the `SNA3270` segment and
  the HASP source. Extraction for Ghidra has not been done; the target folder is undecided.
- Which of the unverified product sheets in section 2 are IBM products.
- Wire-level captures of any IBM link.

When any of these is done, put the write-up in this folder and link it from here.

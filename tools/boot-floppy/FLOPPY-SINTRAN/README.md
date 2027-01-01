# FLOPPY-SINTRAN - a boot floppy with a SINTRAN system and a DMA server

Part of [`../README.md`](../README.md) (original ND diskettes and boot sectors). 

## What it is

A 1261568 byte image of a SINTRAN file system, directory name `FLOPPY-SINTRAN`, 616 pages. Files are dated
1985-08-21 to 1985-08-29. It boots into the floppy monitor (`*` prompt) and holds a SINTRAN system, the
`MINI-LOAD` BPUN file and a start-up mode file that starts XMSG and then the real-time program `DMASRV`.
The BACKUP-SYSTEM version G00 (85.06.26) can be run from it.

## Files in this folder

| Path | What it is |
|---|---|
| `image/FLOPPY-SINTRAN.img` | The original image, md5 `c285a0724dc915c560437e095da188a1`. Do not write to it. |
| `image/FLOPPY-SINTRAN.yaml`, `image/FLOPPY-SINTRAN.log`, `image/ARCHIVE-README.txt` | The catalogue entry, the capture log and the notes of the software archive this image comes from. The notes say: "Bootable SINTRAN directly from floppy", SINTRAN III VSE J revision 5200, generated 21 August 1985, and "Tested boot on ND-110/CX, September 2024": `#1560&` gives "LOAD FROM FLOPPY STARTS ..." and then "BACKUP-SYSTEM / G00  85.06.26" without further commands. |
| `files/` | Every non-empty file extracted from the image with `ndfs -x -v`. The SINTRAN names have a colon (`START-UP:MODE`); the colon is replaced by a dot here (`START-UP.MODE`) because the colon is not allowed in a Windows file name. |
| `README.md` | This file. |

Empty entries in the image that were not copied: `FLOPPY-1:`, `TERMINAL:` (device entries), `SCRATCH01:DATA`
(user SCRATCH, 0 bytes) and `SEGMENT-35:SEGM` (32 pages reserved, 0 bytes in use).

## What the start-up file does

`START-UP:MODE` gives the command START-XMSG twice, then `@RT DMASRV` and `@CONTINUE`. In the saved output of
1985-08-21 the first START-XMSG answers "ERROR: Command timeout - no reaction from XMSG", the second "OK: XMSG
started.", and "NO SUCH FILE NAME" comes after `@CONTINUE`. What that last message belongs to is not known.

## What the DMA server shows of itself

`DMASRV` uses XMSG: its segment file `DMA-SERVER:SEGM` holds the texts "XMSG not running", "XMSG crash", "XMSG out
of XT-blocks", "XMSG out of ports" and "XMSG has no space for name" (from word offset 047005, octal). The word COSMOS is not in
it. The file names the real-time programs `DMASRV`, `DMAFR`, `DMATO` and `DMASL` (word offsets 052710 to 052722) and
has error texts for the routines `SRVSL`, `SRVFR`, `SRVTO` and `SERVER`, among them "RT programs not present",
"Illegal segment name", "Communication dead, will finish operation and stop" and "To old SINTRAN version".

## Hash note

The first copy made on 2026-10-21 was a used one (md5 `6e96c03dd4cfe40f61281ca873f41167`, from an emulator checkout): the emulator had
changed `START-UP:OUT` and the files `SEGMENT-03`, `SEGMENT-05`, `SEGMENT-06`, `SEGMENT-23` and `SYSTEM-SEGMENT`. It was replaced by the original
(md5 `c285a0724dc915c560437e095da188a1`, the same hash as the entry in the software archive and as a copy kept outside the emulator
checkout), and `files/` was extracted again from it. Any text written before this replacement that quotes `START-UP.OUT` or those segment
files is from the used copy.

## Listing the image

```
ndfs -t image/FLOPPY-SINTRAN.img
```

lists 27 entries: 24 files and 2 device entries of user SYSTEM, and `SCRATCH01:DATA` of user SCRATCH.

## Loading into Ghidra

Settings for every file below (from `../../sintran-segment-carver/EXTRACTING-SEGMENTS.md`, section 7): one Ghidra
program per file, format Raw Binary, language ND-100 big-endian 16-bit (word addressed), no byte swapping.
Load the whole file, including the first words. The files have a header (see below) and its layout is not known yet,
so nothing is cut off.

| File in `files/` | Size | Words (octal / hex) | Base address to load at |
|---|---|---|---|
| `DMA-SERVER.SEGM` | 130048 bytes | 0o177000 / 0xFE00 | UNKNOWN. Provisional: word address 0, so that a file offset in words is the Ghidra address. |
| `DMAC-SEGMENT.SEGM` | 36864 bytes | 0o44000 / 0x4800 | UNKNOWN. Provisional: 0. |
| `SYSTEM-SEGMENT.SEGM` | 10240 bytes | 0o12000 / 0x1400 | UNKNOWN. Provisional: 0. |
| `MINI-LOAD.BPUN` | 1492 bytes | 0o1352 / 0x2EA | UNKNOWN. The BPUN format carries its own load addresses; read them from the file, not from here. |

Not for Ghidra: `SEGFIL0.DATA` (input to the segment carver), `START-UP.MODE`, `START-UP.OUT`, `FLOPPY-SINTRAN.GLOB`,
`UE-ERMSG-EN-B02.ERR`, and the `SEGMENT-nn.SEGM` system segments (only needed to look up routines that DMASRV calls).

### Why the base address is not known

- A segment loads at its own logical address (LOGAD), which is word 2 of its 8-word entry in the SINTRAN segment
  table. That table is in the memory of a running system, not in these files. Reading it needs the original image
  booted in the emulator with the debugger (EXTRACTING-SEGMENTS.md, section 5, option A).
- `DMA-SERVER.SEGM` is not a bare code image. MEASURED: its first words are
  `aa01 24b0 0065 444d 4153 4547 2700 362b 0000 0019 00c1 000a 0002 0000 0000 8e2c 0294`, and the name `DMASEG`
  starts at byte 6 (word 3). `DMAC-SEGMENT.SEGM` and `MINI-LOAD.BPUN` start with zero words, and
  `SYSTEM-SEGMENT.SEGM` starts with `f30f 0000 a103`. Where code starts in each file is UNKNOWN.
- Until the base is known, any address Ghidra shows is a file offset in words, nothing more. Do not copy such
  addresses into other documents as SINTRAN addresses. When the real base is found, move the image base in Ghidra
  (Window > Memory Map) and record it here.

### Positions measured in `DMA-SERVER.SEGM` (word offset from the start of the file)

| Text | Word offset (octal / hex) |
|---|---|
| `DMASEG` | 0o3 / 0x3 |
| `DMA-SERVER` | 0o35105 / 0x3A45 |
| `DMA-SERVER` (the error text "L DMA-SERVER : ERROR in DMA-SERVER :") | 0o46527 / 0x4D57 and 0o46543 / 0x4D63 (the first is at an odd byte) |
| `XMSG not running` | 0o47005 / 0x4E05 |
| `DMASRV` | 0o52710 / 0x55C8 |

These are positions in the original image's copy. The strings are plain 8-bit characters in the file bytes.

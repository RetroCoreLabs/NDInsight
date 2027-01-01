# NOTIS-BG, NOTIS-DRAW and TPE test programs: putting them on a disk by hand

Which files each product needs, on which user, with which rights and how many pages, for a machine where no working
installer exists. VERIFIED = read in the files, disk images or manuals. NOT VERIFIED = a guess or a conclusion.

NOTIS-BG C04 for ND-100 starts and draws charts after a copy like this one; see
[ND-210793](ND-210793/README.md). The steps for NOTIS-DRAW, TPE and the ND-500 NOTIS-BG are not run on a machine.

Related: [Software index](README.md), [Installation descriptions](../Installation-Description/README.md).

## 0. The products

| Item | Media | State |
|---|---|---|
| NOTIS-BG version C04 for ND-100 | an installed copy on a hard disk image (disk name PACK-ONE), users NOTIS and SYSTEM | VERIFIED. No install floppy and no install document for C04 are known. |
| NOTIS-BG version C for ND-500/5000, floppies | `10793C02-EN-01D` (disk 1) and `210793C01-EN-02D` (disk 2) | VERIFIED. Install document: [ND-210793-3-EN.md](../Installation-Description/ND-210793-3-EN.md). Disk 1 is named without the leading 2 and has revision C02, disk 2 has revision C01. |
| NOTIS-DRAW version B04 for ND-100 | an installed copy on the same disk, users NOTIS and SYSTEM | VERIFIED. Install document [ND-211019-2-EN.md](../Installation-Description/ND-211019-2-EN.md) exists, but no install floppy (`INST-DRAW-100-B`) is known. |
| TPE test programs (product 210523) | floppies `210523I01-XX-01D` (newest), `210523G02-XX-01D`, and an H00 floppy | VERIFIED. 34 files on I01. Install document [ND-895076-2A-EN.md](../Installation-Description/ND-895076-2A-EN.md), manual [ND-830005.3](../../Reference-Manuals/ND-830005.3%20EN%20Test%20Program%20Description%20for%20ND-100-110.md). |

Rules for every copy below:
- Work on a backup. To write into a disk image from outside, stop the emulator that uses it first.
- Copy byte for byte, with no change of parity. Binaries (`PROG`, `FONT`, `NDPF`, `NDSF`, `VTM`,
  `ERR`, `TEST`, `BPUN`, `DATA`) must never be extracted with the parity switch.
- Keep the empty blocks (holes) of each file. `DRAW-PDRIVER-B04:PROG` has 21 of them.
- After writing, read every file back and compare it with the source.
- Create the user first. Raise quotas first. A new user gets 100 pages by default.

## 1. NOTIS-BG for ND-500/5000

Document 210793C. Needs SINTRAN VS version J or newer, the ND-500
running, XMSG version K02 or newer, users NOTIS (54 pages), DOMAIN-USER (507 pages) and SYSTEM
(288 pages).

What the installer `INST-BG-500-C02:PROG` does (VERIFIED, read from its script):

1. Submits itself as a batch job to batch processor 1 (`APPEND-BATCH 1,...`). If batch processor 1
   is passive, the job waits for ever. `@LIST-BATCH-PROCESS` shows the state, `@BATCH 1` starts it
   (user SYSTEM or RT, manual ND-60.128.5).
2. Looks for a floppy directory whose name starts with `210793C`. Disk 1 is named `10793C02-EN-01D`,
   without the leading 2, and its domain description file also names the disk `210793C02-EN-01D`. Placing the
   domain from the floppy gives `ERROR IN PLACE SEGMENT ... (210793C02-EN-01D:FLOPPY-USER)BG-500-EN-C02PSEG`.
3. Checks that user NOTIS exists, checks free segments with `@SCHEDULE 503B`, `@RT-LOADER`,
   `LIST-FREE-SEGMENTS`, `DUMP-SEG-BIT`.
4. Copies the domain files and runs, in the ND-500 monitor: `DELETE-STANDARD-DOMAIN`,
   `RELEASE-DOMAIN`, `DELETE-DOMAIN`, `COPY-DOMAIN`, then `DEFINE-STANDARD-DOMAIN
   NOTIS-BG-EN-C (DOMAIN-USER)BG-500-EN-C`.

Manual route, in this order:

| Step | Source | Target user | Rights |
|---|---|---|---|
| Create the user | - | NOTIS (54 pages or more) | - |
| Domain files `BG-500-EN-C02:LINK`, `:PSEG`, `:DSEG`, `DESCRIPTION-FILE:DESC` | disk 1 | DOMAIN-USER | `R` for public (installer sets `R,RWACD,RWACD`) |
| `BG-PRINTERS-C01:SYMB` | disk 2 | SYSTEM, only if SYSTEM has none | `R,RWACD,RWACD` |
| `BG-500-FONTS-C01:DATA` | disk 2 | NOTIS | `R,RWACD,RWACD` |
| `BG-EX01..07` examples | disk 2 | an example user | `R,RWACD,RWACD` |
| `DDBTABLES-E-E04:VTM`, `DDB078:VTM`, `VTM-COMPOUND` | disk 2 | SYSTEM | only if the Tektronix 4105 is used |
| `UE-ERMSG-EN-C00:ERR` | disk 1 | SYSTEM | the C version is required by BG-C |

Then in `@ND-500-MONITOR`: `DEFINE-STANDARD-DOMAIN NOTIS-BG-EN-C (DOMAIN-USER)BG-500-EN-C`.
The domain name uses the version letter `C`, the file names say `C02`. Whether SINTRAN accepts that
or needs a rename is NOT VERIFIED.

## 2. NOTIS-BG version C04 for ND-100

The files, as on the installed copy:

| User | File | Bytes | Pages | Rights (public/friend/own) |
|---|---|---|---|---|
| NOTIS | BG-100-DUMP-C:MODE | 2007 | 1 | RWA/RWA/RWACD |
| NOTIS | BG-100-FONTS-C04:DATA | 48640 | 24 | RWACD all |
| NOTIS | BG-RAST-C04:PROG | 235520 | 81 | RWACD all |
| NOTIS | BG-PR0-EN-C04:PROG | 399360 | 118 | RWACD all |
| NOTIS | BG-PR1-EN-C04:PROG | 399360 | 64 | RWACD all |
| NOTIS | BG-PR2-EN-C04:PROG | 397312 | 64 | RWACD all |
| NOTIS | BG-PR3-EN-C04:PROG | 397312 | 34 | RWACD all |
| NOTIS | BG-UI0-EN-C04:PROG | 403456 | 117 | RWACD all |
| NOTIS | BG-UI1-EN-C04:PROG | 411648 | 67 | RWACD all |
| NOTIS | BG-UI2-EN-C04:PROG | 409600 | 69 | RWACD all |
| NOTIS | BG-148-EN-C04:NDPF (help text) | 90112 | 44 | RWACD all |
| NOTIS | BG-EX01, 03, 05-EN-C04:CDBG | 2460 / 2563 / 2254 | 2 each | R/RWACD/RWACD |
| NOTIS | BG-EX02-EN-C04:DABG | 6971 | 4 | R/RWACD/RWACD |
| NOTIS | BG-EX04, 06-EN-C04:DABG | 4923 each | 3 each | R/RWACD/RWACD |
| NOTIS | BG-EX07-EN-C04:PABG | 295 | 1 | R/RWACD/RWACD |
| NOTIS | NOTIS-BG-SW-B02:PROG (old B, Swedish) | 464896 | 157 | RWA/RWACD/RWACD |
| SYSTEM | BG-PRINTERS-C04:SYMB | 961 | 1 | R/RWA/RWACD |
| SYSTEM | BG-ERRORS-A:SYMB (empty, BG creates it itself, copy is optional) | 0 | 1 | R/RWA/RWACD |
| SYSTEM | UE-ERMSG-EN-C09:ERR (BG opens `UE-ERMSG-EN-C`) | 311808 | 153 | R/R/RWACD |

Space (VERIFIED): user NOTIS needs at least 720 pages for the C04 set (877 with
the old B02 file). SYSTEM needs 156 pages.

After copying:
- Run `@MODE (NOTIS)BG-100-DUMP-C:MODE`. It loads 8 reentrant programs (`BGEN0C..2C`, `PREN0C..3C`,
  `BGRASTC`) into free segments. Add the line to the cold-start mode file. Check first that
  there are free segments and space in the segment file.
- Edit `BG-PRINTERS-C04:SYMB`: the device names in it must exist on your machine.
- The files must stay on a user called NOTIS. VERIFIED from strings in the programs: they open
  `(NOTIS)BG-148-EN-C` and `(NOTIS)BG-100-FONTS-C:DATA`.
- Terminal: a NOTIS terminal with the graphic option, 7 bits, even parity, 2 stop bits, XON/XOFF.
- Floating format (32 or 48 bit) of the C04 build is NOT VERIFIED.

## 3. NOTIS-DRAW version B04 for ND-100

Document: ND-211019-2. The installer `INST-DRAW-100-B` and `DRAW-SETUP-B:XCOM` are not on any disk
read for this page, so the installed files are copied by hand.

| User | File | Bytes | Pages | Rights (public/friend/own) |
|---|---|---|---|---|
| NOTIS | DRAW0-B04:PROG | 233472 | 114 | RWACD all |
| NOTIS | DRAW1-B04:PROG | 131072 | 64 | RWACD all |
| NOTIS | DRAW2-B04:PROG | 129024 | 63 | RWACD all |
| NOTIS | DRAW3-B04:PROG | 129024 | 63 | RWACD all |
| NOTIS | DRAW-XX-B04:INIT | 457 | 1 | R/RWA/RWACD |
| NOTIS | DRAW-PRINTER-B04:SYMB | 344 | 1 | R/RWA/RWACD |
| NOTIS | DRAW-FONT-B:FONT | 59392 | 29 | RWACD all |
| NOTIS | DRAW-NDP-EN-B04:NDPF | 94208 | 46 | RWACD all |
| NOTIS | DRAW-DEMO-EN-B04:NDSF | 36864 | 18 | RWACD all |
| NOTIS | DUMP-DRAW-B-100:MODE | 1113 | 1 | RWA/RWA/RWACD |
| SYSTEM | DRAW-PDRIVER-B04:PROG (21 holes) | 188416 | 71 | RWACD all |
| SYSTEM | DDBTABLES-G03:VTM (not needed if a newer one, such as G06, is there: NOT VERIFIED) | 75316 | 37 | R/R/RWACD |
| SYSTEM | UE-ERMSG-EN-D00:ERR (the document names C06, which is not on the disk) | 260096 | 127 | R/R/RWACD |
| SYSTEM | DUMMY (empty peripheral file, device 0, made with `SET-PERIPHERAL-FILE`) | 0 | 0 | RWA/RWA/RWACD |

In the document, not on the disk (VERIFIED): `DRAW-TXT-EN-B04:D100`, `DRAW-SETLNG-1-B:PROG`,
`WP-100-M07-PATCH:MODE`, `UE-ERMSG-EN-C06:ERR`. Whether NOTIS-DRAW runs without
`DRAW-TXT-EN-B04:D100` is NOT VERIFIED.

The mode file calls `DRAW0-B`, `DRAW1-B`, `DRAW2-B`, `DRAW3-B` without the revision number, but the
files are called `DRAW0-B04` and so on. How SINTRAN matches them is NOT VERIFIED.

Quotas: NOTIS needs about 400 pages for DRAW (the BG set above needs 720 more in the same user, so
NOTIS needs about 1150 pages for both) plus the 20 free pages the document asks for. SYSTEM needs
about 235 more pages for DRAW (391 for BG and DRAW together).

## 4. TPE test programs under SINTRAN (own user TPE-TEST)

Source: floppy `210523I01-XX-01D` (34 files). The other two floppies differ only in older
revisions (28 file pairs are byte-identical to G02).

What the manuals say (VERIFIED, quotes from ND-895076-2A and ND-830005.3):
- "The TPE monitor is used for running test programs, either online (using the operating system)
  or stand-alone."
- Load the monitor with `@LOAD-BINARY (<user>:FLOPPY-USER)TPE-MON-100-B01-`, then use
  `TPE>LOAD-PROGRAM <name>`.
- Permanent install: copy the monitor to the disk, `@DUMP-REENTRANT` with start address 0 and
  restart address 20, then start with `@TPE-MON-100`. As an RT program: `@RT TPEMON`.
- Cannot run under SINTRAN: INSTRUCTION-VERIFY, CACHE-100/110, MAGTAPE, PAGING, POWER-FAIL,
  PIOC-ETHER, OCTOBUS. Run partly: DISC-TEMA, HDLC, TERMINAL-ASYNC. COLOUR-TERM runs.
- GRAPHIC-TERM, MEMORY, NET-ONE, SYNC-MODEM, PRINTERS, FLOPPY-STREA: the manual does not say.
  NOT VERIFIED.

To copy: all 34 files of I01 into a new user TPE-TEST, rights `R/R/R` as on the floppy (the
floppy shows `READ/READ/READ`). Quota 600 pages (the files take 518 on the floppy). The 22 main
files (`TPE-MON-100-B01:BPUN`, 21 `:TEST` files, `GRAPHIC-TERM-B00:FONT`) are the useful core, the
`:NEXT` files are for stand-alone programs. `DISK-MM-C03` and `SCSI-TV-C04` are named in the product
list but are on none of the three floppies.

## 5. Not known

- Whether `INST-BG-500-C02` runs to its end on a machine with batch processor 1 started. It was seen to hang; the
  cause (batch processor not started, or the name of disk 1) is not found.
- The 32 or 48 bit format of the C04 BG build.

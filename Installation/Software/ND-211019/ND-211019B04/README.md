# ND-211019B04 — NOTIS-DRAW for ND-100, version B, revision 04

> Status: IN-PROGRESS — files verified byte for byte against an installed pack; the install MODE
> file is new and NOT TESTED   ·   Install source: [PD] + installed pack

| Field | Value |
|-------|-------|
| Part number | `211019B04` |
| Base product | [`ND-211019`](../README.md) |
| Version | B, revision 04 |
| Release date | PD sheet 87.10.02; the installed `DUMP-DRAW-B-100:MODE` says "Generation time 02-AUG-88" |
| CPU target | ND-100 |
| New in B | "Menu navigation with mouse" (ND-211019-2-EN line 140) |

## Distribution media

**The original ND floppies were not found.** The PD sheet says NOTIS-DRAW came on 2 DS/DD
diskettes, `211019B<rev>-<lang>-01` (program) and `-02` (language files), started with
`@(211019B<rev>-<lang>-01:FLOPPY-USER)INST-DRAW-100-B` (ND-211019-2-EN, lines 163-182).
`INST-DRAW-100-B:PROG` and `DRAW-SETUP-B:XCOM` are on none of the 1053 images searched on
2026-12-11 (867 opened, 186 could not be read), and no diskette label carries 211016, 210116,
211017 or 211019.

**Rebuilt floppy (2026-12-11):** `F:\RC\RonnyTest\HDLC2-TDV\NOTIS-FLOPPIES\NOTIS-DRW-B04-RC.img`,
label `NOTIS-DRW-B04-RC` (deliberately not an ND product label), SHA-256
`3f2b6bc1f1cc7024794e8a8069a8df882835a4eb8003f2ca562bcc1fef3775e0`. Made from the earlier copy
`NOTIS-DRW-B04-01D.img` (same folder; label `NOTIS-DRW-B04-01`) with the label changed and
`INSTALL-DRAW:MODE` added; `ndtool --fsck` CLEAN.

| File on the floppy (FLOPPY-USER) | Bytes | Installs to | Access (pub/friend/own) |
|---|---|---|---|
| DRAW-PDRIVER-B04:PROG | 188416 | SYSTEM | RWACD all |
| DRAW0-B04:PROG | 233472 | NOTIS | RWACD all |
| DRAW1-B04:PROG | 131072 | NOTIS | RWACD all |
| DRAW2-B04:PROG | 129024 | NOTIS | RWACD all |
| DRAW3-B04:PROG | 129024 | NOTIS | RWACD all |
| DRAW-XX-B04:INIT | 457 | NOTIS | R/RWA/RWACD |
| DRAW-PRINTER-B04:SYMB | 344 | NOTIS | R/RWA/RWACD |
| DRAW-FONT-B:FONT | 59392 | NOTIS | RWACD all |
| DRAW-NDP-EN-B04:NDPF | 94208 | NOTIS | RWACD all |
| DRAW-DEMO-EN-B04:NDSF | 36864 | NOTIS | RWACD all |
| DUMP-DRAW-B-100:MODE | 1113 | NOTIS | RWA/RWA/RWACD |
| INSTALL-DRAW:MODE | 2665 | (run from the floppy) | — |

All 11 product files are byte for byte the same as on the installed SCSI pack image
`scsi-1.img` (checked 2026-12-11); the access column is what that pack has. The same files
are installed on the D102 test pack `BIGDISK0-K-102.IMG`, also byte for byte the same.

Not on any pack (named by the PD sheet): `DRAW-TXT-EN-B04:D100`, `DRAW-SETLNG-1-B:PROG`,
`WP-100-M07-PATCH:MODE`, `UE-ERMSG-EN-C06:ERR`. NOTIS-DRAW starts and draws without them (below). `(SYSTEM)NOTIS-DRAW-001:BATC` (on scsi-1 only) is a
one-time job left by ND's installer: it sets the printer driver up for printer "HERMES" and
deletes itself.

## Run on a pack where it is already installed — TESTED 2026-12-13

On a copy of the D102 pack `BIGDISK0-K-102.IMG` (SINTRAN K, nd100x, `--fpp=48`), terminal ndtermx:

1. NOTIS-DRAW is on that pack but not loaded after the boot (`@LIST-REENTRANT` does not show it).
   As SYSTEM: `@MODE (NOTIS)DUMP-DRAW-B-100:MODE,,`. It loads without errors; "SEGMENT NAME NOT
   DEFINED" the first time is only the clean-up of segments that are not there. SINTRAN takes
   `DRAW0-B` as `DRAW0-B04`.
2. As NOTIS: `@NOTIS-DRAW-B`. "What is your terminal type?": `93` (Tandberg TDV 2200/9S ND-NOTIS).
   It needs a terminal with the graphics board that answers `ESC " 17 h`.
3. D B (Draw, Box), then a click on two corners. E goes back to the menu. Text: D T, type it,
   RETURN, the HOME key, then a click. Without a mouse: arrow keys and SPACE.

Box, frame, ring, wedge, text and marking an object were tried. Storing and printing were not.

## Installation (rebuilt floppy) — NOT TESTED

1. Log in as SYSTEM. User NOTIS must exist with about 420 free pages; SYSTEM needs about 100
   (installed file sizes; the PD sheet asks for SYSTEM 330 / NOTIS 120 / program user 360 during
   install).
2. Enter the floppy: `@ENTER-DIRECTORY`, directory name `NOTIS-DRW-B04-RC`, device
   `FLOPPY-DISC-<drive>`, unit `<unit>` (PD sheet step 4).
3. `@MODE (NOTIS-DRW-B04-RC:FLOPPY-USER)INSTALL-DRAW:MODE,,` — copies the 11 files (each
   `COPY-FILE` creates its file, so they must not exist yet), sets the access above, then runs
   `@MODE (NOTIS)DUMP-DRAW-B-100:MODE,,` to load NOTIS-DRAW as a reentrant program.
4. For every cold start add `@MODE (NOTIS)DUMP-DRAW-B-100:MODE,,` to `HENT-MODE` (or
   `DUMP-REENTRANT:MODE`) by hand (PD sheet chapter 4).
5. Printer and plotter set-up: PD sheet chapters 6-7.

Open points: the program files are installed under NOTIS (the original asks for a "program
user"); whether these B04 files are the 32-bit (211019) or the 48-bit
(210116) build is NOT VERIFIED (D102 runs FPP48).

---
**Parent:** [../README.md](../README.md) (ND-211019)

# SINTRAN III carving - why, how, and what has been done

**This document is the overview.** It explains why SINTRAN III is being carved, the different kinds
of carving, how each is done, and what has been done for each SINTRAN version and for each separate
program. The details live in the documents it points to.

Written 2026-12-12 from the files in this repository. Counts are file and folder counts taken
that day. Quality statements are quoted from the status documents named next to them, with the
date those documents give.

---

## 1. Why we carve

SINTRAN III (Norsk Data, 1970s-1990s) runs on emulated ND-100 and ND-500 machines (RetroCore,
nd100x, nd500x). We also re-implement its monitor calls in **ndmonlib**, the C library behind
nd100x, nd500x and sintranx. Both need the **real behaviour** of the operating system:

- what each monitor call (MON call) does, with which parameters, and which errors it gives;
- the layout of kernel tables (segment table, device datafields, file system records);
- how the ND-100 and the ND-500 talk to each other (the 5MPM message area and the 3022 bus);
- how a system is installed on a disk and how it boots.

The manuals cover only part of this, and they contain OCR errors. The NPL source we have
(`../../SINTRAN/NPL-SOURCE/` and `../../SINTRAN/NPL-SOURCE-2/`) is **a different revision** from the
running systems. The only exact record of what a given SINTRAN version does is its own machine
code on its own disk. Carving means cutting that code out of a disk image so it can be
disassembled and read.

The rule that follows from this: **match every binary to the symbol table of its OWN version**
(the K05 carve with K05 symbols, L07 with L07, M06 with M06). Never mix revisions.

---

## 2. The kinds of carving

| Kind | What is cut out | Where it comes from | How-to |
|------|-----------------|---------------------|--------|
| **A. Paged system segments** | The swapped parts of the kernel: command processor (`S3CP`/`S3COM`), file system (`S3FS`), RT loader, ND-500 system monitor (`S3SM5`), XMSG, device tables (`*PIT`) and more. One `.bin` per segment. | `(SYSTEM)SEGFIL0:DATA` on the disk image. Segment `n` sits at `MADR*2048` and is `SEGLE*2048` bytes long. Load it at `(LOGAD*1024) & 0xFFFF`. | [EXTRACTING-SEGMENTS.md](EXTRACTING-SEGMENTS.md) |
| **B. Resident code** | The part of the kernel that is always in memory (resident common code, RT-loader area, the level-14 MON entry). | Raw NDFS block ranges of `SINTRAN:DATA` and `MACM-AREA:DATA`. | [EXTRACTING-RESIDENT-CODE.md](EXTRACTING-RESIDENT-CODE.md) |
| **C. Runtime data** | The values in resident data cells. They read as zero on disk and exist only while the system runs. | Read live from a running machine (DAP debugger, `@LOOK-AT`). | [EXTRACTING-RESIDENT-CODE.md](EXTRACTING-RESIDENT-CODE.md) |
| **D. Separate programs** | Individual `:PROG`, `:BRF`, `:PSEG`/`:DSEG` files: subsystems and utilities that are not part of the kernel. | Copied out of the disk image as files (`ndtool`, the ndfs library), then disassembled. | Section 5 below |
| **E. Shipped media** | The distribution floppies and page 0 of installed disks: how a system is generated onto a disk and how it boots. | Floppy images and disk images. | [../boot-floppy/README.md](../boot-floppy/README.md) |

Kinds A and B describe an **installed, running** system. Kind E describes the system **as ND
shipped it**. Where the two disagree, the difference tells us something.

---

## 3. How it is done (paged segments, kind A)

```
disk image --ndtool--> SEGFIL0:DATA --reconcile.py--> segment-facts.json --carve.py--> NNN-NAME.bin --> Ghidra / nd100-dis
```

1. **Find the segments.** The segment table (`S3ISGT`, inside `SEGFIL0:DATA`) and the segment
   names (type-25 records in `(SYSTEM)RTFIL:DATA`) are both on the disk.
   `ndtool --segments` (sibling repository `norskdata-ndfs`) reads them without a running machine,
   since 2026-10-29. Before that, the facts came from a live `@RT-LOADER LIST-SEGMENT` and a
   memory dump of the segment table. Those captures are kept in each version's `inputs/`.
2. **Reconcile.** `reconcile.py` merges the live listing, the segment table and the release
   manual's segment list (section 8.3) into `segment-facts.json`, and reports any disagreement.
3. **Carve.** `carve.py` writes one big-endian `.bin` per segment, with a `meta.json` (load address)
   and a `manifest.json` for the whole set.
4. **Disassemble.** Ghidra reads the big-endian bytes as they are. `nd100-dis` needs them byte-swapped
   first. `make-segment-ref.py` builds the per-segment reference listings. ND-500 segments
   (`S3SM5`, `S3SSM5`) are 32-bit ND-500 code and must not be loaded as ND-100 code.
5. **Analyse and record.** Each finding is tagged verified or inferred, and named against the
   symbol table it came from. It is recorded in the version's `re/` tree, and the status document
   is updated in the same change.

Helper scripts in this folder: `resolve.py`, `segcalls.py`, `thunkmap.py`, `findcallers.py`,
`findchars.py`, `gen_cmdtable.py`, `swap.py`, and `ghidra_scripts/LoadSintranSegments.py`.

Traps already paid for are listed in the `sintran-carving` skill and in
`../../SINTRAN/CARVING-HANDOFF.md`. Two examples:
- **The dispatch model.** The real monitor-call table is `MCTAB` (`005620B`, segment `044-S3IDPIT`).
  `GOTAB` is only the level-14 fast-path table, and for 224 of 256 calls it points at the same
  routine (`MFELL`). It was corrected on 2026-07-13.
- **The disassembler.** `nd100-dis` dropped the offset on `LDATX`-type instructions. It was fixed on
  2026-07-31, and the listings were then regenerated or patched.

---

## 3a. Symbol files - use them to name addresses

Every carved version has the symbol tables of its own SINTRAN build. They turn an octal address into
a name (`NAME=octal`, one per line), so a disassembly can be read instead of guessed.
They are in `../../SINTRAN/NPL-SOURCE/SYMBOLS/`, one folder per version. What each file holds is
described in `../../SINTRAN/NPL-SOURCE/README.md`.

| Folder | Use with | Files |
|--------|----------|-------|
| `SYMBOLS/J/` | the J source (`NPL-SOURCE-2/`) | FILSYS, LIBRARY-MARKS, RTLO, SYMBOL-1, SYMBOL-2 |
| `SYMBOLS/K03/` | an older K pack (1988) - **not** the carve | as J, plus N500-SYMBOLS |
| `SYMBOLS/K05/` | the K05 carve | as K03; SYMBOL-2-LIST, LIBRARY-MARKS and N500-SYMBOLS differ |
| `SYMBOLS/L07/` | the L07 carve | as K03, plus XMSG-SYMBOL-LIST and `l07-kallsyms.txt` (the same names in hex) |
| `SYMBOLS/M06/` | the M06 carve | as L07 without kallsyms, plus N5000-SYMBOLS |

Which file names which segment (from [EXTRACTING-SEGMENTS.md](EXTRACTING-SEGMENTS.md)):
file system `S3FS` -> FILSYS-SYMBOLS; kernel and command processor -> SYMBOL-1-LIST (SYMBOL-2-LIST
for device tables and constants); XMSG -> XMSG-SYMBOL-LIST; ND-500 -> N500-SYMBOLS;
RT loader -> RTLO-SYMBOLS. Load SYMBOL-1-LIST into every segment, so that calls into resident code resolve.

Other symbol files:
- `versions/L-VSX-500/re/segments-ref/<SEG>/<SEG>.symbols.txt` - the names that fall inside each
  L07 segment, already picked out.
- `../../SINTRAN/ND500/swapper/N500-SYMBOLS.SYMB` - ND-500 resident symbols (5MPM offsets).
- `../../SINTRAN/XMSG/nd-files/` - XMSG L03 symbol files, plus `XMSG-VALUES-M.SYMB` for M.
- `../../SINTRAN/NPL-SOURCE/s3vs-4.symb` and `../../SINTRAN/NPL-SOURCE-2/S3VS-6.SYMB`, `BOUT-6.SYMB` -
  from the NPL source sets, not from a carved build.

**Rules.** Use only a version's own folder; an address from one version's table is wrong in another
(for example `ENDOP` is `147715` in L07 and `147677` in M06). Say which file every name came from.
**Note on K (settled 2026-12-12):** the carved K disk carries its own symbol files, dated 1998-07-06. They are
now `SYMBOLS/K05/`, and `SYMBOLS/K05/README.md` shows how it was proved that they belong to the carve. `SYMBOLS/K03/`
is the older 1988 K pack. Its SYMBOL-2-LIST and N500-SYMBOLS give other addresses, so do not use it on K05 bytes.

---

## 3b. Interrupt levels and page tables

What runs on each level, which page table each level uses, and where the scheduler, paging and the
file system are: [LEVELS-AND-PAGE-TABLES.md](LEVELS-AND-PAGE-TABLES.md), with pictures. It was read from
the carved `PCCS` table in K05, L07 and M06.

---

## 4. What has been done per SINTRAN version

| Version | Disk carved | Symbols | Source | Release notes | Analysis |
|---------|-------------|---------|--------|---------------|----------|
| **J** (1985) | No | `SYMBOLS/J/` | Yes - `NPL-SOURCE-2/` is a version J SI-GEN run from 8 October 1985 | Yes | Source-level only |
| **K05** | Yes - 35 segments + resident code. Names come from the machine's own `LIST-SEGMENT`. | `SYMBOLS/K05/` | No | Yes | No `re/` tree. Used for single questions (SCSI mount, disc support, spooling, COSMOS). |
| **L07** | Yes - 79 segments + resident code + disassembly | `SYMBOLS/L07/` (+ XMSG, kallsyms) | `NPL-SOURCE/` is the closest, but a different revision | Yes; section 8.3 parsed into `section83-from-manual.json` | **The reference version** - see below |
| **M06** | Yes - 76 segments + resident code. Names are borrowed from L07 by segment number. | `SYMBOLS/M06/` (+ N5000) | No | Yes | No `re/` tree. Used for single questions (CPU number on disk, spooling, remote login, disc support). |
| **N** (1993) | No | No | No | Yes | None |

Per-version detail: [versions/README.md](versions/README.md), [K](versions/K-VSX-500/README.md),
[L](versions/L-VSX-500/README.md), [M](versions/M-VSX-500/README.md).
Release notes and the cross-version summary: `../../SINTRAN/Release-Documentation/`
(`SINTRAN-III-Release-History.md` covers J to N, with new and changed MON calls and commands per version).

### L07 in more detail

| Area | Where | Size |
|------|-------|------|
| MON calls | `versions/L-VSX-500/re/mon-analysis/`, index `re/MON-CALL-INDEX.md` | 156 call folders |
| Per-segment references | `re/segments-ref/` | 70 segment folders |
| ND-100 to ND-500 interface | `re/mon-analysis/60B-N500M/` (47 subfunctions) and `re/ND500-SYSTEM-MONITOR/` | Done end to end, 2026-07-15 |
| Command processor | `re/command-processor/` (parser, LIST-RT, MODE/BATCH, reentrant start) | 36 files |
| Kernel routines | `re/kernel-carving/` (directory entry, SCSI driver, ...) | 50 files |
| DOMINO / nucleus I/O | `re/domino-nucleus-io/` | 32 files |
| MON emulation notes | `re/mon-emulation/` | 11 files |
| Password / login | `re/PASSWORD-ALGORITHM.md` | |

**How good the MON-call folders are.** This is taken from `../../SINTRAN/CARVING-HANDOFF.md`
section 1.1, whose status is dated 2026-07-15:
- 1 folder fully rebuilt on the corrected dispatch model (317B);
- 87 folders where the handler address is byte-verified, but the text still describes the old,
  wrong dispatch model;
- 34 folders where the handler was wrong (each carries a correction banner);
- 94 calls implemented in L07 that have never been analysed.

The same document's segment-coverage section (1.2) says only 4 segments were disassembled. That
section predates the 70 `segments-ref/` folders made on 2026-07-31, so it is out of date.

---

### Which version to analyse: L07

**Continue all analysis in L07 (`versions/L-VSX-500/`).** It already has by far the most work:
79 segments, 156 MON-call folders, 70 segment references, the ND-500 interface, and the command
processor, kernel and I/O trees. K05 and M06 have carved bytes only. Starting a question in
another version means redoing work that L07 already has.

- **A question about how SINTRAN works:** answer it from L07, and add the result to L07's `re/` tree.
- **A question about how versions differ** (what K lacks, or what M added): only then open K05
  or M06. Compare against the matching L07 segment, and write down the difference with the release
  notes entry it matches.
- **Use each version's own symbols:** K05 with `SYMBOLS/K05/`, L07 with `SYMBOLS/L07/`,
  M06 with `SYMBOLS/M06/`. Never use L07 names on K or M bytes without checking them.

## 5. Separate programs carved (kind D)

| Program | Version | Where | What was done |
|---------|---------|-------|---------------|
| ND-500 loader/debug monitor (`MON-DEBUG:PROG`) | J04 | `../../SINTRAN/ND500/nd-500-mon/` | Command dispatch table, DESCRIPTION-FILE field offsets, domain load, every MON 60B caller |
| ND-500 swapper | K01 | `../../SINTRAN/ND500/swapper/` | Full disassembly and handlers. One known defect in the listing: the `LOOPI` instruction length. |
| ND-500 linkage loader (NLL) | H02 | `../../SINTRAN/ND500/nll-re/` | `:LINK` format decoded |
| CPU-STAT | - | `../../SINTRAN/ND500-APPS/CPU-STAT/` | Source recovered from disassembly; user guide |
| XMSG kernel, XMSG-IN, FIDO; COSMOS CONNECT-TO, FA server | L03, E02, E04 | `../../SINTRAN/XMSG/DOC/COSMOS-RE/carve/` | Binaries carved for protocol work |
| Ethernet supervisor ENNS0 | B01 | `../../SINTRAN/XMSG/DOC/COSMOS-RE/ENNS0-Startup-RE-2026-07-23/` | Annotated disassembly: why it never registered `*XM-ENNS0` (folder has fix notes) |
| MACM-1718K (standalone CPU-microcode loader, per the K segment catalog) | K | `versions/L-VSX-500/re/MACM-1718K-loaded-image.bin` | Loaded image kept |
| SNA-3270 emulator (`SNA-3270-SW-C032:PROG`) | C032 | `../../Installation/Communication/IBM-Mainframe/Reverse-Engineering/` | Copied out only - not yet opened |

---

## 6. What carving has given the emulators

- **ndmonlib** uses the L07 carve as one of its sources of truth for MON-call contracts, together
  with the manual YAMLs (`../../Developer/MON/calls/`) and measurements on a real system.
- **The ND-500 emulation** needs the 5MPM handshake and the control-store gate. Both were worked out
  in the ND-500 interface carve (`CARVING-HANDOFF.md` section 1.3a). How far RetroCore uses them
  today has not been checked for this document.
- **Disk images and booting**: disc support per version, boot-sector layout, and the CPU number on
  disk (`../boot-floppy/`, `../../SINTRAN/OS/28-CPU-NUMBER-AND-TYPE-ON-DISK.md`).

---

## 7. What is not done

1. **No cross-version comparison.** K05, L07 and M06 are carved, but nobody has compared the same
   segment across them. The release notes list what changed between versions, and none of that has
   been checked against the bytes.
2. **M06 has no names of its own.** Its own `LIST-SEGMENT` listing has not been captured.
3. **The MON-call folders need finishing.** Rewrite the dispatch sections of the 87 folders, and
   analyse the 94 calls that have no folder (numbers from 2026-07-15).
4. **The ND-500 MON 5xxB dispatch link is not proven** from bytes. The handler bodies are proven;
   which MON number reaches which handler is not (`CARVING-HANDOFF.md` section 1.3).
5. **The status document is behind.** Section 1.2 of `CARVING-HANDOFF.md` predates the 70 segment references.
6. **J and N are not carved.**

**Status documents of record:** `../../SINTRAN/CARVING-HANDOFF.md` (ND-100) and
`../../SINTRAN/ND500/ND500-STATUS-AND-INDEX.md` (ND-500).

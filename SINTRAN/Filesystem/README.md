# The SINTRAN III file system: how a directory is laid out, and where the code is

What is on a SINTRAN disc (the directory label, the object file, the user file and the bit file), a map of the routines in the
file-system segment `006-S3FS`, and links to the pages with the details.

Each claim has a grade: **VERIFIED** (read in real disc bytes, ND manuals, or the SINTRAN L `006-S3FS`
bytes), **INFERRED** (from a secondary source, not proven in bytes), or
**OPEN** (not known). The NPL source is another revision than
SINTRAN L, so it is used for how things work, never for offsets or addresses.

---

## 1. Overview

The SINTRAN III filesystem (NDFS) stores, on every *directory device* (a disk or
disk partition), four on-disk structures plus the raw boot code:

1. **The master block / directory "label"** - the structured data that follows the
   raw boot code on page 0: directory name, status/flags, and pointers to the
   page bitmap (bit file), the object file, and the user file.
2. **The object file** - an array of 64-byte **object entries**, one per file
   version (name, owner, page list / file pointer, access rights, dates, flags).
3. **The user file** - an array of 64-byte **user entries** (accounts: name,
   password, quota, friends).
4. **The bit file** - the allocation **bitmap**, one bit per page (0 = free,
   1 = used).

### Page-0 and directory layout (VERIFIED against real disk `SMD0.IMG`)

```mermaid
flowchart TB
    subgraph P0["Page 0 (2048 bytes / 1KW)"]
        BOOT["Bytes 0-1999<br/>Raw boot code + FLOMON/BPUN"]
        EXT["Bytes 2000-2015 (word 1750B)<br/>Extended info: checksum,<br/>flag word, last-system-no,<br/>pages-available"]
        MB["Bytes 2016-2047 (word 1760B)<br/>Master block / directory label"]
    end
    MB -->|object_file_ptr| OF["Object file<br/>(array of 64-byte object entries)"]
    MB -->|user_file_ptr| UF["User file<br/>(array of 64-byte user entries)"]
    MB -->|bit_file_ptr| BF["Bit file<br/>(1 bit per page, 0=free 1=used)"]

    classDef blue fill:#E3F2FD,stroke:#0D47A1,color:#0D47A1;
    classDef teal fill:#E0F7FA,stroke:#00838F,color:#00838F;
    classDef green fill:#E8F5E9,stroke:#2E7D32,color:#2E7D32;
    classDef purple fill:#F3E5F5,stroke:#7B1FA2,color:#7B1FA2;
    classDef orange fill:#FFF3E0,stroke:#E65100,color:#E65100;
    class BOOT blue
    class EXT teal
    class MB orange
    class OF green
    class UF purple
    class BF teal
```

---

## 3. Sources

| Source | Type | What it provides | Exact anchors |
|--------|------|------------------|---------------|
| `006-S3FS` segment | carved SINTRAN L bytes (ground truth for CODE) | The whole filesystem segment disassembled and byte-identity-checked. Load base **26000B**, 54272 words. | `.../L-VSX-500/re/segments-ref/006-S3FS/006-S3FS.asm`, `.hex`, `.symbols.txt` (FILSYS-SYMBOLS). CRDIR=**136741B**; see §5 code map. |
| `SMD0.IMG` | real SINTRAN L system disc | Volume **PACK-ONE**, 38400 pages, 188 files, 10 users. Boot format = raw **binary SMD/ECC bootstrap** (page 0 word 0 = `PIOF` 150405B, then `IOX` to device window 1540-1547B); see [`on-disk-format/boot-sector.md`](on-disk-format/boot-sector.md). | 78643200 bytes, not in this repository. Master block at byte **2016** of page 0; extended info at **2000**. |
| `250305L07-XX-01D.IMG` | real SINTRAN L floppy image | A small (1.2 MB) L-revision directory device. | Not in this repository. |
| **NDFS C library** | separate implementation of the format | Reads and writes every on-disk structure; `image_creator.c` shows the layout of a new device. | repository `norskdata-ndfs`, `ndfs-c/include/ndfs/{master_block,object_entry,user_entry,bit_file,block_pointer}.h` and `src/*.c`. |
| `ndtool` | NDFS inspector built on the library above, so it does not prove the library | `-i` info, `-t`/`-u` listings, `--stat -v` per-file object-entry dump + block list, `--fsck`, raw dumps. | repository `norskdata-ndfs` |
| ND-60.128.5 Reference Manual | official docs (behaviour, field semantics) | Commands `CREATE-DIRECTORY`, `DUMP-OBJECT-ENTRY`, `DUMP-USER-ENTRY`, `DUMP-PAGE`, `CHANGE-OBJECT-ENTRY`, `CHANGE-USER-ENTRY`, `CHANGE-BIT-FILE`, allocation/quota commands. | `Reference-Manuals/ND-60.128.5 EN SINTRAN III Reference Manual.md` lines: CREATE-DIRECTORY 2068, DUMP-OBJECT-ENTRY 4348, DUMP-USER-ENTRY 4515. |
| ND-860228-2 Monitor Calls, Appendix C | official docs (field tables) | The bytes of the directory entry, the user entry and the object entry. | `Reference-Manuals/ND-860228-2-EN SINTRAN III Monitor Calls.md` line 28839. |
| ND-60.112.01 Appendix A - Data Fields | official docs (datafield layouts) | Disk/DF datafields, file-system semaphore, FLAGB bits. | `Reference-Manuals/ND-60.112.01 SINTRAN III System documentation Appendix A - Data Fields.md`. |
| SINTRAN-STRUCTURES.md | prior analysis | Bitmap area note (`5BITM=000010B`), status bits, core map, disk datafields (SMD/Winchester/SCSI/floppy). | `SINTRAN/SINTRAN Structures/SINTRAN-STRUCTURES.md` (Bitmap Area line 290). |
| Monitor-call folders | the file-system workers, read in the bytes | One folder per call. | `.../re/mon-analysis/` - `41B-ReadObjectEntry` (ROBJE), `244B-GetDirEntry` (GDIEN), `221B-CreateFile` (CRFIL), `50B-OpenFile`, `43B-CloseFile`, `270B/271B` disk-page, `54B-DeleteFile`, `274B-GetFileIndexes`, etc. |
| NPL disk source | behaviour cross-check (DIFFERENT revision - not truth) | Disk-driver / page-fault behaviour. | `SINTRAN/NPL-SOURCE/NPL/*DISK*.NPL`. |

---

## 4. The structures in short

### 4.1 Master block / directory label - **VERIFIED** from real `SMD0.IMG` bytes

The master block is a **32-byte** structure at byte offset **2016** of page 0
(word 1760B), preceded by a **16-byte** extended-info block at offset **2000**
(word 1750B). Raw bytes from `SMD0.IMG` page 0, offsets 0x7D0-0x7FF:

```
000007d0: 10b7 0000 0000 0000 8000 0066 0000 9051   <- extended info (2000)
000007e0: 5041 434b 2d4f 4e45 2700 0000 0000 0000   <- "PACK-ONE'" name (2016)
000007f0: 4000 48fc 4000 48fe 0000 4824 0000 2ca4   <- 3 block ptrs + unreserved
```

Master block field layout (offsets relative to 2016), all multi-byte values
**big-endian** - **VERIFIED**:

| Rel. offset | Field | Bytes on real disk | Decoded |
|-------------|-------|--------------------|---------|
| 0x00 (0-15) | Directory name (16 chars, terminated `0x27` `'`) | `50 41 43 4B 2D 4F 4E 45 27 ...` | `PACK-ONE` (matches `ndtool` volume) |
| 0x10 (16) | `object_file_ptr` (4-byte block pointer) | `40 00 48 FC` | type=**01 INDEXED**, block **44374B** (18684) |
| 0x14 (20) | `user_file_ptr` (4-byte block pointer) | `40 00 48 FE` | type=**01 INDEXED**, block **44376B** (18686) |
| 0x18 (24) | `bit_file_ptr` (4-byte block pointer) | `00 00 48 24` | type=**00 CONTIGUOUS**, block **44044B** (18468) |
| 0x1C (28) | `unreserved_pages` (4-byte) | `00 00 2C A4` | **26244B** (11428) |

**Block pointer encoding - VERIFIED:** a 4-byte big-endian value; **top 2 bits =
type** (0 contiguous, 1 indexed, 2 sub-indexed, 3 reserved), **bottom 30 bits =
block/page ID**.

Extended-info block (offset 2000), big-endian - **VERIFIED** layout, values from
`SMD0.IMG`:

| Rel. offset | Field | Real value |
|-------------|-------|-----------|
| 0x00 | checksum | `10B7` |
| 0x02/0x04/0x06 | reserved 1/2/3 | `0000` each |
| 0x08 | flag word | `8000` |
| 0x0A | last-system-number | `0066` (102) |
| 0x0C | pages-available (4-byte) | `110121B` (36945) |

Checksum algorithm - **VERIFIED (kernel)**: a **16-bit ADDITIVE SUM** of the extended
words. See [`on-disk-format/extended-info-block.md`](on-disk-format/extended-info-block.md)
section 2, which carries it out of the writer `WXDIR` = 37702B and the validator
`CHDSI` = 37763B in `006-S3FS`. Both use the identical summation.

An XOR of the words gives the right value for PACK-ONE by chance, and a wrong one for other discs.

### 4.2 Object entry (file metadata)

64-byte record in the object file, big-endian. All fields with their proof: [`on-disk-format/object-entry.md`](on-disk-format/object-entry.md).

| Offset | Field | Notes |
|--------|-------|-------|
| 0 | flags and terminal number (bit7 `0x80` = in use) | |
| 2-17 | object name (16 bytes, `0x27`-terminated) | |
| 18-21 | file type text (4 bytes, `0x27`-terminated) | e.g. `DATA`,`PROG`,`SYMB` |
| 22 / 24 | next-version / prev-version (versioning chain) | |
| 26 | access bits: 3 × 5-bit tiers OWN(0-4)/FRIEND(5-9)/PUBLIC(10-14); bits R/W/A/C/D | default `0x03FF` |
| 28 | file-type flags `L M A C I S P T` (library/magtape/allocated/contiguous/indexed/spooling/peripheral/terminal) | bits 15-12 object block number, bit 8 temporary |
| 30 | device number | |
| 32 / 33 | last reserving user: main directory index / user index | not a file-type code |
| 34 / 35 | object index of this entry: user index (owner) / index in the object block | |
| 36 / 38 | current-open-count / total-open-count | |
| 40 / 44 / 48 | date created / last-read / last-write (ND timestamps) | |
| 52-55 | pages in file (32-bit) | |
| 56-59 | bytes-in-file minus 1 (32-bit; actual = stored + 1) | |
| 60-63 | file pointer (block pointer: contiguous start, or indexed index-block) | |

### 4.3 User entry (account)

64-byte record in the user file, big-endian. All fields with their proof: [`on-disk-format/user-entry.md`](on-disk-format/user-entry.md).

| Offset | Field |
|--------|-------|
| 0 | flag (`0x81` = valid user) |
| 1 | enter count |
| 2-17 | user name (16 bytes, `0x27`-terminated) |
| 18-19 | password (16-bit) |
| 20-23 / 24-27 | date created / last date entered (ND time) |
| 28-31 / 32-35 | pages reserved (quota) / pages used |
| 36 / 37 | directory index / user index |
| 40-41 | default file access (16-bit) |
| 48-63 | friends: 8 × 2-byte entries |

Bytes 38-39 and 42-46 are not known (42-43 and 44-45 both hold the user index). Byte 47 holds the object-block counts
`mxobl/acobl`.

### 4.4 Page bitmap (bit file)

- One **bit per page**, **0 = free, 1 = used**. **VERIFIED.**
- **Blocks 0-6 are reserved** (system); first allocatable block = **7**
  (`NDFS_FIRST_ALLOC_BLOCK` in the NDFS library).
- SINTRAN searches for free pages **downward**, from the high end of the disc towards block 7; see
  [`code-logic/allocation.md`](code-logic/allocation.md) section 4. The NDFS library searches upward.
- `SINTRAN-STRUCTURES.md` has a bitmap area constant
  `5BITM=000010B` - what it has to do with the on-disk bit file is **OPEN**.

### 4.5 Directory entry returned by MON 244 - **VERIFIED** size

The **directory entry** in memory, which MON 244 returns, is 21 words (**42 bytes**). Bytes 10-41 are a copy of the 32-byte master block on disc;
bytes 0-9 are flags, unit and device numbers and the directory lock (ND-860228-2 Appendix C).

---

## 5. `006-S3FS` filesystem code map

Segment load base **26000B**. Byte offset of octal address `A` in the `.hex`:
`(A - 26000B)_octal_as_decimal * 2`. All addresses octal. One-line roles are from
the FILSYS symbol names and the monitor-call workers.

### Master block / directory

| Addr | Sym | Role (one line) |
|------|-----|-----------------|
| 30225B | `GDIRA` | Get directory address (base of a directory's in-core datafield) |
| 30235B | `GNAMA` | Get name address |
| 47402B | `GDIRI` | Get directory index |
| 47653B | `GMAIN` | Get main directory |
| 47716B | `WDIRE` | Write directory (entry/label) |
| 107106B / 107111B | `WDIEN` / `GDIEN` | Write / get directory entry (GDIEN = MON 244) |
| 107401B / 107403B | `RESDI` / `RELDI` | Reserve / release directory |
| **136741B** | **`CRDIR`** | **Create directory** - lays down label + bit/object/user files |

The symbols below look like directory datafield accessors, but are NOT code: the
words at 43263B decode as ASCII text ("SA" then "DEVICE NAME: '" from 43263B-43272B), so these are message strings
in the FILSYS segment:
`DDEVN DLOGU DFRFL DUSEN DSPAC DNUSE DPASS DACCE DFNAM DPAGE DNFIL DDVNU DOBJI DBLSZ DBYTP DOUTF ...`

### Object entry

| Addr | Sym | Role |
|------|-----|------|
| 55563B / 55566B / 55750B | `FOBJB` / `ROBJE` / `WOBJE` | Find / read (MON 41) / write object block |
| 56307B / 56326B | `ROBJB` / `GOBJI` | Read object block / get object index |
| 61502B | `COBJE` | Change object entry |
| 63726B / 64146B | `CROBJ` / `DLOBJ` | Create / delete object |
| 104035B / 104037B / 104410B | `MROBJ` / `DROBJ` / `DWOBJ` | MON read / direct read / direct write object entry |

### User entry

| Addr | Sym | Role |
|------|-----|------|
| 53174B / 53243B | `TUSEN` / `FUSEB` | Test / find user block |
| 53246B / 53410B | `RUSER` / `WUSER` | Read / write user entry |
| 53721B | `RUSEB` | Read user block |
| 55111B | `GUSEN` | Get user entry |
| 55206B | `CUSED` | Change used (pages) |
| 62206B / 62314B | `CHNUS` / `INSUS` | Change / insert user |
| 105010B | `MRUSE` | MON read user entry |

### Page bitmap / allocation primitives

| Addr | Sym | Role |
|------|-----|------|
| 50627B | `ALPAG` | Allocate page (mark used in bit file) |
| 50632B / 50635B | `XRLPA` / `RLPAG` | Release page |
| 51025B | `TPAGF` | Test page free |
| 51120B | `RSPAG` | Reserve/set page |
| 51353B / 51355B | `TESTB` / `TESTP` | Test bit / test page |
| 76205B | `GPAGE` | Get (allocate) a page - core bitmap primitive |
| 101707B / 101711B | `RPAGE` / `WPAGE` | Read / write a bit-file page |
| 60147B / 60151B | `DLSPA` / `DLPAG` | Release / delete page(s) |
| 74510B | `DFPAG` | Deallocate/free page |

### File index blocks (indexed files)

| Addr | Sym | Role |
|------|-----|------|
| 51451B / 51453B | `GP5IX` / `RINDX` | Get index / read index block |
| 52066B | `FINDX` | Find index (walk index block for a file page) |
| 52163B | `PRKEY` | Process key |
| 52501B | `WINDX` | Write index block |

### File create / open / close / delete / rename / expand

| Addr | Sym | Role |
|------|-----|------|
| 64410B / 64670B | `CRNEW` / `GCFIL` | Create new / get-create file |
| 65144B | `FFILE` | Find file |
| 67432B / 67612B | `FOPEN` / `FCLOS` | File open / close |
| 103026B / 103034B / 103037B | `DOPEN` / `OPFIL` / `OLDOP` | Direct-open / open-file / open-old |
| 103350B / 103355B | `BCLOS` / `CLOFI` | Backup-close / close file |
| 105555B | `EXPFI` | Expand file |
| 105560B / 105562B | `CRALN` / `CRALF` | Create allocated (indexed / contiguous) |
| 106060B / 106063B | `MRNFI` / `MDLFI` | Rename / delete file |

### File I/O

| Addr | Sym | Role |
|------|-----|------|
| 102021B / 102023B | `RDISK` / `WDISK` | Read / write disk (page-level) |
| 102130B / 102132B | `RFILE` / `WFILE` | Read / write file |
| 102517B / 102625B | `FGET` / `FPUT` | File get / put (byte/record) |
| 77000B / 77230B | `REBUF` / `WRBUF` | Read / write buffer |
| 77542B / 100130B | `FREA` / `FWRT` | File read / write core |
| 100566B / 100570B | `FDREA` / `FDWRT` | File direct read / write |
| 107447B / 107451B | `RDPAG` / `WDPAG` | Read / write disk page |
| 110050B / 110472B | `COPAG` / `DELPG` | Copy page / delete page |

### Queue / lock plumbing (context, not FS structure)

`FCSTA INIQ RELQ WLOCQ LOCQ REAQ WRIQ APPQ TAKQ UNLQ` (26000B-26331B) - the
file-system request-queue and lock primitives that the I/O paths run on.

---

## 6. What is not known

Other pages point to these by number.

- **OPEN-Q1:** the instructions in `GMAIN`/`WDIRE`/`CRDIR` that store each field of the master block. The offsets come from real discs and the
  NDFS library. How `CRDIR` builds the block: [`create-directory.md`](create-directory.md).
- **OPEN-Q2** is answered: the in-memory directory entry of MON 244 holds a copy of the master block in its bytes 10-41 (section 4.5).
- **OPEN-Q3** is answered: SINTRAN searches the bitmap downward (section 4.4).
- **OPEN-Q4** is answered: the field tables of the object and user entries are in ND-860228-2 Appendix C.
- **OPEN-Q5** is answered: `CRDIR` (136741B) calls through a pointer table inside its own code (words at 137014B+); it is read in
  [`create-directory.md`](create-directory.md).

---

## 7. Pages

- [`on-disk-format/`](on-disk-format/README.md) - master block, object entry,
  user entry, bitmap byte layouts, plus
  [`boot-sector.md`](on-disk-format/boot-sector.md) - the page-0 boot code and
  the three ND-100 boot formats (BPUN / FLOMON / raw binary bootstrap), with the
  real `SMD0.IMG` boot sector decoded, and
  [`extended-info-block.md`](on-disk-format/extended-info-block.md) - the 16-byte
  page-0 extended-info block (checksum, flag word, system number, capacity)
  decoded from the producing kernel routines `WXDIR`/`CHDSI`.
- [`code-logic/`](code-logic/README.md) - allocation, bitmap primitives, file I/O,
  CRDIR.
- [`create-directory.md`](create-directory.md) - full `CRDIR` create-directory
  walk-through (label, bit/object/user files, bad-page test, checksum), and
  [`create-directory-placement.md`](create-directory-placement.md) - the
  **VERIFIED bit-file placement formula** `bit = 9*floor(floor(pages/2)/9)` (round
  `pages/2` down to a multiple of 9), the supplied-address-vs-default branch, the
  all-image data table, and how the NDFS library's `bit_file_block = pages/2` differs.
- [`boot-creation.md`](boot-creation.md) - the **boot half** of making a bootable
  device (separate from the filesystem structure): how the page-0 bootstrap is
  produced per device class (SMD [real bytes], floppy FLOMON/BPUN [real bytes],
  Winchester [real bytes], SCSI [real bytes]), the mass-storage-load / binary-load
  firmware contract and ALD presets, and how SINTRAN writes it
  (`DUMP-BOOTSTRAP` for floppy; SINTRAN itself at every start for hard disk).
- [`NDFS-VALIDATION.md`](NDFS-VALIDATION.md) - a description of the format made from disc images alone,
  compared point by point with the SINTRAN code and a real
  disc (the checksum is a 16-bit additive sum, not XOR; flag-word
  bit 15 = "directory entered"; a bad checksum triggers rebuild, not rejection).
- [`code-logic/enter-directory.md`](code-logic/enter-directory.md) - the full
  end-to-end `@ENTER-DIRECTORY` (mount) trace from the carved bytes: command
  dispatch -> `ENDIR` 140176B (unit reserve + `GDIRA` datafield) -> `CHDSI`
  37763B -> the **page-0 read** (`RXDIR`/`RCBLO`, block 0, dispatched through the
  datafield transfer pointer) -> checksum/capacity/owner-interlock/flag-stamp ->
  `WXDIR` write-back, with the disk-controller read contract and the mount error
  codes.
- [`DEBUG-scsi-enter-directory.md`](DEBUG-scsi-enter-directory.md) - error 243B when a SCSI disc is mounted, the SCSI driver's error codes,
  and the sizes the disc must report.
- [`code-logic/scsi-mount-geometry.md`](code-logic/scsi-mount-geometry.md) - why a SCSI mount reads the last block first.

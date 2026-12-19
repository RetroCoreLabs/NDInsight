# S3FS - the SINTRAN III file system, carved from L07

The whole file-system segment, `006-S3FS`, read routine by routine. Goal (2026-12-19): every
routine understood at least at pseudo-code level, to see what the ndfs C library (repository
`norskdata-ndfs`, folder `ndfs-c`) lacks. The comparison is kept in nd-lang,
`docs/measurements/s3fs-vs-ndfs-c-2026-12-19.md`.

There is no NPL source for S3FS (the NPL tree in `SINTRAN/NPL-SOURCE/NPL/` is the s3vs-4 P2 build
without it), so everything here comes from the bytes.

## Files

| File | What |
|---|---|
| [ROUTINE-INDEX.md](ROUTINE-INDEX.md) | Every one of the 894 labels: address, span, callees, callers, and whether it has been read. Generated. |
| `routines/<address>-<label>/` | One folder per label. `<label>.ASM` is always there (generated). `README.md` and `<label>.pseudo.c` are written by hand when the routine has been read. |
| `tools/s3fs_gen.py` | Makes `ROUTINE-INDEX.md` and the `.ASM` files. Run from `re/`: `python file-system-s3fs/tools/s3fs_gen.py . file-system-s3fs`. It never touches a README or .pseudo.c. |

## The segment

| Fact | Value | Source |
|---|---|---|
| Image | `segments/006-S3FS.bin`, big-endian, sha256 `b4a563d0...0585` | `segments-ref/006-S3FS/006-S3FS.meta.md` |
| Load address | 26000B | segment table (LOGAD), `006-S3FS.meta.json` |
| Size | 54272 words = 53 pages, so it covers 26000B-177777B | same |
| Labels | 894 from `FILSYS-SYMBOLS` (L07) | `segments-ref/006-S3FS/006-S3FS.symbols.txt` |
| Disassembly | `segments-ref/006-S3FS/006-S3FS.asm` (nd100-dis, whole segment) | |

What the labels are (count from the index):
- 177622B-177777B: single data cells (names like `DRIVE`, `ERROR`, `SCSSR`). Not routines.
- Labels on every 4000B boundary named like page tables: `NXPIT` 30000B, `NDPIT` 34000B,
  `NRPIT` 40000B, `NSPIT` 44000B, `NMPIT` 50000B, `NX5DP` 54000B, `NS5DP` 60000B, `NIPIT` 64000B,
  `NDTPI` 74000B. Their meaning is NOT VALIDATED. In the bytes the code runs straight across
  them, so their "span" in the index is the tail of the routine before.
- Everything else is code or a table. A label is NOT proof of a routine start: `PRKEY` 052163B,
  for example, lies inside `FINDX`'s code (FINDX jumps to PRKEY+123B).

## How the code works (validated in the bytes)

Compiled NPL, re-entrant, one stack frame per call.

- Entry: `STD I <cell>` (saves A,D to the resident cell 147417B), `COPY SL DA`, `COPY SB DD`,
  `SAB <frame size>`, `JPL I -> SPUSH` (003752B, resident).
- `SPUSH` (read at 003752B-003771B in `resident/SINTRAN-DATA_commoncode.bin`) builds the frame:
  `,B0` = caller X, `,B1` = caller T, `,B2` = caller A, `,B3` = caller D, `,B4` = return link,
  `,B5` = caller B. Locals from `,B6` up. The registers still hold the caller's values after it.
- Exit: `SAA -<frame size>`, `JMP I -> SPOP` (003776B). `SPOP` (003776B-004006B) frees the frame,
  reloads T,A,D,X from `,B1..,B3` and `,B0`, and returns to `,B4`.
- So a routine returns values by storing into `,B0..,B3`, and picks the return point with
  `MIN ,B 4`: link+0 is the error return (A = error number), link+1 success, link+2 a second
  success, and so on. A call site therefore reads `JPL I f` / `JMP <error>` / success code.
- Calls go through pointer words next to the code (`JPL I d` names a pointer; the index and the
  `.ASM` files show the routine the pointer holds).
- Calls to `resident:` addresses (`XLOCK` 010500B, `XUNLO` 010506B, `COPYB` 001224B, `ERRFATAL`
  000215B, ...) go to resident common code, named from SYMBOL-1/2-LIST.

## Ways in

1. MON calls. `MON-CALL-INDEX.md` gives 72 MON calls whose worker is in S3FS (for example
   `MON 1B` `YFGET` 026576B, `MON 50B` `OPFIL` 103034B, `MON 221B` `CRALF` 105562B,
   `MON 54B` `MDLFI` 106063B). The full list is in that file.
2. Commands. Routines with no caller inside the segment, such as `GIOBL` (give object blocks),
   are reached from the command processor. How is NOT VALIDATED yet.

## Data structures

Only what has been read in the bytes is written as fact. `FILSYS-SYMBOLS` also holds hundreds of
small values that look like field offsets (`U...` user entry, `O...` object entry, `D...`
directory). Those names are candidates until a routine is seen using them.

### User entry (32 words on the disc)

- Read by `RUSER` into the user buffer at buffer+25B, 32 words ([RUSER](routines/053246-RUSER/README.md)).
- Word 27B (disc bytes 46-47): bits 4-15 = maximum object blocks minus 1, bits 0-3 = allocated
  object blocks minus 1. Read and written by `GIOBL`/`TAOBL`. FILSYS name `UXOBL=54B` (= 25B + 27B).
- FILSYS `UNAME=26B` and `UPASS=36B` fall on disc bytes 2 and 18, where ndfs-c reads the name and
  the password. That agreement is the check that the entry starts at buffer+25B.

### User buffer (one per directory in use; from `FUSEB`)

See the table in [RUSER](routines/053246-RUSER/README.md): lock word, cached directory, cached
user, two words from `RINDX`, 8 page addresses of the user file (32 users per page, so at most
256 users), then the entry.

### File pointers (read in FINDX)

A file pointer is a 32-bit word pair. Bit 15 of the high word set = sub-indexed, bit 14 set =
indexed, neither = contiguous; the disc address is the rest (FINDX masks the high word with 377B
before reading). An index page holds 512 two-word pointers; a sub-index page holds 512 pointers to
index pages.

### Object file layout (read in TAOBL + FINDX, matches lane 2)

Object block b of user u = pages `b*2048 + u*8` .. `+7` of the object file. Block 0 is page u*8.

### Bit file (read in RLPAG, TPAGF, RSPAG)

Page p = bit (p AND 17B) of bit-file word p/16, bit 0 = least significant. Handled through a
per-directory buffer of 16 words (256 pages): word 1 = group held, word 2 = lock, word 3 = group
of the last page taken, words 4-23B = the bits.

### Object entry (read in COBJE, ROBJE)

Entry e of user u in block b: object-file page b*2048 + u*8 + e/32, at word (e AND 37B)*32, 32
words. Word 0 bit 15 = in use; name from word 1; words 13B/14B = next/previous version (object
index); word 15B = access; word 16B bits 12-15 = block; words 24B-25B = a date set at creation;
word 21B = the object index; words 34B-35B set to -1 at creation. The object buffer is resident at
007635B with the entry at +26B.

### Directory table (read in GDDRT)

24 words per entered directory at 130143B (mapped from another page table at run time, NOT
VALIDATED which). Field 2 = device-name-table index (low byte) and a size multiplier (bits 8-11); field 15B-16B =
the object file pointer; field 17B-20B = read before the user file (user-file pointer, NOT
VALIDATED); field 21B-22B = the bit file's first page. 46 records, then the 46 bit-file buffers at
132263B.

### Still to read
Master block, object entry, object blocks, index and sub-index blocks, the free-page map
(bit file), directory entries, page 0 checksum. See the plan at the end.

## Routines read so far

| Routine | Address | What | Folder |
|---|---|---|---|
| GIOBL / TAOBL | 144771B / 144767B | @GIVE- / @TAKE-OBJECT-BLOCKS | [routines/144771-GIOBL](routines/144771-GIOBL/README.md) |
| RUSER | 053246B | read a user entry into the user buffer | [routines/053246-RUSER](routines/053246-RUSER/README.md) |
| FINDX (and the code under PRKEY) | 052066B | 8 page addresses of a file from page K; contiguous, indexed, sub-indexed | [routines/052066-FINDX](routines/052066-FINDX/README.md) |
| GDDRT / GDIRT / PDDRT / PDIRT | 050121B-050132B | get / put a field of the directory table (24 words per directory at 130143B) | [routines/050121-GDDRT](routines/050121-GDDRT/README.md) |
| SETBL | 030164B | fill T words from X with A | (in this table only) |
| ALPAG / XRLPA / RLPAG | 050627B-050635B | one page used / free in the bit file; RLPAG may zero the page (EXSEC bit 3) | [routines/050635-RLPAG](routines/050635-RLPAG/README.md) |
| TPAGF | 051025B | is a page used? | [routines/051025-TPAGF](routines/051025-TPAGF/README.md) |
| FBFBU / RBFBL / WBFBL | 050354B-050476B | find / read / write the bit-file buffer of a directory; the bit file is contiguous from directory field 21B | [routines/050354-FBFBU](routines/050354-FBFBU/README.md) |
| GSIZE | 037101B | disc size in pages, from the device-name table | [routines/037101-GSIZE](routines/037101-GSIZE/README.md) |
| ROBJE | 055566B | read object entry (block, user*256+entry) from page block*2048+user*8+entry/32 | [routines/055566-ROBJE](routines/055566-ROBJE/README.md) |
| COBJE | 061502B | pick the first free entry (block 0 up, entry 0 up) and fill it | [routines/061502-COBJE](routines/061502-COBJE/README.md) |
| WUSER | 053410B | write the user entry back; takes a zeroed user-file page for the first user, gives it back after the last; keeps the unreserved-pages count (directory field 23B = master block words 16B-17B, a quota pool) | [routines/053410-WUSER](routines/053410-WUSER/README.md) |
| WOBJE | 055750B | write the object entry back; first entry in a page takes a zeroed page charged to the user (`CUSED`), last one gone gives it back | [routines/055750-WOBJE](routines/055750-WOBJE/README.md) |
| CUSED | 055206B | add to a user's pages-in-use count (entry words 20B-21B), error 75B over the limit (words 16B-17B) | [routines/055206-CUSED](routines/055206-CUSED/README.md) |
| WINDX | 052501B | write 8 page pointers into a file's index; makes the index, or turns it sub-indexed, as needed; returns the index pages taken | [routines/052501-WINDX](routines/052501-WINDX/README.md) |
| RINDX | 051453B | read 8 page pointers of a file; holes and pages past an index read as 0; error 22B past page 2^24 | [routines/051453-RINDX](routines/051453-RINDX/README.md) |
| DLPAG | 060151B | give back a file's pages from page K on (K = 0: index pages and top page too); nothing for a contiguous file | [routines/060151-DLPAG](routines/060151-DLPAG/README.md) |
| CNEWV / CHIGV | 063313B / 063315B | make a new version: lowest free entry of the same user in the same block (error 345B), linked before (CNEWV) or after (CHIGV) the old one; checked on lane 2 (S3SP1) | [routines/063315-CHIGV](routines/063315-CHIGV/README.md) |
| CRNEW | 064410B | create versions of an existing file (outline only) | [routines/064410-CRNEW](routines/064410-CRNEW/README.md) |
| GPADR / GPREA / GPCOP / DFPAG | 074521B / 074516B / 074513B / 074510B | disc address of a page of an open file: take a page (GPADR), error 22B (GPREA), next existing page (GPCOP), give it back (DFPAG); a two-group cache of pointers in the open-file block (outline) | [routines/074521-GPADR](routines/074521-GPADR/README.md) |
| GPAGE | 076205B | take a new data page for an open file: charged to the owner first (75B), then `RSPAG`; waits for room when block word 6 bit 2 is set | [routines/076205-GPAGE](routines/076205-GPAGE/README.md) |
| GOBJI | 056326B | find a file of a user by name or by a start of its name that fits one file (56B none, 57B several; T = 1 exact) | [routines/056326-GOBJI](routines/056326-GOBJI/README.md) |
| FCL2 | 070132B | close a file (first parts): open count (entry word 22B) - 1, at 0 entry word 0 bits 14 and 12 cleared; DLSPA (DLPAG on the open file) under conditions not yet understood | [routines/070132-FCL2](routines/070132-FCL2/README.md) |
| FCL1 | 067772B | close one file-number slot; disc files go to `FCL2` (outline) | [routines/067772-FCL1](routines/067772-FCL1/README.md) |
| FOPEN | 067432B | give an opened file a number from 100B up, error 122B when none is free; the opening itself is `FCON` (outline) | [routines/067432-FOPEN](routines/067432-FOPEN/README.md) |
| FCON / SOFT | 067002B / 066123B | open a file; SOFT fills the open-file block from the object entry (block word 6 = the file-type flags) | [routines/067002-FCON](routines/067002-FCON/README.md) |
| DLOBJ | 064146B | delete one file: refused (105B) while open; entry zeroed; version list re-linked; pages given back (DLPAG, or page by page for contiguous) and refunded to the owner | [routines/064146-DLOBJ](routines/064146-DLOBJ/README.md) |
| FFILE | 065144B | pick the version to open: open mode 0-10B or 104B, version loop, errors 102B, 105B/155B, 106B, 110B-116B, 156B | [routines/065144-FFILE](routines/065144-FFILE/README.md) |
| SEPFS | 042622B | split a name string into name, type, version; `'` kept as "keep the old part"; errors 21B, 44B | [routines/042622-SEPFS](routines/042622-SEPFS/README.md) |
| GFIAC | 057771B | a user's access to one file: own, friend (8 friend slots) or public tier | [routines/057771-GFIAC](routines/057771-GFIAC/README.md) |
| CRNVE | 115436B | create with a page count: contiguous run searched from the top of the pack down, flag bit 4; errors 67B | [routines/115436-CRNVE](routines/115436-CRNVE/README.md) |
| ALNVE | 116136B | create on pages the caller names: flag bit 5; errors 72B (page in use), 100B (outside the pack) | [routines/116136-ALNVE](routines/116136-ALNVE/README.md) |
| EXFIL | 116625B | add pages to a contiguous or allocated file; errors 120B, 105B, 102B, 67B, 72B, 100B | [routines/116625-EXFIL](routines/116625-EXFIL/README.md) |
| RNFIL | 117354B | rename one version (taken out of the version list) or all; errors 105B, 76B, 70B | [routines/117354-RNFIL](routines/117354-RNFIL/README.md) |
| DLFIL | 120071B | the delete command: for each version from first to last, access bit 4 or error 70B, then DLOBJ | [routines/120071-DLFIL](routines/120071-DLFIL/README.md) |
| SHRIN | 061735B | at close, give back an open file's pages past a computed page K (DLSPA) | [routines/061735-SHRIN](routines/061735-SHRIN/README.md) |
| CROBJ | 063726B | create a file name or version: checks, GOBJI, COBJE, CNEWV | [routines/063726-CROBJ](routines/063726-CROBJ/README.md) |
| RSPAG (+ TESTB, TESTP) | 051120B | take a free page: 256-page groups, outward from the last group used, highest free page in a group | [routines/051120-RSPAG](routines/051120-RSPAG/README.md) |

## Which routines touch which structure (so far)

| Structure | Reads | Changes |
|---|---|---|
| user entry word 27B (object blocks) | GIOBL, TAOBL | GIOBL, TAOBL (written back by WUSER) |
| user entry (whole) | RUSER | WUSER (not read yet) |

## Plan (outstanding)

Next:
the open points of GFIAC (`GNFLA`, the owner test), the MON-call entries of CRNVE/ALNVE/EXFIL, access (`GFIAC`, friends
`CRFRI`/`DLFRI`), directories (`ENTER`, `LEAVE`, `CRDIR`, `RESDI`/`RELDI`), checksums.

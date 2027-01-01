# Extracting SINTRAN resident code and data

How to get at the memory-**resident** parts of SINTRAN that the segment
carver does **not** produce: the resident common code, the resident common data
(the top page with the device registers and login state), the RT-loader area, and
the monitor-call dispatch. For the ordinary paged system segments
see the companion [EXTRACTING-SEGMENTS.md](EXTRACTING-SEGMENTS.md).

---

## 1. Why the carver skips this code

`carve.py` only produces segments that have a distinct `(SYSTEM)SEGFIL0:DATA`
image (`FLAG` SEGFIL# = 0, `SEGLE > 0`, `MADR > 0`). Two things fall outside that:

- **`MADR == 0` segments** (S3IMAGE / S3MPIT / S3RPIT, etc.) — memory-resident,
  no distinct SEGFIL0 image. Carving them from offset 0 yields duplicate/bogus
  content, so they are deliberately skipped.
- **Resident common code / data** — mapped into the top of *every* segment's
  virtual window at runtime (via the Page Index Tables), not stored per-segment.
  It lives in separate NDFS files, described below.

Consequence: routines and variables at fixed resident addresses (e.g. the password
fold, `OPWCH`, `PASST`) are **not** in any per-segment `.bin`. They must be pulled from the resident images
or read in the memory of a running system.

---

## 2. NDFS layout of the resident files

From `ndtool --stat -v` (1 block/page = **2048 bytes = 1024 words**):

| NDFS file | Blocks | Pages | Contents |
|-----------|--------|-------|----------|
| `(SYSTEM)SINTRAN:DATA` | 1..63 | 63 | resident common code ("Common Code Restart/Start") |
| `(SYSTEM)MACM-AREA:DATA` | 64..127 | 64 | RT-loader area |
| `(SYSTEM)SEGFIL0:DATA` | 128.. | 10000 | the paged system segments (what the carver reads) |

**`ndtool -x` extracts 0 bytes for the first two** (their directory byte-length is
0), so they must be pulled by **raw block range** instead:

```bash
# 2048 bytes/page; SINTRAN:DATA = blocks 1..63, MACM-AREA:DATA = blocks 64..127.
python3 -c "d=open('SMD0.IMG','rb').read(); open('SINTRAN-DATA_commoncode.bin','wb').write(d[1*2048:64*2048])"
python3 -c "d=open('SMD0.IMG','rb').read(); open('MACM-AREA-DATA_rtloader.bin','wb').write(d[64*2048:128*2048])"
```

Output is big-endian (native ND-100); load in Ghidra as-is, byte-swap only for
`nd100-dis` (same rule as the segment carver).

---

## 3. Disk-layout cross-reference (release manual section 8.1)

Source: `SINTRAN/Release-Documentation/ND-860230-6-EN Sintran III - Release
Information - L-Version.md`, section **8.1 SYSTEM LAYOUT ON DISK** (all octal):

| File | Contents | Disk addr | Size | Seg addr |
|------|----------|-----------|------|----------|
| SINTRAN:DATA | Common Code Restart/Start | 1B | 77B | 0B |
| | Error Messages | 100B | 20B | 30000B |
| MACM-AREA:DATA | RT-Loader | 137B | 41B | 30000B |
| SEGFILE:DATA | Common Code Restart/Start | 200B | 77B | 30000B |
| | **Resident Data** | **300B** | 55B | 40000B |
| | System Segment | 355B | 3B | 144000B |

Section **8.2 PAGE INDEX TABLE LAYOUT**: every user PIT (1-6) carries `Common code`
at pages 2..13; PIT 7 (DPIT) carries `Resident common data` at pages 2..57. The top
resident page (virtual 177000-177777) is resident common data mapped into the top
of every map — which is why its symbols appear "inside" every segment's window.

---

## 4. Extracted artifacts (K05 / L07 / M06)

Extracted for all three versions into `versions/<VER>/resident/` (big-endian,
load as-is in Ghidra; the base is the seg-addr below in hex):

| File | Blocks | Size | Seg addr | Ghidra base (hex) | Contents |
|------|--------|------|----------|-------------------|----------|
| `SINTRAN-DATA_commoncode.bin` | 1..63 | 63 pages / 129024 B (64512 words) | 0B | `0x0000` | resident "Common Code Restart/Start" |
| `MACM-AREA-DATA_rtloader.bin` | 64..127 | 64 pages / 131072 B (65536 words) | 30000B | `0x3000` | RT-loader area |

Verified real ND-100 code — the common-code image disassembles to ~10.2-10.6 k
control-flow instructions per version (IOF/POF/reset vectors at the top). Note: the
144000+ region of the common-code image is zero — segment-specific code such as
S3ISYS `PWLOG` is **not** mirrored here; it lives in the segments.

(M's disk directory has no `SINTRAN:DATA` entry by name, but blocks 1..63 physically
hold the same resident common code — `MACM-AREA:DATA` and `SEGFIL0:DATA` sit at the
standard blocks 64/128, and the bytes match the K05 image.)

---

## 5. The monitor-call dispatch (level 14)

The level-14 dispatch is in the PIT image, `segments/026-S3IMPIT.bin` (the same words are in `017-S3SMPIT.bin`), load base `32000B`:

- `ENT14 = 072167B`, `GOTAB = 071233B` (256 words, one per monitor call), dispatch `JMP ,X` at `072260B`.
- 224 of the 256 words of `GOTAB` are `072114B` = `MFELL`. `MFELL` goes on to `CALLP`, which takes the worker from `MCTAB`.
- `MCTAB = 005620B` is in `segments/044-S3IDPIT.bin`. `MCTAB[N]` is the worker of monitor call N.

The words at `071233B` in `SINTRAN-DATA_commoncode.bin` and in `116-S3SERWD.bin` are something else. See section 9.

See `SINTRAN/OS/23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md`
and `SINTRAN/OS/31-MON-CALL-HANDLER-TABLE.md` for the handler of each call.

---

## 6. Resident DATA cells are runtime-only (verified)

The resident common-data page (virtual 177600-177777) holds variables, not code:
device registers (`2TREG/2DREG/2XREG`), file-system state (`WCOUN 177651`,
`FSTA1 177652`, `FDRIV 177657`), and the password work cells `OPWCH = 177650`
("Old PassWord CHange") and `PASST = 177606` ("PASsword Temp").

**Verified:** in the full-length carves these cells read `000000`, and the whole
177600-177777 page is byte-identical (all zero) across S3CP and S3FS — i.e. it is
the resident-data page baked as zeros into every segment image and populated only
at runtime. So full-length carving puts the fold's *addresses* in range but **not**
its runtime *values*. To observe the folded password word or the runtime-resolved
fold linkage, read the memory of a running system in an emulator's debugger.

Resident login/user **code** candidates: `USERD = 176254`, `LOGSE = 176146`,
`BCLOG = 176112`, `D8LOG = 170271` / `8LOGL = 170272`. NOTE these sit ABOVE the
common-code image top (0o175777); they are in the top resident data page, not in
`SINTRAN-DATA_commoncode.bin`.

---

## 7. Resolving a resident address: the PIT-overlay model

A resident virtual address is NOT served by one flat image. The resident common
code is base 0, but it has **gaps** (uninitialised / BSS pages), and at runtime the
Page Index Tables (PITs) **overlay other segments into those gaps**. So to read the
code at a resident address you must find *which* image actually backs that page.

### 7.1 The common-code image and its gaps (base 0)

`SINTRAN-DATA_commoncode.bin` (SINTRAN:DATA, the resident common code = the live
`S3IMAGE`/`S3SAVE` segments, which have `madr==0` and so are not carved from
SEGFIL0) loads at **base 0x0**. Per-page non-zero scan (page = 1024 words = 0o2000):

| Virtual (octal) | Pages | Content |
|-----------------|-------|---------|
| 0 .. 0o24000    | 0-10  | dense common code (reset/restart vectors at 0) |
| **0o26000 .. 0o30000** | **11** | **ZERO gap** (overlaid at runtime - see 7.2) |
| 0o30000 .. 0o104000 | 12-33 | dense common code |
| 0o104000 .. 0o170000 | 34-59 | ZERO (BSS / overlaid) |
| 0o170000 .. 0o172000 | 60 | sparse |

So an address like `0o27032` reads as zero in this image - it is in the page-11 gap.

### 7.2 The overlay segments: Common and Extended Common

The segments whose live copy has `madr==0` (memory-resident, no SEGFIL0 image) are
recovered from their carved **Image / Save** copies:

| Live (skipped) | Carved image / save | Ghidra base | nd100-dis -b | Role |
|----------------|---------------------|-------------|--------------|------|
| `S3IMAGE`/`S3SAVE` (common code) | SINTRAN:DATA raw block -> `SINTRAN-DATA_commoncode.bin` | **0x0** | 0 | resident common code (section 4) |
| `S3ECOM` (extended common) | `061-S3IECOM.bin` (madr 1067), `060-S3SECOM.bin` (madr 113) | **0x2C00** | 11264 | overlays 0o26000-0o31777 (pages 11-12) |

Extended Common is 2 pages, loads at octal **26000 = 0x2C00**, symbol file
`SYMBOL-1-LIST`. Its Image and Save copies carve normally from SEGFIL0 (see
EXTRACTING-SEGMENTS.md section 6) and are byte-identical in the code region.

### 7.3 Method - resolve any resident address X

1. Is X in the common-code image and non-zero? -> read it in
   `SINTRAN-DATA_commoncode.bin` at base 0x0.
2. If X is a zero gap there, find the carved segment whose
   `load_address .. load_address + segle*1024` (from `manifest.json`) covers X and
   has non-zero content at X - that segment is the PIT overlay for that page. For
   0o26000-0o31777 that is Extended Common (`061-S3IECOM.bin`).
3. Some resident code also lives inside ordinary carved segments (e.g. the level-14
   MON dispatch is in `026-S3IMPIT.bin`, section 5).

### 7.4 Load into Ghidra / disassemble

Extended Common (worked example):
- **Ghidra**: import `segments/061-S3IECOM.bin`, Raw Binary, processor
  **ND-100 big-endian 16-bit (word-addressed)**, **Base Address `0x2C00`** (hex),
  do NOT byte-swap. Disassemble from `0x2C00`; apply `SYMBOL-1-LIST` labels.
- **nd100-dis** (reads little-endian only): byte-swap first, then base octal 26000
  (pass decimal `11264` to the `-b` flag):
  ```bash
  python3 -c "import sys;d=bytearray(open(sys.argv[1],'rb').read());d[0::2],d[1::2]=d[1::2],d[0::2];open(sys.argv[2],'wb').write(d)" \
     segments/061-S3IECOM.bin s3iecom.le.bin
   nd100-dis -a -S -o -b 11264 s3iecom.le.bin
  ```
- Common code image: same rules at **base 0x0** (nd100-dis `-b 0`).

### 7.5 Worked example - the login char-read at 0o27032

The S3CP `LOGIN` password loop reads each char via `JPL I 23` whose pointer word
(060777) holds **0o27032**. That address is the page-11 gap in the common image, so
it is NOT there - it is in **Extended Common** (`061-S3IECOM.bin` at 0x2C00). Read
there, 0o27032 is a low-level device-interaction routine: `TRA PID` / `MST PID`
(inter-level register transfer), `IRW` (inter-register write across PIL levels), and
`IOF`/`ION` - i.e. it brokers a character read from the terminal driver running at
another PIL level. The character's uppercasing (and any 7-bit masking) therefore
happens one layer deeper still, in the terminal driver at the device level, not in
this wrapper.

### 7.6 Disambiguating the swappable window (0o104000-0o170000): multiple candidates

Section 7.3 step 2 ("find the segment covering X with non-zero content") is
**ambiguous** in the high region `0o104000-0o170000`: this is the swappable-segment
window, so MANY carved segments' virtual ranges cover the same address and each has
*some* non-zero bytes there. A load-address scan for e.g. `DVIO=0o141027` returns
S3FS, S3DMAC, S3RFAC, S3SM5, S3IMPIT, ... all at once. "Has non-zero bytes" does NOT
identify the right overlay - you must add a **semantic-coherence** test.

**Method - pick the true overlay by resident-call-target density, then byte anchors:**

1. **Score candidates by call-target hits.** The resident driver you're resolving
   calls a known set of resident routines/fields. Scan each candidate's bytes across
   the routine's window for the *pointer words / symbol addresses* of those targets
   (from the version's SYMBOL files). The correct segment shows a decisive spread.
   Worked measurement for the ND-500 level-12 driver over `0o136000-0o144000`,
   counting hits on `5MBBANK, NXTMSG, EMONICO, XACTRDY, WN5STATUS, ...`:
   - **S3IMPIT / S3SMPIT: 140 hits** (5MBBANK x29, NXTMSG x24, XACTRDY x17 ...)
   - S3SM5 / S3SSM5: 8 (the ND-500 system monitor, other code)
   - S3FS / S3SFS: 5 (file-system code); S3DMAC: 0; S3RFAC: doesn't span the range.
2. **Confirm with byte anchors** that cannot coincide: (a) a routine that ends by
   indirecting through inline pointer words - e.g. `SWMC` ends `JPL I` / `JMP I`
   through words holding `5ACTSWAPPER` and `NXTMSG`; (b) a known DATA array - e.g.
   the XMSG write-back mask `XMRETMASK` decodes byte-exactly as
   `16,0,4,0,34,0,20,20,0,14,2,0,0,74,34,4,...` immediately below `A5XMSG`. A match
   on real data/pointer values is proof; a coincidental opcode run is not.
3. **Expect an address OFFSET between the NPL source and the running symbols.** The
   NPL is usually a different revision; here the L07 symbol addresses run a uniform
   **+0o200** above the NPL addresses. Match *structure/behaviour*, never raw bytes,
   against the NPL.

### 7.7 Result - the ND-500 level-12 MON handlers live in S3MPIT

The ND-500 driver (level-12) MON handlers are memory-resident (`madr==0`) and are
recovered byte-for-byte from the **S3MPIT** Image/Save copies (identical in the code
region):

| Carved image / save | Load (octal) | nd100-dis `-b` | Ghidra base |
|---------------------|--------------|----------------|-------------|
| `026-S3IMPIT.bin` (Image) / `017-S3SMPIT.bin` (Save) | **0o32000** | `13312` | `0x3400` |

Disassemble: byte-swap the `.bin`, then
`nd100-dis -a -S -o -b 13312 <le.bin>` (or Ghidra Raw Binary, ND-100 big-endian
16-bit word-addressed, base `0x3400`, no byte-swap). L07 handler addresses (all
octal, VERIFIED as coherent code with the NPL-shape prologue):

| Handler | Addr | Opening shape |
|---------|------|---------------|
| STAPROC (500B) | 0o140356 | `LDT 5MBBANK / AAX NPROC / LDDTX`, legal-proc checks |
| NSTOPROC (501B) | 0o140511 | `CALL SLOCK / LDT 5MBBANK / AAX 5MSFL / LDATX`, REP-bit + WN5STATUS |
| DVIO (511B) | 0o141027 | `CALL 5GTDF / GO NORMMC`, TODF/DNOBY, EC174 |
| GERRC (505B) | 0o141633 | `LDT 5MBBANK / LDATX 5RECE`, reads trap ERREG |
| 5SIBMO (506B) | 0o141716 | `LDT 5MBBANK / AAX SIBNO / LDDTX`, SIBAS check -> EMONICO |
| SWMC (510B) | 0o142153 | `SHZ 10 / LDT 5MBBANK / AAX TRAPN / LDATX / ... / 5ACTSWAPPER / NXTMSG` |
| A5XMSG/B5XMSG (512/513B) | 0o142253 | `X=:B / LDT 5MBBANK / AAX N5XFU / LDATX / AND X5MASK`; XMRETMASK array follows |
| 5MTRANS (515B) | 0o143445 | `X=:CMSGA / A:=B / LDT 5MBBANK / AAX 5MNWA / LDDTX` |

Full annotated L disassembly:
`versions/L-VSX-500/re/ND500-HANDLERS-OVERLAY.md`.

---

## 8. Reading the tables in a running system

What the carved images cannot hold (cells filled at run time, pages that are not mapped) can be read from the memory of SINTRAN
running in an emulator with a debugger (`nd100x --debugger`). Three things to know:

- A virtual address is only right for the page table that is active. At an idle stop, code that runs under another page table reads as
  zero or as other code. Read the words through the physical address, or stop while the code you want is running.
- Do not read `071233B` through whatever page table happens to be active at a stop. Under the wrong page table it gives the words of the resident
  common code (`[1]` = 120303B, `[13B]` = 120454B, `[14B]` = 0, `[15B]` = 120501B, `[51B]` = 121147B), which are not `GOTAB`.
- The words come out in the host's byte order; swap bytes as `nd100-dis` needs (section 7.4).

---

## 9. From the monitor-call number to the worker

Every step can be read in the carved images:

```
MON N -> ENT14 072167B -> GOTAB[N] = MFELL 072114B -> CALLP 032201B -> MCTAB[N] (044-S3IDPIT, 005620B + N) -> the worker
```

- 32 of the 256 words in `GOTAB` are not `MFELL`: the level-14 code of those calls starts at that address. For example
  `[1]` = 071633B and `[2]` = 071635B.
- `MCTAB` has 216 words that are not zero. A zero means that the call is handled at `GOTAB` or is not there in this version.
- The worker address is a virtual address in the page table the call runs under. `SINTRAN/OS/35-MON-CALL-LEVEL-AND-PAGE-TABLE.md` has the
  level and page table per call; the same number in another segment is other code.
- Two symbol lists go with the two kinds of address: `SYMBOL-1-LIST` and
  `FILSYS-SYMBOLS` have the worker names (`RDISK=102021`, `OSIZE=044231`, `CIBUF=044120`);
  `SYMBOL-2-LIST` has the `F16xx` names. Say which list an address came from.
- ND-500 calls do not use `GOTAB`: calls 400B-440B have their own table in `030-S3SM5.bin` at word `040041B + N`, and 500B-523B are the level-12
  handlers of section 7.7.

Worked example, step by step: `versions/L-VSX-500/re/mon-analysis/GOLDEN-PATH.md`. Programs: `scripts/prove-mon.py`,
`scripts/validate-mon-carves.py`.
  GOTAB-dispatched and are guarded), `scripts/validate-mon-carves.py` (closure integrity).

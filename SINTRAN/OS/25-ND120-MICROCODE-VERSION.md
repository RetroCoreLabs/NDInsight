# The ND-120 microcode version: where it is stored, and which SINTRAN floppies carry which version

The ND-120 CPU runs a microprogram that SINTRAN can load from disc (`MACM-1718`). This page tells how to read the version from
the microcode itself, which version the SINTRAN releases came with, and what the `MACM-1718K` file (version **013/K**) looks like inside.

---

## 1. The version byte (VERIFIED)

The ND-120 microword is 64 bits wide. The microcode **version is stored in the low
8 bits of the 64-bit microword at microword address octal 020** (decimal 16, the
17th microword, zero-based).

Checked against the ND-120 EPROM dump (version **L**) in the ND-120
FPGA recreation project (`Code/Microcode/` -> `wcs_image.hex`, line number = CSA/WCS
word address):

```
microword o020 = 7b80 0080 8006 800c   (64-bit)
low 8 bits     = 0x0c = octal 014 = decimal 12
```

**The low-8 value is the alphabet position of the version letter:**

| low-8 (hex) | octal | decimal | letter | "revision/letter" |
|:-----------:|:-----:|:-------:|:------:|:-----------------:|
| 0x0b        | 013   | 11      | K      | **013/K**         |
| 0x0c        | 014   | 12      | L      | 014/L             |

So "013/K" means *microword-020 low-8 = octal 013 = K*, and the L EPROM
reads octal 014 = L. The rule is checked against the L EPROM only; no K microcode has been read in this form.

### Recipe to read the version from a raw ND-120 microword array

For a raw microword image stored as **big-endian 16-bit ND-100 words** (the on-disk
ND word order), where a 64-bit microword = 4 consecutive 16-bit words:

1. Word packing (per the EPROM->WCS mapping `word = {P(RF=3),P(RF=2),P(RF=1),P(RF=0)}`,
   RF=0 -> bits[15:0]): the **first** 16-bit word of the four is the low group
   (bits 15:0), the fourth is the high group (bits 63:48).
2. Microword o020 starts at word offset `16 * 4 = 64` (byte offset `128`) from the
   start of the array.
3. Version = **low byte of the first of those four 16-bit words** (bits 7:0 of the
   RF=0 group). In a big-endian `.bin` that is the *second* physical byte of that
   16-bit word (e.g. word `0x800c` is stored `80 0c`; the version is `0c`).
4. Decode: octal 013 = K, octal 014 = L (low-8 = alphabet position).

---

## 2. What SINTRAN L (L07) carries: 014/L

The carved segments are in
[../../tools/sintran-segment-carver/versions/L-VSX-500/segments/](../../tools/sintran-segment-carver/versions/L-VSX-500/segments/):

| Segment | File | Description | Contents |
|:--------|:-----|:------------|:---------|
| 0113 | `113-S3IU120.bin` | "Image of ND-120 Microprogram" | ND-100 **loader program** code |
| 0112 | `112-S3SU120.bin` | "Save of ND-120 Microprogram"  | loader data / save area |

**These segments are NOT a raw 64-bit microword array (VERIFIED)**, so microword o020 cannot be picked out of them directly:

- Segment `113-S3IU120.bin` (32768 bytes) is ND-100 instruction code throughout.
  All four 16-bit stride-4 phases have the same entropy (~9.8 bits) and share the
  same top values (`0xa803`, `0xcc1d`, `0x0902` = ND-100 opcodes). There is no
  low-entropy "tag column" anywhere, so no repeating 64-bit microword structure.
- It contains the text `(SYSTEM)MACM-AREA:DATA` - the loader's runtime
  microcode area.
- On an installed L07 system disc `(SYSTEM)MACM-AREA:DATA` is **0 bytes**
  (a 64-page scratch area, filled only at load time).
- Neither segment matches the L EPROM in any byte arrangement (LE/BE, hi-first/lo-first,
  byte-plane), so the microcode is packed inside the loader in some other form.

**Version:** segment 113 (`S3IU120`) is the
loaded image of the ND-120 microprogram loader **MACM-1718L**. The L07 distribution
floppy `250305L07-XX-01D` ships `(SYSTEM)MACM-1718L:BPUN`, so this system's ND-120
microcode is **version L (014/L)**, the same version as the ND-120 EPROM dump. It is
**not 013/K.** This rests on the file name; the version byte itself has not been read from the segment.

---

## 3. Which floppies carry K and L

The ND-120 microprogram ships as `(SYSTEM)MACM-1718<letter>:BPUN` (a ~24-page
ND-100 BPUN loadable - the loader with the microcode inside). Among the archived ND floppies:

| Microcode | File | Floppy image label(s) |
|:----------|:-----|:----------------------|
| **013/K** | `(SYSTEM)MACM-1718K:BPUN` | **`N-10-102-I`** (only), together with `SINTRAN-I:DATA` |
| 014/L     | `(SYSTEM)MACM-1718L:BPUN` | `250305L07-XX-01D` (L07), `250306M06-XX-01D` (M06), `N-250306K05--01D` (K05), `N-220046K03--01D` (K03), `ND-BFLY-SIN-J01` (J01), `N-100-1001-I`, `N-100-1002-I`, `N-102-2921-I` |

**The microcode letter has nothing to do with the SINTRAN release letter.** The
distribution floppies of SINTRAN **J01, K03, K05, L07 and M06** all
ship **MACM-1718L**. The **013/K** microprogram is known from one floppy only, `N-10-102-I`, an early SINTRAN-I release.

---

## 3B. Inside MACM-1718K (013/K)

The facts below are read from a copy of `MACM-1718K.BPUN` (31916 bytes).

### BPUN container (VERIFIED)

The file is a standard ND **BPUN** (bootable-punch loader). Layout:

| Region | File offset (bytes) | Contents |
|:-------|:--------------------|:---------|
| Null leader | `0x000`..`0x07e` (127 bytes) | zero fill |
| Preamble / bootstrap | `0x07f`..`0x1ad` | octal loader words as 7-bit-ASCII-with-parity (mask `0x7F`), one per `CR/LF` group |
| `!` start-of-data marker | `0x1ae` | `0xA1` (`'!' | parity`) |
| Load block header + data | `0x1af`.. | address, count, data, checksum, action (see below) |
| Trailer | `0x7c2f`..`0x7cab` | leftover leader/message bytes |

The preamble (mask `0x7F`) is a row of octal bootstrap words
(`160616 146101 134021 146157 134017 ...`) - the toggle-in loader, **not** a version
text. By the BPUN rules: **Start (exec) = octal 137777**, **Boot = octal
160616**. There is no "K", "013" or date text in the file; only its name tells the version.

### Load block map (VERIFIED)

There is **one** load block:

| Field | Value |
|:------|:------|
| Block header | file offset `0x1af` |
| Load address | **octal 101304** (decimal 33476) |
| Word count | **15676** words |
| Data | file offset `0x1b3`..`0x7c2e` (31352 bytes, big-endian 16-bit ND words) |
| Checksum (file) | octal 143623 |
| Checksum (recomputed) | octal 143623 - **valid** |
| Action | 0 (execute at Start) |
| Loaded span | octal **101304 .. 137777** (decimal 33476..49151) |

The loaded image is in
[../../tools/sintran-segment-carver/versions/L-VSX-500/re/MACM-1718K-loaded-image.bin](../../tools/sintran-segment-carver/versions/L-VSX-500/re/MACM-1718K-loaded-image.bin)
(31352 bytes, big-endian 16-bit ND words, load address octal 101304, sha256
`8f0406969b6d3188b8b781713f00d8070bb6e82cae92a321321adaf95f79ad95`).

### What the block contains (VERIFIED)

The block is the **MACM WCS-loader program**, not a flat microword array. The texts
in the data (masked to 7 bits) belong to an ND-100 **disk driver** and its error handler:
`DEVNO, 0 % DEVICE NUMBER (01540 OR 01550)`, `CY, 0 % CYLINDER`, `SRFSC`, `BANKN`,
`ADRES`, `WORDC`, `RSCON, 0 % SEEK CONDITION`, `REGI, 0 % BITS 017-011 ARE ERROR
INDICATORS`, and the message `BELOW FOLLOW 11 WORDS THAT CONTAIN ERROR INFORMATION
ABOUT THE LAST ERROR`. So MACM loads the microcode into the WCS when it runs.

### The version byte cannot be read from the file directly

The same holds as for the L segments in section 2:

- The data is **31352 bytes**, far less than a full 8192-microword x 8-byte
  array (64 KB), so the microwords are **not** stored as an uncompressed 64-bit array.
- Microword o020, in the K pattern (`...800b`) or the L pattern (`7b8000808006800c`), is **nowhere** in the file in ND-word
  big-endian, ND-word little-endian, or reversed group order.
- The longest run in common with the **L** microcode of the EPROM dump (P-stream `hi<<8|lo` BE and LE, `lo`-plane, `hi`-plane, plane
  concatenations) is 23 bytes, which is no more than chance. So the microcode is packed or reordered inside the loader.
- The L loaded image `113-S3IU120.bin` shares **no** run with this K
  file and lacks the driver texts, so the two cannot be compared byte for byte.

How the microcode is packed is not known. The version byte could be read by working out that packing, by running the loader
and dumping the WCS, or from EPROMs (an AM27256 pair) of a K machine with the recipe in section 1. The expected value for K is
**0x0b (octal 013)**. What differs between K and L is not known either.

---

## 4. Files that are not the microcode

These SYSTEM files have similar names but are **development tools, not ND-120 CPU microcode**:

- `MAC-1628C`, `FMAC-1408D`, `F32-MAC-1628C`, `F32-FMAC-1920C` - the MAC
  **assembler** tools (a whole `(BPUN-FILES)` directory holds these).
- `DMAC-1915G:BPUN` - a segment debugger/dump tool (texts: "PREVIOUS B",
  "RETURN ADDRESS", "segment is not modifyable").
- `MICRO-5x00-*`, `MIC-5x00-90-500`, `MIC-REGISTER`, `MIC-SEQUENCE` - **ND-500**
  microcode/microtest, not ND-120.

Only `MACM-1718<letter>` is the ND-120 CPU microprogram.

---

## References

- ND-120 EPROM / WCS image: the ND-120 FPGA recreation project,
  `Code/Microcode/wcs_image.hex` (version L); microword field layout in
  `Verilog/CPU-BOARD-3202/circuit/CPU_PROC_CGA_33.v`.
- ND-06.031.1 ND-110 and ND-120 Microprogrammer's Guide (microword field semantics).
- Carved segments: [../../tools/sintran-segment-carver/versions/L-VSX-500/segments/](../../tools/sintran-segment-carver/versions/L-VSX-500/segments/)
  (`113-S3IU120.bin`, `112-S3SU120.bin`) and
  `versions/L-VSX-500/segment-facts.json`.

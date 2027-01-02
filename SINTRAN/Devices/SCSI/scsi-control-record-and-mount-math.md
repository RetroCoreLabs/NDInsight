# SCSI control record and the size check at ENTER-DIRECTORY (error 243B)

What is in the last block of a SCSI disc (the SCSI control record), and how SINTRAN III uses it when a directory is entered:
the disc size from the record is divided by a factor, and if the quotient is 0 the mount stops with error **243B**
(octal, = `0xA3` = 163 decimal) before block 0 is read. The page decodes the record field by field from real disc bytes and
follows the division in segment `006-S3FS` instruction by instruction.

**Companion docs**

- Physical-layer field spec of the last block:
  [`scsi-disk-format.md`](scsi-disk-format.md) section 4 (cross-linked here).
- Why the mount reads the last block (the function-42 control-record connect):
  [`../../Filesystem/code-logic/scsi-mount-geometry.md`](../../Filesystem/code-logic/scsi-mount-geometry.md).
- The mount path, carved:
  `tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/`.

**Rule of evidence**

- **VERIFIED** - proven from real disk bytes, the carved `006-S3FS` L07 bytes, or
  an instruction and register trace of a mount on an emulator; or from arithmetic that is fully
  determined.
- **INFERRED** - strong reasoning from the bytes + architecture, not one decisive
  source.
- **OPEN** - not known.

ND addresses and `,B N` offsets are **octal**.
SCSI LBAs, block counts and disk-record fields are **hex/decimal** as marked.
1 block = 1024 bytes; 1 ND page = 2048 bytes = 2 blocks.

**Where the values come from**

- Disc image: a 132,415,488-byte image (129,312 blocks of 1024 B) with the directory PACK-ONE.
- Trace: a mount of that disc on the RetroCore emulator. The size check runs once, when segment `006-S3FS` is the mapped
  overlay and 037445 is at `0x3F25`. Other overlays use the same low virtual address, so a hit on `0x3F25` in a trace is not by itself this
  routine.
- Code: segment `006-S3FS` (load base 26000B), disassembly
  `tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/006-S3FS/006-S3FS.asm`,
  bytes `tools/sintran-segment-carver/versions/L-VSX-500/segments/006-S3FS.bin`.

---

## 0. In short

- `UHLIM`, the usable size, is in the header of the control record: `0x0001DCD8 = 122072` blocks.
- `UHLIM / 2 = 61036 = 0x0000EE6C` pages.
- The divisor is the low three bits of a word in the directory's table entry (`0x0411`, so 1), or 8 if they are 0.
- The quotient is computed with two `RDIV` instructions. Here it is `61036 / 1 = 61036`.
- If the whole 32-bit quotient is 0, the code loads 243B and the mount stops before block 0. Otherwise it goes on.

On a correct ND-100 this disc mounts. An emulator whose `RDIV` takes 61036 / 1 as an overflow and leaves A alone gets the
quotient 0 and the error 243B, although nothing is wrong with the disc. Section 5 tells how `RDIV` really works.

---

## 1. The control record (last block) - full field table

Real bytes, LBA **129311**, byte offset `0x07E47C00`:

```
00000000: 0800 54d9 8000 0000 0000 0000 0001 dcd8  header (16 bytes)
00000010: c000 0000 0001 f91f 0000 0001 c000 0000  entry0 + entry1 start
```

All 32-bit values are **big-endian** on disk. This is the SCSI control record read
by the driver's function-42 connect/init to learn the disk geometry; it is the
correct and expected read (see the framing in
[`scsi-disk-format.md`](scsi-disk-format.md) section 4).

### 1.1 Header (16 bytes = 4 x 32-bit BE)

| Off | Word | Value (this disk) | Name | Meaning | Grade |
|-----|------|-------------------|------|---------|-------|
| `0x00` | word[0] | `0x080054D9` | signature / magic | fixed-looking signature (`0x54D9` low, `0x0800` high). Not a plain sum/xor of the block. `0x08` high byte also read as **NPART = 8** by function 42. | VERIFIED value / OPEN meaning |
| `0x04` | word[1] | `0x80000000` | flags | bit 31 = table valid/present | VERIFIED value / INFERRED meaning |
| `0x08` | word[2] | `0x00000000` | reserved | reserved (or high word of a 64-bit usable count = 0) | VERIFIED value / INFERRED meaning |
| `0x0C` | word[3] | `0x0001DCD8` = **122072** | **UHLIM** (usable block count) | usable filesystem blocks = 61036 pages x 2. This becomes the ND-100 double **UHLIM** that is divided. | **VERIFIED** (= directory pages x 2, and the same value in the trace) |

### 1.2 Extent entries (12 bytes each = 3 x 32-bit BE) - `{flag, physical-LBA, run}`

| # | Off | flag | LBA (dec) | run | Role | Grade |
|---|-----|------|-----------|-----|------|-------|
| 0 | `0x10` | `C0000000` | 129311 | 1 | the control-record block itself | VERIFIED |
| 1 | `0x1C` | `C0000000` | 129310 | 1 | parameter block | VERIFIED |
| 2 | `0x28` | `E0000000` | 129309 | 1 | spare-pool extent | VERIFIED |
| 3 | `0x34` | `E0000000` | 129289 | 20 | spare-pool extent | VERIFIED |
| 4 | `0x40` | `E0000000` | 129269 | 20 | spare-pool extent | VERIFIED |
| 5 | `0x4C` | `00000000` | - | - | null slot (skip, not terminator) | VERIFIED |
| 6 | `0x58` | `E0000000` | 129098 | 171 | spare-pool extent | VERIFIED |

`C0...` = controller metadata blocks; `E0...` = spare-pool reserved extents. The
six live extents tile `129098..129311` (214 blocks). The size check does not use this block map
(only the header UHLIM and a word from the directory's table entry); it is documented in full in
[`scsi-disk-format.md`](scsi-disk-format.md) section 4.

---

## 2. From control record to variables (function 42) - INFERRED chain

The SCSI driver's **function 42** (NPL
`SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL`, area
57074-57210; binary +376B in `065-S3SIPIT`) parses the control record: it
validates **NPART** (high byte of word[0] = `0x08` = 8), checks the XOR / the
`L<=2 OR L>NCOPA` guard, sets **UHLIM** from header word[3] = `0x0001DCD8`, and
copies the `NPART*6`-word partition table to **CMADR**. The `006-S3FS` size check
then uses UHLIM (the header word[3] double) and the word in `,B 11`. **INFERRED** (the NPL source is a different revision; used for logic
only). The two values that are read are both **VERIFIED**
from the trace: `UHLIM = 0x0001DCD8`, and `,B 11 = 0x0411`.

`,B 11` is loaded from `,X 13` of the table entry (037413-037414, VERIFIED from the bytes). In the trace its value came
from a memory buffer (base `0xEFF8`, word `0xF003 = 0x0411`) copied with `MOVEW`, and was not computed.

---

## 3. The size check (segment 006-S3FS, 037445-037472)

It is part of the routine `GSSIZ` (entry 037377). `AND 111` and `LDA 71` read constants placed after the code: [037561] = 000007 and
[037562] = 000243 (VERIFIED from the bytes). The values in the table are for this disc.

| Addr (oct) | In the trace | Instruction | Effect |
|-----------|---------|----------|------------------------------|
| 037445 | `$3F25` | `SAD ZIN SHR 1` | `A:D := UHLIM>>1`: `0x0001DCD8 -> 0x0000EE6C` (61036) |
| 037446 | `$3F26` | `STD ,B 17` | store the double 61036: `,B 17` = 0000, `,B 20` = EE6C |
| 037447 | `$3F27` | `LDA ,B 11` | `A := ,B 11` = `0x0411` |
| 037450 | `$3F28` | `AND 111` | `A := 0x0411 AND 7 = 1` = divisor |
| 037451 | `$3F29` | `COPY SA DT` | `T := A` = 1 |
| 037452 | `$3F2A` | `JAF 2` | `A != 0`, so jump over the next instruction |
| 037453 | `$3F2B` | `SAT 10` | `T := 8`, used only when the three bits are 0 |
| 037454 | `$3F2C` | `LDA ,B 17` | `A := ` high word of 61036 = `0x0000` |
| 037455 | `$3F2D` | `COPY SA DD` | `D := A` = `0x0000` |
| 037456 | `$3F2E` | `RCLR DA` | `A := 0` |
| 037457 | `$3F2F` | `RDIV ST` | first division: `(0:0)/1 = 0` rem 0 |
| 037460 | `$3F30` | `STA ,B 13` | `,B 13 := ` high part of the quotient = 0 |
| 037461 | `$3F31` | `LDA ,B 20` | `A := ` low word = `0xEE6C` |
| 037462 | `$3F32` | `SWAP SD DA` | `A=EE6C,D=0000 -> A=0000,D=EE6C` |
| 037463 | `$3F33` | `RDIV ST` | second division: `(0:EE6C)/1`: `A = 0xEE6C`, `D = 0` |
| 037464 | `$3F34` | `STA ,B 14` | `,B 14 := ` low part of the quotient = `0xEE6C` |
| 037465 | `$3F35` | `LDD ,B 13` | `A:D := ,B 13:,B 14 = 0x0000EE6C` |
| 037466 | `$3F36` | `JAF 5` | high part not 0: go on at 037473. Here `A = 0`, no jump |
| 037467 | `$3F37` | `SKP IF DD EQL 0` | low part 0: skip the next instruction |
| 037470 | `$3F38` | `JMP 3` | go on at 037473 |
| 037471 | `$3F39` | `LDA 71` | `A := 000243` (error) |
| 037472 | `$3F3A` | `JMP 52` | to 037544 `STA ,B 2`: keep the error, and return |

The routine computes `quotient = (UHLIM / 2) / divisor` and does not accept a **zero
quotient**.

---

## 4. From field to result

| Field | Value | Read at | What is done | Result |
|-------|-------|---------|--------------|--------|
| header word[3] = **UHLIM** | `0x0001DCD8` = 122072 | 037445 | `N := UHLIM >> 1` | N = 61036 |
| word in **`,B 11`** | `0x0411` | 037447 | `T := (,B 11) AND 7`, or 8 if that is 0 | T = 1 |
| N high word | `0x0000` | 037454 | `(0:0)/1` | high part 0, rem 0 |
| N low word | `0xEE6C` | 037461 | `(0:0xEE6C)/1` | low part `0xEE6C` |
| quotient `,B 13:,B 14` | `0x0000EE6C` | 037465 | must not be 0 | accepted, the mount goes on |

When the check fails, 243B goes up the mount path **before** the directory master (block 0) is
asked for. On the disc one sees INQUIRY, READ CAPACITY and the read of the last block, and nothing more.

---

## 5. What RDIV does with 61036 / 1, and on a real overflow

Read from the ND-110 microcode listing (`ND-110-RASK`), control store 000430-000463. The same code is in the ND-120
microcode (DELILAH-L).

The overflow test is at `RDIV2`, 000436:

```
RDIV2:    A,R1      B,A     ALUF,B-A    ALUD,B      COND,CRY
          B,R7      ALUF,PASSQ  ALUD,B   T,JMP      RDIVZ  CONDENABL;
```

It compares the high word of the absolute dividend with the absolute divisor: **overflow when
`|dividend| high word >= |divisor|`**. It does not test the quotient against 32768. With `A=0, D=0xEE6C, T=1` the
high word is 0 and the divisor 1, so there is no overflow. The normal 16-step loop runs and gives **`A = 0xEE6C, D = 0`**.
Quotients from 32768 to 65535 are valid results.

On a real overflow no quotient is written. `RDIVZ`, 000461-000463, only sets bit 3 (Z) in STS:

```
RDIVZ:    B,10    ALUF,PASSD  ALUD,Q      IDBS,BARG      ; Q := 10B (bit 3 = Z)
          B,STS   ALUF,ORDQ   ALUD,B      IDBS,STS       ; STS := STS OR Q
          A,STS   ALUF,PASSA  ALUD,NONE   STS,LO  COMM,CONTINUE
```

A and D then hold what the test left: A has `|dividend| high - |divisor|` (written at 000436), D has the low word of
`|dividend|`.

The manuals do not say this. ND-06.014.2A (ND-100 Reference Manual, lines 5350-5369 of the text file) and ND-06.029.1 (ND-110 Instruction Set, lines 2152-2177)
say only that the error indicator Z is set to one if the division causes overflow, and list `Affected: (A), (D)`.

One thing is not explained: a run of `RDIV ST` (141660) with `A=0, D=0xEE6C (167154 octal), T=1` on a microcode emulator gave
`A=0xEE6C, D=0`, as above, but with `STS = 010010` octal, which has Z set. By the listing Z is not set in this case.

An emulator that tests `|quotient| >= 32768` and then returns without writing A fails here: `,B 14` keeps the 0 from
`RCLR DA`, the quotient is 0, and the mount stops with 243B.

---

## 6. How sure each statement is

| Statement | Grade |
|-------|---------|
| Control-record header word[3] = UHLIM = `0x0001DCD8` = 122072 | VERIFIED (disc bytes, trace) |
| Header word[0] high byte = NPART = 8; word[0] signature `0x080054D9` | VERIFIED value / OPEN meaning |
| Size check at 037445-037472 in 006-S3FS, `GSSIZ` | VERIFIED (bytes, trace) |
| `N = UHLIM >> 1 = 61036 = 0x0000EE6C` | VERIFIED |
| Divisor = (`,B 11` AND 7), or 8 when that is 0; here 1 | VERIFIED (bytes; value from the trace) |
| Quotient 0 gives 243B in `,B 2` and the mount stops | VERIFIED (bytes, trace) |
| `RDIV` overflow test and what is left in A and D | VERIFIED (ND-110 microcode listing) |
| STS after `RDIV` 61036 / 1 | OPEN (listing and microcode emulator run differ) |
| Function-42 parse: NPART/XOR/UHLIM/CMADR mapping (NPL, different revision) | INFERRED |

---

## See also

- [`scsi-disk-format.md`](scsi-disk-format.md) - physical-layer field spec of the
  last block (section 4) and the parameter block (section 5)
- [`../../Filesystem/code-logic/scsi-mount-geometry.md`](../../Filesystem/code-logic/scsi-mount-geometry.md)
  - the last-block control-record connect and raw-vs-usable reconcile
- `tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/` - the
  carved mount path
- `SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL` - function 42
  control-record parse (logic reference; different revision)

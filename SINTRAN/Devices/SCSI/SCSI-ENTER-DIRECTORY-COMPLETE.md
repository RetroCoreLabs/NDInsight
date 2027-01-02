# SCSI ENTER-DIRECTORY - the whole mount path

What SINTRAN III (VSX/500 L07) does when `@ENTER-DIRECTORY` is given for a SCSI disc: the path through the system, the
control record in the last block of the disc, the size check, and the routine addresses. At the end: what an emulator must get
right for the mount to work. Companion documents are in
[section 9](#9-see-also).

---

## Evidence grading

- **VERIFIED** - proven from real disk bytes, carved L07 bytes, an
  instruction and register trace on an emulator, a microcode listing, or fully determined
  arithmetic.
- **INFERRED** - strong reasoning from bytes + architecture, not one decisive
  source.
- **OPEN** - not known.

ND-100 addresses/values are **octal** (037445, 0111, 243B); runtime/load bases
are also shown in **hex** (0x3F25). SCSI LBAs, block counts, and disk-record
fields are **hex/decimal** as marked. 1 block = 1024 bytes; 1 ND page = 2048
bytes = 2 blocks (the "factor of 2" between pages and blocks).

---

## 0. In short

1. `ENDIR` / `COLDE` connect the directory device.
2. The SCSI driver's function 42 reads the control record, which is the last block of the disc, and finds the usable size there.
3. Segment `006-S3FS` divides the size by a factor. If the quotient is 0 the mount stops with error **243B** (octal;
   = 0xA3 = 163 dec), before block 0 is read.
4. Block 0, the directory master, is read, and the directory is entered.

On an emulator, error 243B here has been caused by a wrong `RDIV` instruction, not by the disc: the same disc can even boot
SINTRAN, because only ENTER-DIRECTORY makes this check. SMD, Winchester and floppy discs were not affected.

---

## 1. What is seen on the disc

A mount that works gives these SCSI commands: INQUIRY, READ CAPACITY, READ(6) of the last block, and then READ(6) of block 0
and on.

The read of the last block (LBA 129311 on the example disc) is the driver's
**function-42 control-record connect**, to learn the disc geometry. It is correct. It
is not a failed attempt to read the directory master, and not a test of the capacity. If the mount stops with 243B, block 0 is never
read. VERIFIED (trace on an emulator).

---

## 2. Full ENTER-DIRECTORY mount path

```mermaid
flowchart TD
    A["@ENTER-DIRECTORY,,DISC-SCSI-1,0"] --> B["ENDIR / COLDE connect<br/>directory bring-up"]
    B --> C["SCSI driver function 42<br/>READ control record (last block, LBA 129311)"]
    C --> D["Parse control record<br/>NPART, UHLIM, partition table -> datafield"]
    D --> E["006-S3FS geometry gate 037445-037472<br/>quotient = (UHLIM/2) / divisor"]
    E --> F{"SKP IF DD EQL 0<br/>quotient == 0 ?"}
    F -->|"quotient != 0"| G["read block 0 (directory master)<br/>RXDIR / CHDSI -> mount PACK-ONE"]
    F -->|"quotient == 0"| H["LDA 243B -> keep at ,B 2<br/>mount stops, block 0 never read"]
    G --> I["DISC-SCSI-1 mounted, 61036 pages"]

    class A blue
    class B,C,D,E teal
    class F amber
    class G,I green
    class H red
    classDef blue fill:#2196F3,stroke:#0D47A1,color:#fff
    classDef teal fill:#009688,stroke:#00695C,color:#fff
    classDef amber fill:#FFA726,stroke:#EF6C00,color:#000
    classDef green fill:#4CAF50,stroke:#2E7D32,color:#fff
    classDef red fill:#F44336,stroke:#B71C1C,color:#fff
```

For the example disc the quotient is 61036, so F goes to block 0.

---

## 3. The control record (last block) decode

Read from LBA **129311** (byte offset `0x07E47C00`) of a 129,312-block disc, 32-bit values
big-endian on disk.

### 3.1 Header (16 bytes = 4 x 32-bit BE)

| Off | Word | Value | Name | Meaning | Grade |
|-----|------|-------|------|---------|-------|
| 0x00 | word[0] | 0x080054D9 | signature / NPART | high byte 0x08 read as NPART = 8 | VERIFIED value / OPEN meaning |
| 0x04 | word[1] | 0x80000000 | flags | bit 31 = table present | VERIFIED value / INFERRED meaning |
| 0x08 | word[2] | 0x00000000 | reserved | reserved | VERIFIED |
| 0x0C | word[3] | 0x0001DCD8 = **122072** | **UHLIM** | usable block count = 61036 pages x 2 (the load-bearing field) | **VERIFIED** |

### 3.2 Extent entries (12 bytes each = {flag, LBA, run})

| # | flag | LBA | run | Role |
|---|------|-----|-----|------|
| 0 | C0.. | 129311 | 1 | control-record block itself |
| 1 | C0.. | 129310 | 1 | parameter block |
| 2 | E0.. | 129309 | 1 | spare-pool extent |
| 3 | E0.. | 129289 | 20 | spare-pool extent |
| 4 | E0.. | 129269 | 20 | spare-pool extent |
| 5 | 00.. | - | - | null slot (skip) |
| 6 | E0.. | 129098 | 171 | spare-pool extent |

`C0..` = controller metadata; `E0..` = spare-pool. The six live extents tile
129098..129311 (214 blocks). Full field spec in
[scsi-disk-format.md](scsi-disk-format.md) section 4. The size check uses only the header UHLIM and the word in `,B 11`.

`,B 11 = 0x0411` for this disc. It is loaded from `,X 13` of the directory's table entry (037413-037414). In the trace the value
came from a memory buffer (buffer base 0xEFF8, word 0xF003 = 0x0411) copied with
`MOVEW`, and was not computed. **VERIFIED** (trace).

---

## 4. The size check (006-S3FS 037445-037472)

Disassembly source:
`tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/006-S3FS/006-S3FS.asm`.
It is part of the routine `GSSIZ` and runs at **0x3F25** when the 006-S3FS overlay is mapped; the
same low virtual address is used by other overlays too. `,B N` offsets are octal.

Every instruction with the values for this disc is in
[scsi-control-record-and-mount-math.md](scsi-control-record-and-mount-math.md) section 3. As pseudo-C, where the control flow
is **VERIFIED** from the bytes and the meaning (a usable-size check) is **INFERRED**:

```c
// 006-S3FS 037445-037472: usable-size check for the SCSI mount.
// Computes (UHLIM/2)/divisor as a two-step 32-bit-by-16-bit long division;
// a ZERO quotient is not accepted -> error 243B, abort mount.
uint32 N   = UHLIM >> 1;                     // 037445 SAD ZIN SHR 1  (122072>>1 = 61036)
store_double(df, /*,B*/017, N);              // 037446 STD ,B 17      (hi=,B17 lo=,B20)

word divisor = df[/*,B*/011] & 7;            // 037447 LDA ,B 11 ; 037450 AND 111, which reads [037561] = 7  (-> 1)
if (divisor == 0) divisor = 8;               // 037451 COPY SA DT ; 037452 JAF 2 ; 037453 SAT 10

// two-step long division: high word then (remainder:low word)
word q_hi = rdiv16(/*AD*/ 0,       N_hi(N), divisor);  // 037454-037460 RDIV #1 -> ,B 13
word q_lo = rdiv16(/*AD*/ rem_hi,  N_lo(N), divisor);  // 037461-037464 RDIV #2 -> ,B 14
uint32 quotient = (q_hi << 16) | q_lo;       // 037465 LDD ,B 13

if (quotient == 0)                           // 037467 SKP IF DD EQL 0
    return error(243B);                      // 037471 LDA 71 -> STA ,B 2, abort (block 0 never read)

// else fall through: continue mount, read the directory master (block 0)
```

For this disc: `N = 61036`, `divisor = 1`, so the quotient is 61036.

---

## 5. What an emulated ND-100 must do in RDIV

`RDIV` with `A=0, D=0xEE6C (167154 octal), T=1` must give `A = 0xEE6C (61036)` and `D = 0`. The quotient is larger than
32767, but that is not an overflow: the microcode tests the high word of the dividend against the divisor, and not the
quotient against 32768. If the emulator sets Z and returns without writing A, `,B 14` stays 0, the quotient is 0 and the mount stops
with 243B. The microcode, also for a real overflow, is in
[scsi-control-record-and-mount-math.md](scsi-control-record-and-mount-math.md) section 5.

With **divisor 0**, `RDIV ST` (opcode 141660) is an overflow: no quotient is written and Z is set. A, D and T were unchanged with `A=0, D=0xEE6C, T=0` in a
microcode emulator (STS = 010010 octal).

With a right `RDIV` the disc mounts (seen on the RetroCore emulator):

```
@ENTER-DIRECTORY,,DISC-SCSI-1,0
@DIR
DIR INDEX 0 : DISC-SCSI-1 UNIT 0 ** 125 Mb ** : PACK-ONE
      (MAIN AND DEFAULT DIRECTORY)
      3075 PAGES UNRESERVED AND 10164 PAGES UNUSED OUT OF 61036 PAGES
      MAXIMUM UNUSED CONTIGUOUS AREA ON DIRECTORY 4595 PAGES
```

`61036 PAGES` = `UHLIM/2`, the quotient of the division.

---

## 6. The code behind each step

Each stage is described with disassembly, pseudo-C and a README under
`../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/`.

| Stage | Role in the mount |
|-------|-------------------|
| [ENTER-DIRECTORY](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/ENTER-DIRECTORY) | top-level directory enter/mount entry |
| [COLDE-CONNECT](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/COLDE-CONNECT) | cold directory connect |
| [ENDIR-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/ENDIR-COMPLETE) | ENDIR mount flow |
| [CHDSI-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/CHDSI-COMPLETE) | change/check directory state |
| [RXDIR-CACHE-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/RXDIR-CACHE-COMPLETE) | directory-block read/cache (block 0) |
| [NAMEWALK-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/NAMEWALK-COMPLETE) | directory name walk |
| [SCSI-DISKLAYER-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/SCSI-DISKLAYER-COMPLETE) | SCSI disk layer |
| [SCSI-DRIVER-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/SCSI-DRIVER-COMPLETE) | SCSI driver |
| [FUNCTION-42-RETURN](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/FUNCTION-42-RETURN) | function-42 control-record connect return |
| [SCSDISK-TRANSFER](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/SCSDISK-TRANSFER) | SCSI disk transfer |
| [RCBLO](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/RCBLO) | read control block |
| [PRSRV-124B](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/PRSRV-124B) | reserve (MON 124) path |
| [RESERVE-LEAV2-ERRORS-COMPLETE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/RESERVE-LEAV2-ERRORS-COMPLETE) | reserve/leave error paths |
| [SMD-DRIVER-BASELINE](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/SMD-DRIVER-BASELINE) | SMD driver, for comparison |

---

## 7. DNZ on a 32-bit floating point CPU

For those who compare instruction results: the ND-120 is a 32-bit floating point CPU, and its microcode gives for `DNZ` (opcode 152375) with
`A=040370, D=001064` (octal), STS=0 the result **A=000403, D=172016, Z=1** (six right shifts of the mantissa, then A and D are packed).
Seen in an ND-120 microcode emulator. It is not valid for an ND-100 with 48-bit floating point, where the
result of this `DNZ` is not known here.

---

## 8. Other reference facts

**File system routine addresses, SINTRAN L07** (octal, from
`SINTRAN/NPL-SOURCE/SYMBOLS/L07/FILSYS-SYMBOLS.SYMB.TXT`):

| Routine | Octal | Hex | Role |
|---|---|---|---|
| ENDIR | 140176 | 0xC07E | enter-directory worker |
| COLDE | 132072 | 0xB43A | cold-enter directory |
| XCOLD | 132060 | 0xB430 | cold-enter variant |
| DCOLD | 132070 | 0xB438 | cold-enter variant |
| GDIRE | 131732 | 0xB3DA | get directory entry |
| CHDSI | 037763 | 0x3FF3 | check directory information |
| WXDIR | 037702 | 0x3FC2 | write directory block 0 |
| RXDIR | 037643 | 0x3FA3 | read directory block 0 |
| RCBLO | 035766 | 0x3BF6 | read disc block |

**The last `WCONT=5` of a SCSI operation is not a request for a transfer.** In
`SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DRIV.NPL` the interrupt handler clears `SCCCW` on entry
(line 139) and ends with `5\/SCCCW; T:=HDEV+WCONT; *IOXT` followed by `GO SCWTI` (line 187):
enable interrupt plus active, then wait. With no transfer pending, `SCCCW` is 0 and the value
written is 5. With an input data phase, `SCCCW` is 140 octal (line 710) and the value is 145 octal
(0x65). An emulated controller must not raise an interrupt for the bare 5 when the SCSI chip has
nothing to report.

**REQUEST SENSE after a device reset** (taken from a trace that is not in this repository):
`70 00 06 00 00 00 00 0A 00 00 00 00 29 00 00 00 00 00` - sense key 6, unit attention, code 29 hex.

---

## 9. See also

- Control-record decode, the size check and RDIV: [scsi-control-record-and-mount-math.md](scsi-control-record-and-mount-math.md)
- Last-block physical field spec + parameter block: [scsi-disk-format.md](scsi-disk-format.md)
- Control-record connect + raw-vs-usable reconcile: [../../Filesystem/code-logic/scsi-mount-geometry.md](../../Filesystem/code-logic/scsi-mount-geometry.md)
- Carves: `../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/`
- Geometry routine disassembly: `../../../tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/006-S3FS/006-S3FS.asm`
- ND-100 RDIV manual reference: `Reference-Manuals/ND-06.014.2A EN ND-100 Reference Manual.md` (RDIV section)

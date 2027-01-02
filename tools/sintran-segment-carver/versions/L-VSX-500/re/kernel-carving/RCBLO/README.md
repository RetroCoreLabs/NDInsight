# RCBLO: the disc-cache block manager, and the read of page 0 when a directory is entered

**`RCBLO = 035766B`** (SINTRAN III VSX/500 **L07**, segment
`006-S3FS`, load base **26000B**) is the disc-buffer-cache routine that turns a
file-system "read page 0" request into a device transfer. This page follows the call from `@ENTER-DIRECTORY` down to the
device dispatch `JPL I ,B 10`, where
[`enter-directory.md`](../../../../../../../SINTRAN/Filesystem/code-logic/enter-directory.md)
section 4.2 ends, and explains (section 4) a division in the SCSI mount with a quotient above 32767 on larger discs, so the mount depends
on what the CPU does then.

**Evidence grades.** VERIFIED = re-read from the carved `006-S3FS.bin` bytes
(offsets reproduced with dd/python; byte offset = `(addr - 26000B)*2` decimal).
INFERRED = reasoned from bytes + architecture, not one decisive instruction.
OPEN = crosses into a resident part not read here, or depends on runtime state.

All addresses/values are **octal**. Disassembly:
[`RCBLO.ASM`](RCBLO.ASM); pseudo-code: [`RCBLO.pseudo.c`](RCBLO.pseudo.c).

---

## 0. RCBLO is in 006-S3FS

Many segments have non-zero bytes at `035766B`
(116/117-S3ERWD, 104/105-S3NKSE, 070/071-S3SM, 065/066-SIPIT, ...).
**RCBLO's body is in `006-S3FS`**, proven by sibling coherence:

- `035766B` opens with `021066 STD I 66` - a real link-saving routine prologue,
  immediately followed by a frame `SAB 17`. VERIFIED byte `021066`.
- Its **siblings are parallel cache routines** at consecutive entries:
  `WBLOC 036221B` (`021116 STD I`), `WCBLO 036357B` (`021114 STD I`),
  `WTAPE 036511B` (`021067 STD I`) - all the same prologue idiom, all
  cache-block writers next to the cache-block reader. VERIFIED (labels +
  bytes from FILSYS-SYMBOLS L07).
- The **cross-references resolve inside 006-S3FS**: RXDIR's literal pointer
  `[037675] = 035766` (RCBLO), CHDSI's `[040143] = 037643` (RXDIR),
  `[040144] = 037101` (GSIZE), RCBLO's own `[036220] = 035240` (CL1DB),
  `[036056] = 037101` (GSIZE). All VERIFIED by dd.

What IS bound at run time to another resident segment is the **dispatch
target** `datafield word ,X 14`, not RCBLO itself (Section 3).

---

## 1. The call chain

Every edge below is byte-verified except the final `,X 14 -> SCSDISK -> SCLLD`
hop, which is a runtime pointer binding (INFERRED from NPL, see Section 3).

```
@ENTER-DIRECTORY ,,DISC-SCSI-1,0
   |  (command interpreter, upstream segment)
   v
ENDIR 140176B                                         [006-S3FS]
   |  140402: JPL I 33 -> [140435]=037763
   v
CHDSI 37763B  check/enter directory                   [006-S3FS]
   |  040000: JPL I 143 -> [040143]=037643            (read page-0 ext-info)
   |  040023: JPL I 121 -> [040144]=037101  GSIZE      (in-core size, no I/O)
   v
RXDIR 37643B  read page-0 ext-info via cache          [006-S3FS]
   |  037651: RADD CLD 0 DD           (block number := 0)
   |  037652: JPL I 23 -> [037675]=035766
   v
RCBLO 35766B  reserve/read cache block 0              [006-S3FS]
   |  035773: JPL I 63 -> [036056]=037101  GSIZE       (in-core size, no I/O)
   |  cache search 036031-036042  (HIT -> success, no read)
   |  036100: LDX ,B 11 ; 036101: LDA ,X 14 ; 036102: STA ,B 10
   |  036135 / 036142 / 036167 / 036174:  JPL I ,B 10  (RUNTIME target = ,X 14)
   v
SCSDISK  "level-11 SCSI disk transfer"   fn 0=READ ... 42=READ FORMAT
   |     (resident driver segment - NOT carved in 006-S3FS)
   v
SCLLD 67160B   enqueue work: INITO -> SCWAQ           (only entry to the driver)
   v
SCINT / SELEC  NCR 5386 command sequence on the IOX bus
```

`enter-directory.md` describes the part down to `RCBLO`'s
`JPL I ,B 10`, and the SCSI-driver notes the part from `SCLLD` down. They meet in the
datafield transfer pointer `,X 14`.

---

## 2. What RCBLO does (fields, function code, block arithmetic)

VERIFIED from the bytes (see [`RCBLO.ASM`](RCBLO.ASM) for the annotated listing):

1. **Prologue** (035766-035774): save link, build frame, call the resident
   reserve/prologue `003752B`, then call **GSIZE 037101B**. `[036056]=037101`
   is VERIFIED - RCBLO's prologue really does invoke GSIZE. GSIZE reads the
   **in-core disk-parameter tables** (helpers `050124/050220/050223B`, bounds
   check to error `174B`) and computes a size with `RMPY` (037134); it issues
   **no device transfer** (no `JPL I ,B` dispatch anywhere in GSIZE). VERIFIED.

2. **Cache search** (036005-036042): the requested 32-bit block number (from
   `,B 6`, set by RXDIR to **0**) is compared against a candidate buffer's
   stored `block-hi ,X 5` / `block-lo ,X 6` / `device ,X 12`. On a full match
   it is a **HIT** (036043-036053) and RCBLO returns the cached buffer with
   **no device read**.

3. **Transfer dispatch** (036100-036174) on a miss:
   - `LDX ,B 11` (unit descriptor), `LDA ,X 14` (**transfer function pointer**),
     `STA ,B 10`. VERIFIED - this is the datafield word 14 the driver hangs off.
   - Four dispatch sites `135410 JPL I ,B 10` each build a device **function
     code** from the operation code in `,B 12`:
     - 036135: `fn = (op & 065) + 066`  (primary transfer / READ)
     - 036142: `fn = (op & 054) + 063`  (alternate)
     - 036167: `fn = (op & 032) + 066`
     - 036174: `fn = (op & 022) + 063`
     The exact op-code value in `,B 12` at mount time is a **runtime input**, so
     which numeric SCSI function each site emits is INFERRED, not byte-fixed.
   - `036177` is the error epilogue: it releases the buffer via **CL1DB
     (`[036220]=035240`, VERIFIED)** and returns the error up to RXDIR.

4. **DMA count / memory address / page->LBA:** RCBLO passes the **block number**
   and buffer to the driver; it does **not** compute the SCSI LBA or the byte
   count itself. Those are derived inside the driver from READ CAPACITY via the
   `SUSI1/2/3` shift instructions. So the page(2048B)->block(1024B) conversion
   is a **driver** concern, not an RCBLO concern.

---

## 3. The dispatch target `,X 14` is set at run time

`036101 LDA ,X 14` loads a **runtime pointer** that device configuration binds
to the driver serving `DISC-SCSI-1`. For a SCSI disk that is **SCSDISK**, the
"LEVEL 11 ROUTINE TO PERFORM TRANSFERS ON SCSI DISKS"
(`SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL`, function table: 0=READ, 1=WRITE,
4=SEEK, 42=READ FORMAT/read control record, 75=INQUIRY). SCSDISK enqueues work
through **SCLLD** (`INITO -> SCWAQ`). The pointer VALUE is not in the static
`006-S3FS` bytes, and SCSDISK/SCLLD are in a resident driver segment -
so this hop is INFERRED (NPL logic) / OPEN (L bytes).

---

## 4. The geometry division in a SCSI mount, and RDIV with a large quotient

The SCSI mount runs a geometry check of the form `(UHLIM/2)/divisor` with the
ND-100 `RDIV` (141600) instruction, then tests the quotient with
`SKP IF DD EQL 0`. On a disc with `UHLIM/2 = 61036` and `divisor = 1` (T=1) the quotient
is 61036, more than a signed 16-bit number can hold. UHLIM was 122072.

- **What the ND-100 does:** it writes `A = 61036` and `D = 0`. The microcode (ND-100 and ND-110 listings, label `RDIV2`) calls it an
  overflow only when the high word of the dividend is not smaller than the divisor; here it is 0 against 1. Details:
  [scsi-control-record-and-mount-math.md](../../../../../../../SINTRAN/Devices/SCSI/scsi-control-record-and-mount-math.md), section 5.
- **What SINTRAN needs:** the quotient. An emulator that takes a quotient above 32767 as an overflow and leaves A and D untouched gives
  a **zero quotient** at `SKP IF DD EQL 0`, and the mount stops with error
  **243B before block 0 is read**: the disc sees INQUIRY, READ CAPACITY, one READ(6)
  of the last block, and nothing more.
- With the right `RDIV`, `@ENTER-DIRECTORY,,DISC-SCSI-1,0` mounts, and
  `@DIR` shows `DISC-SCSI-1 UNIT 0 ** 125 Mb ** : PACK-ONE ... OUT OF 61036 PAGES`
  (seen on the RetroCore emulator). **61036 = UHLIM/2**, the quotient of that division.

The division is in `006-S3FS` at 037445B-037472B (routine `GSSIZ`): two `RDIV ST` (141660), at 037457B and 037463B; the second gives the large quotient. The
quotient is tested at 037466B-037467B, and `LDA 71` at 037471B loads 000243 from 037562B.

### 4a. The read of the last block is function 42 (control record), not page 0

INQUIRY -> READ CAPACITY -> READ(6) of the last LBA (129311 on that disc) is a
**function-42 "READ FORMAT" operation**: `IP-P2-SCSI-DISK.NPL` 057170
`*LDDTX 10 % ADDRESS OF CONTROLL RECORD`, then FINEX (057261+) validates it
(XOR loop, `NPART`, `L<=2 OR L>NCOPA` guard) and sets `UHLIM`. This is disc
**initialization / geometry discovery**, a **separate operation** that runs
**before** `CHDSI` reads block 0. VERIFIED (NPL logic), and a trace of the disc layer agreed
(control record NPART=8, XOR=0, UHLIM set, T:=0 success).

### 4b. Work enters the driver only through SCLLD

`SCLLD -> INITO -> SCWAQ` is the only way in. An empty SCWAQ after the control-record read therefore means that
RCBLO's `JPL I ,B 10` for block 0 did not run.

### 4c. Ways RCBLO can return without a device transfer

All of these return before 036135 `JPL I ,B 10`:
- a failed GSIZE call in the prologue (035773-035774);
- the geometry check at 036103-036117 (`SAA 100B` error);
- a cache HIT (036043-036053), which returns the cached buffer.

A bad page-0 checksum is different: there CHDSI writes the page back through WXDIR (`enter-directory.md` 5.3), so a WRITE is seen.

### 4d. Page size and block size

A file-system page = 1024 words = 2048 bytes; a SCSI block = 1024 bytes, so page 0 = two SCSI blocks. With
`blockSize=1024` the driver's `SUSI1/2/3` shifts come out as `SAD 0` (no shift).

---

## 5. Summary

| # | Claim | Grade |
|---|-------|---------|
| 1 | RCBLO body is in `006-S3FS` (siblings WBLOC/WCBLO/WTAPE, cross-refs resolve) | VERIFIED |
| 2 | `RCBLO 035766B` entry `021066 STD I 66`; dispatches `135410 JPL I ,B 10` at 036135/036142/036167/036174 | VERIFIED (dd) |
| 3 | RXDIR->RCBLO `[037675]=035766`; CHDSI->RXDIR `[040143]=037643`; RCBLO prologue->GSIZE `[036056]=037101`; error->CL1DB `[036220]=035240` | VERIFIED (dd) |
| 4 | `,X 14` = datafield transfer pointer; `036101 LDA ,X 14 ; 036102 STA ,B 10` feeds the four dispatches | VERIFIED |
| 5 | GSIZE 037101B reads in-core parameter tables + `RMPY`; no device transfer | VERIFIED |
| 6 | Dispatch target `,X 14` -> SCSDISK -> SCLLD (INITO/SCWAQ) | INFERRED (NPL) / OPEN (L bytes: runtime pointer, foreign segment) |
| 7 | The READ(6) of the last block is function 42 (READ FORMAT / control record), a separate operation before CHDSI | VERIFIED (NPL logic + disc-layer trace) |
| 8 | The mount divides `(UHLIM/2)/divisor` with RDIV and needs the quotient also when it is above 32767 | VERIFIED (bytes, 037445B-037472B); the numbers seen on an emulator |
**Sources.** Carved `006-S3FS` SINTRAN L07 bytes (`RCBLO 035766B`,
`WBLOC 036221B`, `WCBLO 036357B`, `WTAPE 036511B`, `GSIZE 037101B`,
`RXDIR 037643B`, `CHDSI 37763B`, `CL1DB 035240B`), load base 26000B,
`sha256(006-S3FS.bin)=b4a563d0...`; symbols `SINTRAN/NPL-SOURCE/SYMBOLS/L07/
FILSYS-SYMBOLS.SYMB.TXT`; driver logic (different revision, INFERRED)
`SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL` (function 42 / control record,
SCSDISK) and `IP-P2-SCSI-DRIV.NPL` (SCLLD).

## See also
- [`enter-directory.md`](../../../../../../../SINTRAN/Filesystem/code-logic/enter-directory.md) - the whole mount, step by step.
- [`scsi-mount-geometry.md`](../../../../../../../SINTRAN/Filesystem/code-logic/scsi-mount-geometry.md) - the control record in the last block.
- [`DEBUG-scsi-enter-directory.md`](../../../../../../../SINTRAN/Filesystem/DEBUG-scsi-enter-directory.md) - error 243B and the accounting file.

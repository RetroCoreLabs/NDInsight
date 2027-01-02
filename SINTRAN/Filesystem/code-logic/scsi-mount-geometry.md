# Mounting a SCSI disc: why SINTRAN reads the last block first, then block 0

On `@ENTER-DIRECTORY,,DISC-SCSI-1,0` the SCSI commands are **INQUIRY -> READ CAPACITY -> READ(6) of the last block**, and then the read of
block 0. The last block holds the **control record**; the driver reads it to learn the size and the partitions of the disc. This page
shows where each read comes from, and what a disc and its controller must do. The whole mount:
[SCSI-ENTER-DIRECTORY-COMPLETE.md](../../Devices/SCSI/SCSI-ENTER-DIRECTORY-COMPLETE.md).

If the commands stop after the last block, the last block is not the problem. SINTRAN then divides the disc size with `RDIV`, and gives error
243B if the quotient is 0; see [`../DEBUG-scsi-enter-directory.md`](../DEBUG-scsi-enter-directory.md) section 1.

**Evidence grades**

- **VERIFIED** - proven from the carved SINTRAN L07 bytes of `006-S3FS` (load base **26000B**), the NPL source where it says so, or
  arithmetic.
- **INFERRED** - strong reasoning from the bytes + architecture, not one decisive
  instruction.
- **OPEN** - not known.

ND addresses are **octal**; SCSI LBAs and block counts are **hex/decimal** as
marked. The example disc has 129312 blocks of 1024 bytes. Listing:
[`006-S3FS.asm`](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/006-S3FS/006-S3FS.asm);
instructions:
[`ND100-INSTRUCTION-SEMANTICS.md`](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/instruction-semantics/ND100-INSTRUCTION-SEMANTICS.md).

---

## 1. The directory read is block 0

VERIFIED from `006-S3FS`. `CHDSI` (37763B) is the enter/validate worker; its first
disk access is `RXDIR` (37643B), reached through the literal pointer at 040143:

```
037777  146037   RADD SB DX
040000  135143   JPL I 143      ; -> [040143]=037643  RXDIR   (read page 0)
040001  124134   JMP 134        ; RXDIR error exit
040002  170401   SAA 1          ; begin 8-word checksum loop over block-0 ext-info
...
040022  050401   LDT ,B 1
040023  135121   JPL I 121      ; -> [040144]=037101  GSIZE   (get configured size)
...
040027  026006   LDD ,X 6       ; DD = stored capacity (block-0 words 6-7)
040030  140065   SKP IF DA EQL ST   ; compare vs GSIZE-derived geometry (hi word)
040032  142041   SKP IF DD UEQ SL   ; (lo word)
```

`RXDIR` sets the block number to **0** and calls the page-cache reader `RCBLO`:

```
037650  146105   RADD CLD 0 DA
037651  146101   RADD CLD 0 DD  ; 32-bit block number = 0
037652  135023   JPL I 23       ; -> [037675]=035766  RCBLO  (reserve/read block 0)
```

So the mount's directory read is **block 0 -> LBA 0**. The capacity
compare at 040027-040032 uses `GSIZE` (37101B), which reads an **in-core**
disk-parameter table (helpers at 50124B/50220B/50223B/50226B are parameter
getters with a bounds check to error `174`, not disk transfers).

Nothing on the path `ENDIR/CHDSI/RXDIR/GSIZE` reads the last block. That read comes earlier.

---

## 2. INQUIRY and READ CAPACITY

The SCSI driver's command builder is in this same segment (`SCSID` 62217B,
`SCDTS` 62107B, `SCSI1` 46530B, `SCSI2` 46661B; datafield offsets `SUSI1..3`=24/25/26B,
`SURSZ`=41B, `SUTYP`=23B, `SMBP1/2`=42/43B). The first step of
function 42 is INQUIRY and then, for a direct-access
device, READ CAPACITY (`SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL`, INQUI, 062215+):

```
062273   22400            % READ CAPACITY
062357   *LDDTX 20        % read bytes 4-7 (block length) ...
062365   A:=D=:SURSZ      % ... -> SURSZ (block size); the last-LBA at offset 0
                          %     is NOT stored
062460   ... =:SUSI1 ... =:SUSI3   % build shift instructions, then
062506   IF 77/\ABFUN=42 GO RCAFI  % finish init and return
```

This step keeps only the **block size** and the shift
instructions. VERIFIED (NPL) / INFERRED for L07, because NPL is a
different revision.

The CDB address field is built by `CACOB` from the caller's amount/address via the
`SUSI1` shift (`IP-P2-SCSI-DISK.NPL` 063477 `ABPA2; T:=SUSI1; *EXR ST`). With
`blockSize = 1024` the driver's record base is also 1024 bytes
(`062425 X:=12` = log2 1024), so the address shift is **0** and the SCSI LBA equals
the ND block address the caller passed.

---

## 3. The last block: the control record

After INQUIRY and READ CAPACITY, function 42 (bit `3SF42` in the function word) reads one block at the address of the **control record**, which is
the last block of the disc (`IP-P2-SCSI-DISK.NPL`):

```
057161   IF X.SCOCW BIT 3SF42 THEN
057164      177700/\X.ABFUN=:X.ABFUN; L:=X      % INDICATE READ
057170      T:=X.MEMA1; X:=X.MEMA2; *LDDTX 10   % ADDRESS OF CONTROLL RECORD
057173      AD=:L.ABPA2; 0=:X.ABP31; 1=:X.ABP32
```

When the read is done (FINEX, 057261+) the driver checks the record (the XOR of its words must be 0, and the number of partitions must be more than 2 and
not above `NCOPA`; if not, the error is `NOCRC`, "no control record"), moves the partition table to its
buffer area, and sets `UHLIM`, the size of the data area. VERIFIED (NPL).

Seen on an emulated disc of 898 cylinders x 8 heads x 18 sectors: 129312 blocks x
1024 B = 132,415,488 B = **64656 ND pages** of 2048 B. READ CAPACITY answers the last LBA, 129311 =
`0x1F91F`, and the READ(6) goes to just that block. The fields of the record:
[`../../Devices/SCSI/scsi-control-record-and-mount-math.md`](../../Devices/SCSI/scsi-control-record-and-mount-math.md).

`ENDIR` reserves the unit with `MON 124` (140252B, `ForceReserve`) before it calls
`CHDSI`. That the control-record read starts from the first use of the unit in the resident mass-storage code, and not from `006-S3FS`, is INFERRED; see
[`enter-directory.md`](enter-directory.md) Section 4.2.

---

## 4. Between the control record and block 0

The size from the control record goes through a division in `006-S3FS` (037445B-037472B, two `RDIV` instructions). On the example disc the
quotient is 61036, which does not fit in a signed 16-bit number. That is not an overflow: the microcode of the ND-100 and ND-110 compares the high word of the
dividend with the divisor, and here that is 0 against 1. With a quotient of 0 the
mount ends with error 243B, and block 0 is never read. The bytes are in
[`../DEBUG-scsi-enter-directory.md`](../DEBUG-scsi-enter-directory.md) section 1; what `RDIV` does, also on a real overflow, is in
[`scsi-control-record-and-mount-math.md`](../../Devices/SCSI/scsi-control-record-and-mount-math.md) section 5.

---

## 5. What an emulated disc and controller must do to reach block 0

| # | Requirement | Basis |
|---|-------------|-------|
| 1 | `READ CAPACITY` reports `lastLBA = total_blocks - 1`, and a `blockSize` that is a power of two (1024) | VERIFIED (NPL) |
| 2 | `total_blocks` even, so that the disc is a whole number of 2048-byte ND pages | INFERRED |
| 3 | The block at `LBA = lastLBA` can be read and holds a valid control record | VERIFIED (NPL) |
| 4 | The size reported matches the real length of the disc image | INFERRED |
| 5 | The controller gives the ND-100 the level-11 interrupt when a transfer is done, and keeps it until it is acknowledged; reading the status must not clear it | INFERRED |
| 6 | `RDIV` gives a quotient from 32768 to 65535 as a valid result: 61036 / 1 = 61036 | VERIFIED (microcode, and the bytes at 037457B-037471B) |

## See also

- [`enter-directory.md`](enter-directory.md) - the block-0 part of the mount
  (`ENDIR`/`CHDSI`/`RXDIR`/`RCBLO`).
- [`../DEBUG-scsi-enter-directory.md`](../DEBUG-scsi-enter-directory.md) - error 243B and the error codes of the SCSI driver.
- [`RCBLO/README.md`](../../../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/RCBLO/README.md) - the page cache, and the chain
  `RCBLO -> ,X 14 -> SCSDISK -> SCLLD`.

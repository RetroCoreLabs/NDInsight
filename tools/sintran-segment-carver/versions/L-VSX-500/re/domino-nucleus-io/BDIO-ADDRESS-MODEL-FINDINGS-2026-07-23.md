# The BDIO record: how SINTRAN addresses memory and disc for a DOMINO SCSI transfer

SINTRAN L07 asks a DOMINO SCSI controller (DIOC) to move blocks with a BDIO record. This page says what its memory
address and its disc address mean, so that a controller (or an emulated one) can carry out the transfer.

Evidence tags: [V] byte-verified, [I] inference, [OPEN] unresolved.
The record itself is described in `BDIO-DOMINO-DRIVER-CARVE.md`
(017-S3SMPIT = 026-S3IMPIT, load base 032000B).

---

## 1. The BDIO record IS an ABSTrans (ABSolute TRansfer) message  [V]

- The record is marked with `DSOW1 = 1` = "abstrans message marker"
- The carve marks the record with `DSOW1 = 1` = "abstrans message marker"
  (MBUILD 073734-073735, `BDIO-DOMINO-DRIVER-CARVE.md` record table).  [V]
- The field roles match the ABSTrans queue-element layout documented in
  `Reference-Manuals/ND-820023-1-EN SINTRAN III-VSX System Documentation.md`
  (Disk I/O, "Page 126/127"; ND-500 swapper section).
- ABFUN / MEMA1 / ABP21 / ABP31 line up field-for-field.

Field mapping (carve name -> ABSTrans name -> role):

| carve (msg rel word, decimal) | ABSTrans (ND-820023) | role |
|---|---|---|
| DSCMD  (10)     | ABFUN | function 166B read / 167B write / 213B compare [V] |
| DMYAD  (20-21)  | MEMA1 (24-bit init memory address) | DOMINO memory byte address, bit 31 set [V] |
| DSTBL  (18-19)  | ABP21 (ABSTrans parameter 2) | media / disk address: a 2KB-page index [V path, I unit] |
| DNRPG  (24-25)  | ABP31 (ABSTrans parameter 3) | number of pages [V] |

Producer offsets in the caller's queue-DF (QUDF):
`ABFUN=14 MEMAD=15-16 ABPA2=17-20 ABP31=21` (carve section, QUDF layout).  [V]

---

## 2. Memory address (DMYAD / ADRZERO)

The DCNVA rule (byte-verified, `SINTRAN/CARVING-HANDOFF.md` section 1.9 and the BDIO carve):

```
DMYAD = ((word_addr - (ADRZERO << 10)) << 1) | bit31
```

where `ADRZERO` is the ND-100 PAGE number of the first MPM page
(`N500D = 051767` [SYMBOL-2], `ADRZE = +60` [SYMBOL-1]; N500M fn 40B DEFM
writes it - `Installation/OS/versions/SINTRAN-L.md`).

Because the MPM window base byte address is `mpmStart = ADRZERO * 2048`, the
ADRZERO term cancels:

```
DMYAD & 0x7FFFFFFF = (word_addr - ADRZERO*1024) * 2 = window-relative BYTE offset
=>  MPM physical byte = mpmStart + (DMYAD & 0x7FFFFFFF)
```

So the controller does NOT need ADRZERO's value: it strips bit 31 and adds the start of the
MPM window it is attached to. This is algebra on the [V] DCNVA rule. Example: with the window at
0x00420000, `ADRZERO = 0x420000 / 2048 = 004100B (2112 decimal)`.

---

## 3. Disc address (DSTBL / ABP21): a logical 2KB-page index

`DSTBL` is the ABSTrans caller's media address copied VERBATIM
(no scaling) by both param copiers `GAPFU 000744B` / `GAPFD 034006B`
(`LDD I,B 2 / STD ,X 17`) and then by MBUILD; and the DOMINO
`BDMTR` path SKIPS the `TOSECT` geometry conversion the SMD path
uses. So SINTRAN hands the controller a LOGICAL address unchanged [V, see `QUDF-ABPA2-PRODUCER-CARVE-2026-07-23.md`].
On a device whose whole world is 2KB pages that is a 2KB-page/block index [I, strong]:

- disk byte offset = `DSTBL * 2048`
- transfer length = `DNRPG * 2048` bytes

What supports the unit:

- A DOMINO block = 2048 bytes; the whole pool / directory / image system is in
  2-Kbyte pages ("The page size is 2 Kbytes"; "Disk capacities in number of
  2 Kbyte pages"; pool extents in 2048-byte blocks -
  `Reference-Manuals/500/ND-814009-1-EN DOMINO SCSI Operator Guide.md`;
  "A block has 2048 bytes" - DOMINO software guide image format).  [V]
- DNRPG (ABP31) is explicitly the NUMBER OF PAGES, and the memory-side transfer
  is `DNRPG * 1024 words = DNRPG * 2048 bytes`.  [V]

What the manual leaves open: it labels ABP21 only as "ABSTrans parameter 2 / media address" and does
not state its unit for DOMINO SCSI. The SMD-disk path in the same document (`ND-820023-1-EN`) addresses the
disk in SECTORS: `DBLOC` = "Number of sectors (words) to transfer",
`DKFUN` = "...most significant bits of disk address", `SECTP` = "sectors in
page". A captured record for a read of a known file page would settle it.

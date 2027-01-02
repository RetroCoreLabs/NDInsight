# SCSI disc open: the read of the last block, and what SINTRAN does with it

When a SCSI disc is taken into use, SINTRAN III reads the last block of the disc before anything else. This page follows that
read: where the block address comes from, how the block is checked, what is taken out of it, and where it is stored. It is read from
an instruction and register trace of `@ENTER-DIRECTORY,,DISC-SCSI-1,0` on **SINTRAN III VSX/500 version K** on an emulator (the
trace is not in this repository). The same structure on the disc is described in [scsi-disk-format.md](scsi-disk-format.md)
section 4, and the whole mount in [SCSI-ENTER-DIRECTORY-COMPLETE.md](SCSI-ENTER-DIRECTORY-COMPLETE.md).

Claims are tagged **[VERIFIED]** (read directly from the trace or from the disc bytes) or **[INFERRED]**.

The running code is the K version: the word at `035766` (`135106`) is the one in the carved
`tools/sintran-segment-carver/versions/K-VSX-500/segments/006-S3FS.bin`.

**The disc:** an image of a real ND disc (`SCSI-K.image`), 129,312 SCSI
blocks (LBA 0..129311), 1024-byte sectors (2 sectors = 1 ND page of 1024 words / 2048 bytes),
directory **PACK-ONE**.

Addresses `11xxxx` are in the resident SCSI driver. PC addresses are octal.

---

## 1. In short

SINTRAN issues INQUIRY and **READ CAPACITY**, and then reads **one** block: the
disc's **last physical block** (LBA = the last LBA that READ CAPACITY reported). Those 1024 bytes are a
**data structure with a checksum**: a **SINTRAN disc area table** (the SCSI control record).
It is never executed as code. SINTRAN checks it, and copies the table of areas into the device datafield.
After that, in a mount that works, the directory master (block 0) is read.

The last block is an ordinary host data block. SCSI drives keep their own defect data internally
(obtained with the `READ DEFECT DATA` command), not in the data area.

---

## 2. Which block, and why that block — [VERIFIED]

- READ CAPACITY answers with block size 1024 and last LBA 129311. The controller
  puts the 8-byte reply `00 01 F9 1F 00 00 04 00` (last LBA = `0x0001F91F` = 129311, block size
  `0x400` = 1024) into ND memory by DMA, at `0x8C4E..0x8C52`.
- No CPU instruction stores the value `0xF91F` (`174437`&#8323;) before the read is built. It reaches memory
  **only by the READ CAPACITY DMA**.
- At PC `114504`–`114530` the resident SCSI driver **loads that value back out of the response
  buffer** (low word `D=174437` = `0xF91F`, high word `A=000001`) and packs the double-word disc
  address `0x0001F91F` = 129311 into the READ_6 CDB (`STDTX`/`STATX`), with length `002000`&#8323;
  = 1024.
- The command is `READ_6` (0x08), lba=129311, 1 block, 1024 bytes. The CDB LBA bytes
  `01 F9 1F` are **byte-identical** to the READ CAPACITY reply's lastLBA field.

**Conclusion:** SINTRAN deliberately reads **the last block reported by READ CAPACITY**. The address is **not computed**
from anything else, and it is not a translated block 0.

---

## 3. The block is a SINTRAN disk area/layout structure — [VERIFIED decode]

The 1024 data bytes go by DMA to physical address `0x03FE00..0x040200` (WHMAR=`0x0003`, WLMAR=`0xFE00`,
WTC2=`0x04` WTCL=`0x00` = 1024). Content (first 32 bytes) and decode
as big-endian 16-bit words:

```
08 00 54 D9 80 00 00 00 00 00 00 00 00 01 DC D8 C0 00 00 00 00 01 F9 1F 00 00 00 01 C0 00 00 00
```

| word | octal    | value  | meaning (interpretation) |
|------|----------|--------|--------------------------|
| w0   | 004000   | 2048   | high byte 8 = number of partitions, NPART, by the driver source (`IP-P2-SCSI-DISK.NPL`) |
| w1   | 052331   | 0x54D9 | identifier (meaning not known) |
| w2   | 100000   | 0x8000 | area-descriptor #0 flag (bit15) |
| w6:w7| —        | 122072 | area #0 size = usable blocks (61036 pages × 2) |
| w8   | 140000   | 0xC000 | area-descriptor #1 flag (bit15+bit14) |
| w10:w11| —      | 129311 | area #1 size = physical last LBA |
| w14  | 140000   | 0xC000 | area-descriptor #2 flag |

**The structure is a table of area/partition descriptors** laid out at stride 6 words
(`{flag, ..., size-doubleword}`), preceded by a header (words 0 and 1).

---

## 4. What SINTRAN does with it — [VERIFIED]

### 4a. Whole-block XOR checksum, tested against zero (validation)

Loop at PC `111051`–`111055`, running **512 iterations** (the full 512-word block, buffer virtual
base `0177000` — confirmed because the first `LDATX` returns `004000`&#8323; = `0x0800` = block
word 0):

```
111051  LDATX 0        A := block[X]           (alt page table, T=3)
111052  REXO SA DD     D := D XOR A            (accumulate)
111053  AAX 1          X := X + 1
111054  MIN *-27       decrement counter, skip when zero
111055  JMP *-4        loop
```

Exit test at PC `111056`: `SKP IF DD EQL 0` with **`D=000000`** → the running XOR is zero → the
**checksum PASSES**. (The block carries its own trailing checksum word so the 512 words XOR to 0.)

### 4b. Parse of the area descriptors into the device datafield

Loop at PC `111072`–`111140`. For each descriptor it computes an entry pointer
(`MPY *110`, `LDX 16,B`, `RADD SA DX`), reads the flag word and two double-words from the buffer
(`LDATX 0`, `LDDTX 2`, `LDDTX 4`), and stores them into per-unit datafield slots
(`STA 23,B,X`, `STD 35,B,X`, `STD 61,B,X`). Observed values threaded through the registers match
the decoded table (flag `0x8000` then size `122072`; flag `0xC000` then size `129311`; …).

The loop exits at `111140` (`STDTX 1`) and calls (`111151 JPL I *35`) a
routine at `110132`+ that does further field extraction and equality tests
(`REXO SL DT`, `SKP IF DT EQL 0`, `BSKP …`).

### 4c. It is a data STRUCTURE, not CODE — [VERIFIED]

After the read, **no PC ever falls in the
buffer's virtual range `0177000–0177777`**, and **no `JMP`/`JPL` targets that range**. The block
is read and parsed as data.

### 4d. The parsed values, and what is written to the device datafield — [VERIFIED]

The block is a **SINTRAN disc area / spare-block map**. In the datafield each area is
`{flag (1 word), rangeStart (doubleword), rangeEnd (doubleword)}`; on the disc the last field is a length. From the stores in the parse
loop (datafield base `B = 031707`):

| # | flag | rangeStart | rangeEnd | meaning |
|---|------|-----------|----------|---------|
| 0 | `0x8000` | 0 | **122072** | main **USABLE** area `[0 … 122072)` = 61036 pages (the directory's size) |
| 1 | `0xC000` | 129311 | 129312 | reserved block |
| 2 | `0xC000` | 129310 | 129311 | reserved block |
| 3 | `0xE000` | 129309 | 129310 | reserved block |
| 4 | `0xE000` | 129289 | 129309 | reserved region (20 blocks) |
| 5 | `0xE000` | 129269 | 129289 | reserved region (20 blocks) |
| 6 | `0` | 0 | 0 | empty slot |
| 7 | `0xE000` | 129098 | 129269 | reserved region (171 blocks) |
| 8–11 | `0` | 0 | 0 | empty |

So the last block records one **usable area** `[0, 122072)` plus a set of **reserved/spare regions
at the top of the disc** (`129098 … 129312`).

**Writes to the device datafield** (`B = 031707`), per descriptor index `X`:

| datafield field | absolute address (octal) | store instruction | contents |
|-----------------|--------------------------|-------------------|----------|
| flag array | `031732 + X` | `STA 23,B,X` | `0x8000, 0xC000, 0xC000, 0xE000, …` |
| rangeStart array (doubleword) | `031744 + X` | `STD 35,B,X` | `0, 129311, 129310, 129309, …` |
| rangeEnd array (doubleword) | `031770 + X` | `STD 61,B,X` | `122072, 129312, 129311, 129310, …` |

The derived usable size (`122072` blocks = `61036` pages) matches the directory.

### 4e. The bytes on the disc and in memory — [VERIFIED by byte comparison]

- The bytes at LBA 129311 on the disc are **byte-identical** to the bytes that arrive in ND
  memory (`08 00 54 D9 80 00 00 00 …`).
- The **XOR of all 512 words of the block on the disc = 0**, as in SINTRAN's own check.
- 29 of the 512 words are not zero.

The XOR check is weak. A block where every word is byte-swapped still gives 0, and so does a block with the words in another
order. A lost word is found only if it was not zero, and 483 of the 512 words here are zero. So a good checksum does not prove that a disc image or a
transfer is right.

## 5. What is checked, and what comes next — [VERIFIED]

1. **The checksum must be 0.** PC `111056` `SKP IF DD EQL 0`. The XOR over 512 words includes word 0 (`004000`) and
   word 1 (`052331` = `0x54D9`).
2. **Nothing else was seen to be compared in the trace.** The identifier `0x54D9`, the sizes
   (`122072`/`129311`) and the flags (`0x8000`/`0xC000`) are not tested against a constant
   or against the capacity the drive reported. (The driver source also checks the number of partitions:
   [`../../Filesystem/code-logic/scsi-mount-geometry.md`](../../Filesystem/code-logic/scsi-mount-geometry.md).)
3. **The driver is finished.** PC `111153`–`111201`: the phase field `[B+5]` goes from 3 to 1, and the
   request-queue head `[B+1]` is read. With an empty queue the process goes to `WAIT 0` at PC 027540:

```
111154  LDA 5,B      ; phase = 3
111155  AAA -2       ; -> 1
111156  STA 5,B      ; phase 3 -> 1 (idle)
111157  LDX 1,B      ; X <- [031707+1] = request-queue head
111160  JXZ 21       ; queue head == 0  -> branch to 111201 (start no I/O)
...
111201  JMP I *7     ; return -> 027540 WAIT 0
```

4. **The file system process is woken** (datafield `B=066642`, it goes on at PC `033701`/`032510`). The routines
   `032510`/`032461` in `016-S3SRPIT` unlink the buffer of the finished read and give it back to a free pool.
5. The size check in `006-S3FS` decides whether block 0 is read
   ([scsi-control-record-and-mount-math.md](scsi-control-record-and-mount-math.md)). If it fails, the three commands below are all that the
   disc sees:

| Command | Purpose |
|-----|---------|
| `INQUIRY` (0x12) | device identify. Here the answer starts `00 00 05 01 34 00 00 00`; type 0x00 = direct-access disc |
| `READ CAPACITY` (0x25) | size, last LBA 129311 |
| `READ_6 lba=129311` (0x08) | the last block (area table) |

## 6. The text about the accounting file

When the size check fails, the terminal shows `APPROACHING END OF ACCOUNTING FILE`. That is the text of error 243B, the number the
size check returns; see [`../../Filesystem/DEBUG-scsi-enter-directory.md`](../../Filesystem/DEBUG-scsi-enter-directory.md) section 1. It is
written by the common terminal output routine at PC `057505 LBYT` and `057512 CONOUT`, with the terminal datafield
`B=122200`, on interrupt level 10.

---

## 7. Not known

- The meaning of word 1, `0x54D9`.
- Whether the flags `0x8000`, `0xC000` and `0xE000` are tested anywhere else.
- Which SINTRAN program writes the area table when a disc is formatted or a directory is created, and how it makes the
  checksum.

---

**Related:**
`SINTRAN/Devices/SCSI/SCSI-ENTER-DIRECTORY-COMPLETE.md`,
`SINTRAN/Devices/SCSI/scsi-disk-format.md`,
`SINTRAN/Filesystem/` (create-directory + on-disk format).

# From the disk to memory: one routine followed all the way (L07)

This page follows ONE real SINTRAN III routine through every step, from where its bytes lie on
the disk to where the CPU finds them in memory. Every number is shown with its calculation, and
every step says how it was checked. Where a number can only come from a running machine, the page
says so and gives the formula instead.

Version: SINTRAN III VSX/500 **L07**. Numbers in octal have a `B` suffix or are marked "octal";
plain numbers are decimal.

---

## 0. Words used on this page

| Word | Meaning |
|------|---------|
| word | 16 bits = 2 bytes. The ND-100 addresses memory in words. |
| page | 1024 words (2048 bytes). Disk pages, logical pages and physical pages all use this size. |
| disk block | 512 words (1024 bytes). The kernel counts disk addresses in blocks; 2 blocks = 1 page on these disks. |
| segment | A named piece of SINTRAN (here: the file system) that is kept on the disk and brought into memory page by page. |
| `SEGFIL0` | The file `(SYSTEM)SEGFIL0:DATA` on the system disk. It holds segment file 0, where the system segments live. |
| segment table | A table in memory with one 8-word entry per segment: where it is on the disk, how long it is, where it goes in the logical address space. |
| logical address | The 16-bit address a program uses. The MMU turns it into a physical address through a page table. |
| page table (PIT) | 64 entries, one per logical page (64 x 1024 = 64K words). The ND-100 has 16 of them, numbered 0-17 octal. |
| physical page | A real 1024-word page of memory. |
| core map | SINTRAN's own list, one 4-word entry per physical page: which logical page it holds and its protection bits. |

---

## 1. The routine chosen

**`GFILI`, the file-name resolver of the file system** (it turns a file name into a directory
entry; analysed in
[CARVE-ANSWER-UNQUALIFIED-OPEN-USER-SYSTEM-FALLBACK.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/006-S3FS/CARVE-ANSWER-UNQUALIFIED-OPEN-USER-SYSTEM-FALLBACK.md)).

- Symbol: `GFILI=057173` (octal) in
  [FILSYS-SYMBOLS.SYMB.TXT](../NPL-SOURCE/SYMBOLS/L07/FILSYS-SYMBOLS.SYMB.TXT) line 1219.
- Segment: `S3FS`, segment number **6**, the file system segment.

**Why this one and not `STUPR` or a routine in RPIT.** `STUPR` lives in the MPIT segment
(`S3MPIT`, 35B) and the RPIT routines in `S3RPIT` (47B). Both of those segments have
`MADR = 0` in the segment table (section 3 below): they have no place of their own on the disk.
Their bytes come from the image copies `S3IMPIT` (26B) and `S3IRPIT` (25B), which are copied
into memory at start-up. That adds a copy step this page cannot prove from bytes. `S3FS` has
no such step: each of its pages is read straight from `SEGFIL0` into memory when it is needed.
So it shows the plain chain from disk to memory.

---

## 2. The whole chain in one picture

```
 disk image (SMD0)                SEGFIL0:DATA                 S3FS segment (.bin)
 disk page 1495, word 635   ==    file page 1367, word 635  == segment page 12, word 635
 byte 3063030                     byte 2800886                 byte 25846
          \                              |                              /
           \_____________ same 8 words: 021157 146145 146131 170051 ...
                                         |
                                         v
 segment table entry 6:  LOGAD 000413B  SEGLE 000065B  MADR 002513B  FLAG 000111B
                                         |
                                         v
 logical address 057173B  =  logical page 27B, word 1173B   in page table 4 (FPIT)
                                         |
                                         v
 core map entry for that page: LOGPA = 000427B  ->  PIT RAM word 175056B (entry 27B of PIT 4)
                                         |
                                         v
 physical page  = second word of that PIT entry      <- NEEDS A RUNNING MACHINE
 physical word  = physical page * 1024 + 635
```

```mermaid
flowchart TD
    A["SEGFIL0 page MADR + 12 = 1367<br/>word 635"]:::blue
    B["Segment table entry 6<br/>LOGAD 413B, MADR 2513B"]:::teal
    C["Logical address 057173B<br/>page 27B of PIT 4, word 1173B"]:::purple
    D["PIT 4 entry 27B<br/>word 175056B and 175057B"]:::amber
    E["Physical word = page * 1024 + 635<br/>page needs a running machine"]:::red
    A -->|"loaded on page fault"| B
    B -->|"LOGAD bits 5-0 + 12"| C
    C -->|"LOGPA * 2 + 174000B"| D
    D -->|"second word = physical page"| E

    classDef blue fill:#2196F3,stroke:#0D47A1,color:#FFFFFF;
    classDef teal fill:#009688,stroke:#004D40,color:#FFFFFF;
    classDef purple fill:#9C27B0,stroke:#4A148C,color:#FFFFFF;
    classDef amber fill:#FFA726,stroke:#E65100,color:#000000;
    classDef red fill:#F44336,stroke:#B71C1C,color:#FFFFFF;
```

---

## 3. Step 1 - the segment table entry

The segment table entry is 8 words. The field offsets are from the L07 symbol list
([SYMBOL-1-LIST.SYMB.TXT](../NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT): `LOGAD=000002`,
`SEGLE=000003`, `MADR=000004`, `FLAG=000005`, `SGSTA=000006`, `BPAGL=000007`; the same values
are in `FILSYS-SYMBOLS`).

**Where the bytes come from.** Two places, and they agree:

1. The memory dump of the live segment table,
   [segment-table-bank3.bin](../../tools/sintran-segment-carver/versions/L-VSX-500/inputs/segment-table-bank3.bin)
   (1864 bytes, read from physical word `0x3A800` of a booted L07, see
   [EXTRACTING-SEGMENTS.md](../../tools/sintran-segment-carver/EXTRACTING-SEGMENTS.md) section 5).
   Entry N starts at word N x 8, so entry 6 is at byte 6 x 8 x 2 = 96.
2. The on-disk copy `S3ISGT` (segment 27B), which is in `SEGFIL0` at file page 1275.

Entry 6, read big-endian:

| Word | Field | Live dump | Disk copy S3ISGT | Meaning |
|------|-------|-----------|------------------|---------|
| 0 | `SEGLI` | 124030B | 000000B | forward link in SINTRAN's list of segments (live only) |
| 1 | `PRESE` | 124050B | 000000B | backward link (live only) |
| 2 | `LOGAD` | **000413B** | 000413B | page table number and first logical page (section 5) |
| 3 | `SEGLE` | **000065B** = 53 | 000065B | length: 53 pages |
| 4 | `MADR` | **002513B** = 1355 | 002513B | first page of the segment inside its segment file |
| 5 | `FLAG` | **000111B** | 000111B | flag bits; top 3 bits = segment file number |
| 6 | `SGSTA` | 062001B | 062001B | status and protection bits |
| 7 | `BPAGL` | 017520B | 000000B | first core map entry of the pages now in memory (live only) |

The four fields that place the segment (`LOGAD`, `SEGLE`, `MADR`, `FLAG`) and `SGSTA` are the
same in the live table and on the disk. The three link fields are zero on the disk and filled in
only in a running system.

**FLAG 000111B decoded** (bit numbers are octal, from the symbol list): bit 0 `5OK`, bit 3
`5SPRO`, bit 6 `5DEMA` are set. Bit 5 `5FIXC` ("fixed in memory") is **not** set, so the file
system is not kept in memory for good: its pages come and go. Top 3 bits (`FLAG >> 13`) = 0, so
the segment is in **segment file 0**.

**SGSTA 062001B** read with the page-table-entry bit layout
([LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md)
section 5a; symbols `5RPM=16B`, `5FPM=15B`, `5WPM=17B`): bit 14 read permit and bit 13 fetch
permit are set, bit 15 write permit is not; bits 10-9 = 2 (ring 2); bit 0 (`5NCLS`) is set.
So the code may be fetched and read, not written, from ring 2 and up. NOT CHECKED: which source
line copies `SGSTA` into the core map's protection word (`PROTE`) when a page is loaded.

---

## 4. Step 2 - from the segment table to the bytes on the disk

The routine's place inside the segment comes first:

```
segment start (logical)  = 026000B   (S3FS load address, see section 5)
GFILI                    = 057173B
offset inside segment    = 057173B - 026000B = 031173B = 12923 words
page inside segment      = 12923 / 1024 = 12        (12 x 1024 = 12288)
word inside that page    = 12923 - 12288 = 635 = 1173B
```

The kernel's rule for where page P of a segment is on the disk is in `RWSEGM`
([IP-P2-SEGADM.NPL](../NPL-SOURCE/NPL/IP-P2-SEGADM.NPL) lines 1576-1583):
`LOGPA - LOGAD` gives the page inside the segment (line 1579), then
`A+D*CABLPAGE` (line 1581) and the segment file start `BLST` are added. Written out:

```
disk block of page P = DBLST(N) + (MADR + P) * ABLPAGE(N)       N = FLAG >> 13 = 0
```

`DBLST(0)` and `ABLPAGE(0)` were read from the disk copy of the resident data page (`S3IDPIT`,
segment 44B, `SEGFIL0` page 1019, logical start 004000B). Symbols `BLST=004023`, `ABLPA=004461`
(L07 `SYMBOL-1-LIST`/`N500-SYMBOLS`), so they are at words 23B and 461B of that segment:

| Cell | Words read | Value |
|------|-----------|-------|
| `BLST(0)` (double word) | 000000B 000400B | 256 blocks |
| `ABLPAGE(0)` | 000002B | 2 blocks per page |

So for page 12 of `S3FS`:

```
disk block = 256 + (1355 + 12) * 2 = 256 + 2734 = 2990 blocks
disk page  = 2990 / 2              = 1495
inside SEGFIL0: file page = 1495 - 256/2 = 1495 - 128 = 1367  (= MADR + 12)

byte in SEGFIL0     = 1367 * 2048 + 635 * 2 = 2799616 + 1270 = 2800886
byte in disk image  = 1495 * 2048 + 1270    = 3061760 + 1270 = 3063030
byte in 006-S3FS.bin = 12 * 2048 + 1270     = 24576 + 1270   = 25846
```

**Proof against the bytes** (disk image `SMD0-org.IMG` of the nd100x emulator, md5
`03e5397fde72c20dfd3c2d9d5451a51d`; `SEGFIL0:DATA` taken out with `ndtool -x`):

| Where | Byte offset | First 8 words (octal) |
|-------|-------------|-----------------------|
| raw disk image | 3063030 | 021157 146145 146131 170051 135154 010440 044153 146035 |
| `SEGFIL0:DATA` | 2800886 | 021157 146145 146131 170051 135154 010440 044153 146035 (hex `226f cc65 cc59 f029 ...`) |
| [006-S3FS.bin](../../tools/sintran-segment-carver/versions/L-VSX-500/segments/006-S3FS.bin) | 25846 | 021157 146145 146131 170051 135154 010440 044153 146035 |

Three more checks on the same image:

- `SEGFIL0:DATA` is 17453056 bytes = 8522 pages, and it is byte for byte equal to the raw image
  from disk page 128 onwards. So the file starts at disk page 128 = `BLST(0) / ABLPAGE(0)`.
- The whole of `006-S3FS.bin` (108544 bytes = 53 pages) equals raw disk pages 1483 to 1535
  (128 + 1355 = 1483).
- The first word of the segment is 026000B, the load address, as
  [EXTRACTING-SEGMENTS.md](../../tools/sintran-segment-carver/EXTRACTING-SEGMENTS.md) section 4
  says it should be.

---

## 5. Step 3 - from the segment table to the logical address and the page table

**What LOGAD holds.** `LOGAD = 000413B`. It is not a word address. Its low 6 bits are the first
logical page, and bits 9-6 are the page table number:

```
LOGAD            = 000413B = 267
page table       = (267 >> 6) & 17B = 4        (bits 9-6)
first page       =  267 & 77B       = 11 = 13B (bits 5-0)
segment start    = 13B * 1024       = 026000B  (= (LOGAD * 1024) & 177777B, the carve rule)
```

Where this comes from:

- The page fault handler masks `LOGAD` with `1700B` to get the page table part
  (`A/\1700=:D`, IP-P2-SEGADM.NPL line 334) and subtracts it from the faulting page number
  masked with `1777B` (`A:=PNUMB/\1777-D`, line 335). So a "logical page number" in the kernel
  is 10 bits: 4 bits of page table, 6 bits of page.
- The same split holds for every entry checked in the live dump, against the page table column
  of the release notes (`segment-facts.json`):

| Segment | LOGAD | bits 9-6 (PIT) | bits 5-0 (page) | release notes PIT | start |
|---------|-------|----------------|-----------------|-------------------|-------|
| 3 S3CP | 001114B | 11B (SPIT) | 14B | 11 | 030000B |
| 6 S3FS | 000413B | 4 (FPIT) | 13B | 4 | 026000B |
| 23B S3DPIT | 000702B | 7 (DPIT) | 2 | 7 | 004000B |
| 35B S3MPIT | 001215B | 12B (MPIT) | 15B | 12 | 032000B |
| 47B S3RPIT | 001015B | 10B (RPIT) | 15B | 10 | 032000B |

Page table 4 is `FPIT`, the file system page table
([LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md)
section 4). The constant `NFPIT=020000` (L07 symbol list) gives the same number: bits 14-11 of
020000B = 4.

**Which level runs it.** The file system has no interrupt level of its own. File-system monitor
calls run on level 1, in the calling program's context, with `FPIT` put in the level-1 paging
control register as the normal (code) page table
([LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md)
section 3, "the file system?"). That row is read from the NPL source and is marked there as not
checked in the carved bytes.

**The logical address of GFILI and its page table entry:**

```
logical address        = 057173B
logical page           = 057173B >> 10 = 27B = 23      (bits 15-10)
word inside the page   = 057173B & 1777B = 1173B = 635 (bits 9-0)
check: first page 13B + page 12 inside segment = 13B + 14B = 27B
```

So GFILI is in **page table 4 (FPIT), entry 27B (23)**, word 1173B of that page.

The core map entry for that physical page holds the logical page number in the same 10-bit form
as `LOGAD` (`LOGPA`; XINSPG stores it, IP-P2-SEGADM.NPL line 192; RWSEGM subtracts `LOGAD` from
it, line 1579):

```
LOGPA = page table * 64 + page = 4 * 64 + 23 = 279 = 000427B   (= LOGAD 000413B + 12)
```

---

## 6. Step 4 - from the page table entry to the physical page

**Where the entry is.** The kernel writes a page table entry at `LOGPA * 2 + 174000B`, two words
at a time (SGMAP, [PH-P2-RESTART.NPL](../NPL-SOURCE/NPL/PH-P2-RESTART.NPL) lines 416-426:
`A SH 1 +174000=:B ... *POF; STD ,B; PON`; STPAGE, IP-P2-SEGADM.NPL lines 598-604). The first
word is the protection word from the core map (`PROTE`), the second the physical page number
(`D:=X SHZ -2`, "COMPUTE PAGE NUMBER", line 603):

```
PIT entry address = 000427B * 2 + 174000B = 001056B + 174000B = 175056B
   word 175056B = protection bits (WPM RPM FPM WIP PGU ring)
   word 175057B = physical page number (14 bits)
same thing per table: 174000B + 4 * 200B (PIT 4) + 27B * 2 (entry 23) = 175000B + 56B = 175056B
```

16 page tables x 64 entries x 2 words = 2048 words = 174000B to 177777B. The two-word entry
layout is the picture in
[LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md)
section 5a.

**The physical address:**

```
physical word address of GFILI = (second word of PIT 4 entry 27B) * 1024 + 635
```

**The physical page is NOT KNOWN from the disk or the source.** `S3FS` is not fixed in memory
(`5FIXC` is clear). Its pages are loaded on a page fault into whichever physical page the
segment administration takes at that moment, and they can be thrown out again. Page 12 may not
be in memory at all: then the entry's three permit bits are 0 and the first fetch from 057173B
causes a page fault on level 14, which loads page 1367 of `SEGFIL0` (section 4).

What the live dump does show: at the moment it was taken, `BPAGL = 017520B`, so at least one
page of `S3FS` was in memory, and the first core map entry of its chain is at core map word
017520B, physical page 017520B / 4 = **3724B (2004)** (`D:=X SHZ -2`, "D=PHYSICAL PAGE",
PH-P2-RESTART.NPL line 419). Which logical page that physical page held is in that core map
entry's `LOGPA` word, and the core map was not dumped. So it is NOT KNOWN whether page 3724B
held page 12 (GFILI) or another page of the file system. The time of the dump is not recorded.

**How to get the physical page on a running machine** (two ways, either is enough):

1. Read PIT RAM word 175057B (the second word of PIT 4 entry 27B) after GFILI has run once.
2. Walk the core map from `BPAGL`: start at core map word `BPAGL`, read its `LOGPA` (offset 3)
   and `PAGLI` (offset 0, the next entry); stop at the entry whose `LOGPA` is 000427B. Its
   physical page is its core map word address / 4. The core map bank is `CORMB` (cell 004322B),
   the segment table bank and offset `SEGTB`/`SEGST` (004320B/004321B), as in
   [22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md](22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md)
   section 3.

Then check: the 8 words at physical word `page * 1024 + 635` must be
021157 146145 146131 170051 135154 010440 044153 146035.

---

## 7. What is proven and what is not

| Step | Number | How it is known |
|------|--------|-----------------|
| Routine address | GFILI = 057173B | symbol list |
| Segment table entry 6 | LOGAD 413B, SEGLE 65B, MADR 2513B, FLAG 111B, SGSTA 62001B | read from the live dump AND the disk copy S3ISGT; they agree |
| Segment file | 0 | FLAG >> 13 |
| Segment file start, blocks per page | 256 blocks, 2 | read from S3IDPIT on the disk |
| Page in segment, word in page | 12, 635 | arithmetic, checked by the bytes |
| SEGFIL0 byte / disk byte / .bin byte | 2800886 / 3063030 / 25846 | **proven: the same 8 words at all three places** |
| Page table and first page from LOGAD | PIT 4, page 13B | source (mask 1700B) + five segments agree with the release notes |
| Logical page and PIT entry | entry 27B of PIT 4, LOGPA 427B | arithmetic from the above |
| PIT RAM word | 175056B / 175057B | source formula (SGMAP, STPAGE); not read on a machine |
| Physical page of GFILI | **NOT KNOWN** | needs a running machine (section 6) |
| SGSTA becomes the page's protection word | NOT CHECKED | no source line read for it |

---

## Sources

- [EXTRACTING-SEGMENTS.md](../../tools/sintran-segment-carver/EXTRACTING-SEGMENTS.md) section 2 (carve model) and 5 (segment table dump)
- [LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md) sections 3, 4, 5a
- [22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md](22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md) sections 3.3-3.6
- [SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) sections 2-4
- [IP-P2-SEGADM.NPL](../NPL-SOURCE/NPL/IP-P2-SEGADM.NPL) lines 192, 334-335, 598-604, 1576-1583
- [PH-P2-RESTART.NPL](../NPL-SOURCE/NPL/PH-P2-RESTART.NPL) lines 416-426
- L07 symbols: [SYMBOL-1-LIST](../NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT), [FILSYS-SYMBOLS](../NPL-SOURCE/SYMBOLS/L07/FILSYS-SYMBOLS.SYMB.TXT)
- Carved data: [L-VSX-500](../../tools/sintran-segment-carver/versions/L-VSX-500/README.md)

Written 2026-12-12.

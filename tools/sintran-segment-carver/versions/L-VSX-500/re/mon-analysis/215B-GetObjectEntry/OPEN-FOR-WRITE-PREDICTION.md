# 215B on a file open for writing that has been written since the open: prediction for boot 8a

From L07 S3FS (base 026000) and the FILSYS symbols. Meanings are [I] unless marked [V].

## What 215B reads [V bytes]

- DROBJ (104037) gets the entry through ROBJE (055566).
- ROBJE works on a directory-page buffer: the object entry as it stands in the file system's
  copy. It does not look at the open-file table.
- So 215B returns whatever the object entry holds at that moment. The question becomes which
  routines write the object entry while a file is open.

## Who writes the object entry [V: call sites of WOBJE 055750]

32 link cells and 46 calls in S3FS. The calls fall in these routines (nearest FILSYS symbol
below each call):

| Routine | What it is [I from the name] |
|---|---|
| COBJE | create object |
| CHIGV | change ... |
| DLOBJ | delete object |
| FFILE | open, find file |
| SOFT, TER20 | |
| FCL2 | close |
| GPADR, GPAGE | get page address / get page: allocate a page |
| DWOBJ | 216B SetObjectEntry |
| MFFSC | |
| CRNVE, ALNVE | create / allocate new version |
| EXFIL | expand file |
| RNFIL | rename |
| STMPF, SPERF, SFLAC | set temporary / permanent / access |
| RELFI, RETDI, SBTPH, DEPO, DPAGA, CHOBJ, RESFI, STARS, TSPON | |

**None is in the write path itself:** WFILE 102132-102516, FWRT 100130, FDWRT 100570 [V].

## Prediction for the probe [I]

| Field | While open and written | Why |
|---|---|---|
| Pages | the current page count, updated as pages are added | GPAGE (076425-076437) and EXFIL write the object entry when a page is allocated |
| Byte count (max byte pointer) | the value at the open, or 0 for a new file; not the bytes written so far | no write-path routine writes the entry; FCL2 (close) does, at 071146 |
| Last-written date | the old date; the new one comes at the close | the same reason |
| Open-for-write bit and open count | set at the open (FFILE), so seen as set | |

- **For probe M215W** (open, write 3 bytes, then 2048, then 2049, then close):
  - **Before any write, and after 3 bytes:** the byte count is the open-time value. Pages are
    either unchanged, or 1 once the first page is allocated.
  - **At 2048 and 2049 bytes:** pages rise when the second page is allocated (2048 bytes is one
    page). The byte count is still not the bytes written.
  - **After the close:** the byte count, the pages and the write date are all current.
- **For ndmonlib:**
  - Answering "the entry as at the open, with pages counted live" is the reading here.
  - Answering the open file's current byte count would be the other model. This carve argues
    against it, but only the probe settles it.
- **[OPEN]** I did not decode which object-entry words GPAGE and FCL2 store, beyond the
  calls. The FILSYS field symbols (OPAGE=60, OBYTE=62, ODATW=56, OOPEN=51, OCOUN=50) are offsets
  in a larger record, not checked against the 32-word entry.

## Which words the writers store, read 2026-12-25 [V bytes, S3FS]

### The two records

The routines work on two records [I, from the store offsets and the FILSYS symbols]:
- the **open-file entry**, held in ,B 0 or ,B 15;
- an in-memory **copy of the object entry**, which is what WOBJE writes back.

| Open-file entry | What it holds |
|---|---|
| words 21-22 | the byte count so far |
| words 23-24 | the pages added since the last write-back |
| words 25-26 | the file pointer |

| Object-entry copy | Symbol | What it holds |
|---|---|---|
| ,X 50 | OCOUN | open count |
| ,X 51 | OOPEN | |
| ,X 56 | ODATW | last-written date |
| ,X 60-61 | OPAGE | pages |
| ,X 62-63 | OBYTE | max byte pointer |
| ,X 64-65 | OPOIN | file pointer |

The object entry starts at ,X 26 (OFLAG). Its word n is therefore ,X 26+n: OPAGE is entry
words 32-33B, OBYTE 34-35B, OPOIN 36-37B [I].

### What each routine stores

| Routine | What it stores before WOBJE |
|---|---|
| GPAGE 076430-076437 | OPOIN := open-file 25-26 only (the file pointer when a page is allocated). Not pages, not bytes |
| GPADR 075441-075471 | OPOIN := open 25-26; OBYTE := open 21-22; OPAGE += open 23-24, then open 23-24 := 0; then WOBJE |
| FCL2 (close) 071241-071325 | OPOIN := open 25-26; OPAGE := open 23-24 or OPAGE + open 23-24 (chosen by bits of ,X 44); OBYTE := open 21-22; OCOUN -= 1 (not below 0); ,X 26 masked; then WOBJE |
| TER20 066610 | stores ODATW (the write date). That it runs at the close or terminate is [I] |

### The prediction, corrected [I]

Bytes and pages written since the open reach the disc entry, and so 215B, only when:
- GPADR runs its write-back path (075441, reached when bit 11 of open-file word 7 is set at
  075412: the condition is [OPEN]); or
- at the close.

GPAGE alone updates only the file pointer. So for M215W:
- **After 3 bytes:** the byte count and pages most likely still show the open-time values. The
  file pointer may already be set.
- **At 2048 and 2049 bytes:** the values are current only if GPADR's write-back ran. Otherwise
  they are the open-time values.
- **After the close:** all current, and the open count is 1 lower.

The earlier "pages grow live" in this page is withdrawn: GPAGE does not touch OPAGE.

## When bit 11 of open-file word 7 is set [V bytes, I meaning]

Every place in S3FS that sets bit 11 of open-file word 7 (`BSET ONE 130 DT; STT ,X 7`):

| Address | Routine | When |
|---|---|---|
| 076712-076715 | GPAGE | after a page is allocated, on the branch where the new page's index slot is at or past a limit (otherwise bit 12 is set, at 076710) |
| 075144-075147 | GPADR | after an index entry is cleared (STZ ,X 0/1), on one of two branches (the other sets bit 12) |
| 110672-110675 | DELPG | after a page is deleted (its index words zeroed) |

It is cleared at 075431 (GPADR, just before the write-back at 075441-075471) and at 075030, 075574,
076423, 076765 and 111745.

So bit 11 means [I]: the file's pages or index changed since the object entry was last written.
GPADR, the page-address lookup that every page access goes through, writes the entry back
(pointer, bytes so far, pages added) the next time it runs with the bit set.

### Refined prediction for M215W [I]

The write-back lags by one page lookup. A write first looks up its page (GPADR: writes back, if
the bit is set from before), then allocates one if needed (GPAGE: sets the bit). So:

| Point | Expected 215B answer |
|---|---|
| after the open, no write | the open-time values |
| after 3 bytes | still the open-time values; the first page is allocated and the bit is now set |
| at 2048 bytes | the next write's lookup wrote back before this write: bytes = 3, pages = 1 (the count before this write) |
| at 2049 bytes | bytes = 2048 at the last write-back; a second page is allocated and the bit is set again |
| after the close | all current, open count lower |

The exact count per step depends on how the probe splits its writes. The rule to test is "215B
shows the values as of the last page lookup after a page change".

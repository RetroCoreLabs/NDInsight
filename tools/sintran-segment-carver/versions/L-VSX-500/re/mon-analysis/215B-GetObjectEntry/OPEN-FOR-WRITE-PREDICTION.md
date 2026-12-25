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

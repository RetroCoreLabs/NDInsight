# MON 215B (GetObjectEntry) on a file that is open for writing: what it shows, and when

215B returns the object entry as it stands in the file system's copy, so bytes and pages written since the open show up late.
This page says which routines write the entry and when. Read from L07 S3FS (base 026000) and the FILSYS symbols; not measured.
Meanings are [I] unless marked [V].

## What 215B reads [V bytes]

- DROBJ (104037) gets the entry through ROBJE (055566).
- ROBJE works on a directory-page buffer: the object entry as it stands in the file system's
  copy. It does not look at the open-file table.
- So 215B returns whatever the object entry holds at that moment.

## Who writes the object entry [V: call sites of WOBJE 055750]

32 link cells and 46 calls in S3FS. The calls fall in these routines (nearest FILSYS symbol
below each call):

| Routine | What it is [I from the name] |
|---|---|
| COBJE | create object |
| CHIGV | make a new version (`../../file-system-s3fs/routines/063315-CHIGV/README.md`) |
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

## The two records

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

## What each routine stores [V bytes, S3FS]

| Routine | What it stores before WOBJE |
|---|---|
| GPAGE 076430-076437 | OPOIN := open-file 25-26 only (the file pointer when a page is allocated). Not pages, not bytes |
| GPADR 075441-075471 | OPOIN := open 25-26; OBYTE := open 21-22; OPAGE += open 23-24, then open 23-24 := 0; then WOBJE |
| FCL2 (close) 071241-071325 | OPOIN := open 25-26; OPAGE := open 23-24 or OPAGE + open 23-24 (chosen by bits of ,X 44); OBYTE := open 21-22; OCOUN -= 1 (not below 0); ,X 26 masked; then WOBJE |
| TER20 066610 | stores ODATW (the write date). That it runs at the close or terminate is [I] |

So bytes and pages written since the open reach the entry, and 215B, only when GPADR runs its write-back path (075441, reached
when bit 11 of open-file word 7 is set at 075412), or at the close.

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

## What to expect from 215B [I, not measured]

The write-back lags by one page lookup. A write first looks up its page (GPADR: writes back, if
the bit is set from before), then allocates one if needed (GPAGE: sets the bit). For a program that opens a file, writes
3 bytes, writes on to 2048 and then 2049 bytes, and closes it:

| Point | Expected 215B answer |
|---|---|
| after the open, no write | the open-time values |
| after 3 bytes | still the open-time values; the first page is allocated and the bit is now set |
| at 2048 bytes | the next write's lookup wrote back before this write: bytes = 3, pages = 1 (the count before this write) |
| at 2049 bytes | bytes = 2048 at the last write-back; a second page is allocated and the bit is set again |
| after the close | all current, open count lower |

The exact count per step depends on how the program splits its writes. The rule: 215B
shows the values as of the last page lookup after a page change.

# FCON 067002B - open a file (outline) and SOFT 066123B - fill the open-file block (start)

S3FS (segment 006, L07). FCON 067002B-067415B, frame 27B words; SOFT 066123B on, 254 words.

## FCON, read in the bytes (outline)
- T: bit 15 / bit 14 give a kind kept in `,B16` (2 / 1 / 0), then cleared; the rest is the
  access code, over 30B = error 104B (067007B-067037B).
- `REMCH` first (a remote name, by the name); else `FFILE` finds the file (067234B-067241B).
- The file number must lie from 100B up to a count read through 067254B, else error 127B; an
  empty slot for it = error 130B (067251B-067311B).
- A disc file is opened by **`SOFT`** (067312B-067327B); others take the `FILUS` path.
- `GDIRA`, `XUNLO` at the end.

## SOFT: the open-file block is built from the object entry (066132B-066241B, read)
`FOFT` gives a free open-file block (X), `ROBJE` reads the entry (buffer in `,B12`). Then:

| Open-file block word | From |
|---|---|
| 14B | the word at 066252B (000400B) |
| 15B | T (directory) |
| 16B | `,B11` (the object index, low word) |
| 5 | caller's D AND 77B (the access code) |
| 25B-26B | entry words 36B-37B (bytes 60-63, the file pointer) |
| 27B-30B, 51B-52B, 17B-20B | -1 (both cache groups empty) |
| 21B-22B | entry words 34B-35B (bytes 56-59, bytes in file - 1) |
| **6** | **entry word 16B (bytes 28-29, the file-type flags)**; if entry word 16B AND 7777B is not 0, bit 3 is set in it first (in the entry buffer too) |
| 7 | caller's D >> 11 |
| 3 | bit 14 set |
| 23B-24B | entry words 32B-33B (bytes 52-55, pages in file), only when flag bit 4, 5 or 6 is set (066227B-066241B); otherwise left as it was |

So "block word 6 bit 2" used in `GPAGE`, `GPADR` and `FCL2` is bit 2 of the entry's file-type
flags. ndfs-c names that bit `NDFS_FT_SPOOLING` (`include/ndfs/object_entry.h` line 37, flag
letters "L M A C I B P T"); that name is ndfs-c's, not checked against an ND manual. On the test lane's OBG7 pack no file has
flag bit 2 set (302 entries read: flag words 0 x200, 1 x1, 2 x2, 10B x91, 20B x2, 40B x3, 410B x2,
10000B x1), so the waiting path in `GPAGE` cannot be seen there without first making such a file.

## The rest of SOFT, first part (066262B-066342B, read in the bytes)
- Flag bit 1 set and bit 0 clear (a peripheral file): the path at 066355B (next section).
- Otherwise, if entry word 17B (bytes 30-31, the device number) is 0: `RBUF`, `WOBJE`, done
  (066267B-066300B). If it is not 0: `LOGPH` (logical to physical device); a result that is not
  0 is error **33B**, else the result goes into block words 23B-24B (066301B-066310B).
- `SDATF` is called with entry word 17B and the access code AND 37B; its answer goes into block
  word 11B (066311B-066322B).
- Access code 0, 1, 4 or 5: block word 3 bit 15 is set (066323B-066341B).

## SOFT, the peripheral-file path (066355B-066513B, read in the bytes)
Reached from 066266B when block word 6 (the entry flags) has bit 1 set and bit 0 clear. It
branches on the access code (`,B3` AND 3777B):
- **0**: `GBUFS` (get a buffer; its error leaves through 066670B); buffer address into block
  words 10B and 13B, block word 3 bit 15 set, block words 21B-22B (bytes-1) = -1, so the file
  starts empty.
- **1** and **4**: the same, without emptying.
- **5**: the same buffer steps; then the entry words 34B-35B (bytes-1) go into block words
  17B-20B and 21B-22B, the entry is written (`WOBJE`), `REBUF`, read again (`ROBJE`), and block
  word 12B is found by walking a chain from block word 10B in steps of 200B (066464B-066501B).
- **11B**: only the bytes-1 copy into block words 17B and 21B, no buffer.
- Any other code: nothing more.
All roads go on at 066531B, where entry word 22B (the open count) and word 23B are raised by
one, then `GDATE`.

NOT VALIDATED: `REMCH`, `FOFT`; what `SDATF` does (the name suggests "set date", not read);
what block word 3 bit 15 and words 12B/13B mean; the names of access codes 0, 1, 4, 5 and 11B.
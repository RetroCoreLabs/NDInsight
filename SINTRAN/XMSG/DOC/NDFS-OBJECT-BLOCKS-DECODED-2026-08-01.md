# A user with more than 256 files: object blocks in the SINTRAN file system

A SINTRAN user has one object block, which holds 256 files. `GIVE-OBJECT-BLOCKS` lets a user have up to 16, or 4096 files. This page tells
where the number is kept and where the extra blocks are on the disc, measured on a pack of SINTRAN III version K (RetroCore emulator):

```
CREATE-USER BIGMAN
GIVE-USER-SPACE BIGMAN 4000
USER-STATISTICS BIGMAN     ->  MAXIMUM NUMBER OF FILES : 256
GIVE-OBJECT-BLOCKS BIGMAN,3
USER-STATISTICS BIGMAN     ->  MAXIMUM NUMBER OF FILES : 1024
```

482 files of one page were then created for the user. All other users on the pack have one object block. The general description of the
object entry is in [object-entry.md](../../Filesystem/on-disk-format/object-entry.md).

## 1. Byte 47 of the user entry: the two counts

MXOBL is the most object blocks the user may have, ACOBL the number that has been given out:

```
idx=0  SYSTEM        byte47=0x00   hi=0 lo=0
idx=1  FLOPPY-USER   byte47=0x00   hi=0 lo=0
idx=2  UTILITY       byte47=0x00   hi=0 lo=0
...
idx=8  BIGMAN        byte47=0x31   hi=3 lo=1     pages_used=499
```

| Nibble | Meaning | BIGMAN | Check |
|---|---|---|---|
| high = `MXOBL - 1` | object blocks the user may have | 3: 4 blocks | `MAXIMUM NUMBER OF FILES : 1024` = 4 x 256 |
| low = `ACOBL - 1` | object blocks in use | 1: 2 blocks | 482 files need 2 |

Both count from zero, so an ordinary user has `0x00`: one allowed, one in use. Bytes 42-43 and 44-45 both hold the user's index
(`00 08 00 08`), and byte 46 is zero for every user; `46-47` may be one 16-bit field (inferred).

## 2. Where the blocks are

The object file is one structure for the whole pack, reached from the object-file pointer in the master block. An index block has 512 page
pointers, a page 32 entries of 64 bytes, and an object block 8 pages. The first object block of user `U` is at pages `U*8` to `U*8+7`.
BIGMAN's entries:

```
pages  64.. 71      =        U*8         first block
pages 576..583      = 512 +  U*8         second block
```

So a further object block is at the same place in another group of 512 pages.

**A block can move.** On a pack with 201 users SINTRAN moved the second block of user 8 from group 2 to 3 to 4 as users 136 and 200 created
files and needed those groups. All 300 files were still there, with the numbers 0 to 299. So the group does not give the number of the
block. **The number of the block is the order of its group among the groups the user has.**

## 3. The file number

For an entry in page `page`, at position `entryInPage`:

```
block      = the order of the group page / 512 among the groups of user U   (0, 1, 2 ...)
slot       = (page % 512 - U*8) * 32 + entryInPage
fileNumber = block * 256 + slot
```

Checked with `F0500`, which a listing shows as `FILE 307`. Its entry is at page 577, position 19:

```
group = 577 / 512                = 1, the second group of the user: block 1
slot  = (577 % 512 - 64)*32 + 19 = 51
file  = 1*256 + 51               = 307
```

A program that takes `page * 32 + entryInPage` (here 18483) as the object index, with the user in the high byte and the file in the low, gets
user 72 and file 51. That is right only for files in the first object block. The owner is also in byte 34 of the entry.

On the wire the file number has 16 bits: [SINTRAN-FILE-NUMBER-IS-16-BIT-2026-08-01.md](SINTRAN-FILE-NUMBER-IS-16-BIT-2026-08-01.md).

# WOBJE 055750B - write the object entry back (and take or give back an object-file page)

S3FS (segment 006, L07), 055750B-056305B. Frame 15B words. The object buffer comes from `FOBJB`
(returns X = 007635B, resident) and must already hold the entry, as `ROBJE` leaves it.

In: T = directory, A:D = the object index (D = u*256 + e, A = the high word). Out: +1 success;
+0 error with A = the error number. The object buffer is unlocked at the end (`XUNLO` on buffer
word 0, 056251B-056253B), on both exits.

## Checks (ERRFATAL, resident 000215B, if any fails)
- buffer word 1 = T (directory) - 055757B-055764B;
- buffer words 2-3 = A:D (index) - 055765B-055775B;
- buffer words 4-5 = ((A:D) >> 8) << 3, that is block*2048 + u*8, the first object-file page
  of this user in this block - 055776B-056012B. (Shift counts are octal: `SHR 10` = 8, `3` = 3.)

## Steps (read in the bytes)
1. Slot = buffer word pair 6 + 2*((D >> 5) AND 7), that is one slot per page e/32 (8 pages of 32
   entries) - 056013B-056022B.
2. **No page in the slot** (slot = 0, 056033B-056035B):
   - `CUSED` with X = D >> 8 (the user) and A:D = 1: **the page is charged to the user's page
     count** (user entry words 20B-21B, limit in words 16B-17B; over the limit = error 75B);
   - `RSPAG` takes a free page, `WBFBU`, the page goes in the slot (056046B-056054B);
   - `GDEVB` + `SETBL` (T = word 056175B = 2000B = 1024 words) + `WBLOC`:
     the new page is written as zeros;
   - `GDDRT` field 15B (the object file's pointer), `WINDX` with X = buffer+4 puts the page into
     the object file; T comes back = index pages taken (kept in `,B7`);
   - **only if T > 0** (`SKP IF 0 LST ST` at 056101B: skip when 0 < T): `PDDRT` field 15B,
     `GDDRT` field 23B-24B, subtract `,B7`, `PDDRT` field 23B, `WBFBU`, `WDIRE`.
3. `RBLOC` the page; copy 32 words from buffer+26B to (D AND 37B)*32 in the page (`COPYB`,
   056127B-056146B).
4. Look at the page's 32 entries (up to word 1740B): any with word 0 bit 15 set -> `WBLOC`,
   success (056147B-056165B).
5. **No entry in use** (056215B-056250B): `CL1DB`, `RLPAG` (the page goes back to the bit file),
   `WBFBU`, `CUSED` with A:D = -1 (the user's page count goes down by one), slot := 0,
   `GDDRT` field 15B, `WINDX` with buffer+4 (takes the page out of the object file's index),
   success.
6. Errors: 056256B `TSTWP`, A to the caller. After `CUSED` +1 and a failed `RSPAG`
   (056262B-056272B): `CUSED` with A:D = -1 to undo it, but with X = D << 8 (`SHA ZIN 10`
   is a LEFT shift of 8), where the take path used D >> 8.

## Different from WUSER (both read in the bytes)
- WUSER lowers the directory's free-page count (field 23B) by the index pages taken **plus one**
  for the page itself (`AAT 1` at 053516B), always. WOBJE subtracts only the index pages taken,
  and only when there were some. On give-back WUSER adds one to field 23B; WOBJE does not touch
  field 23B at all.
- WOBJE charges the page to the user (`CUSED`); WUSER does not.

## Field 23B-24B is the master block's "unreserved pages" (checked on disc)
The directory table fields sit 5 words above the master block's words: object-file pointer
master word 10B -> field 15B, bit file 14B -> 21B, and word 16B-17B (ndfs-c `master_block.c`
offset 0x1C, "unreserved pages") -> field 23B. On the test lane's images (nd-lang
`docs/measurements/object-blocks-on-disc-2026-12-19.md`), OBG8 -> OBG7 (first file in a new
block: index page, sub-index page and object page taken) lowered it 4986 -> 4984: by the two index
pages only, as WOBJE does. OBG6 (that file deleted, its page freed) left it at 4984: give-back
does not add to it, as WOBJE does. So it is a pool for quotas, not a free count: pages charged to a
user are already counted in that user's reservation, the overhead pages are not.

NOT VALIDATED:
- whether the `D << 8` on the error path is a defect in SINTRAN or something not understood;
- the text of error 75B.

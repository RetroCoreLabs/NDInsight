# WUSER 053410B - write the user entry back (and take or give back a user-file page)

S3FS (segment 006, L07), 053410B-053720B. Needs the user buffer filled by `RUSER` for the same
directory and user, else `ERRFATAL` (053420B-053431B); user/32 above 7: `ERRFATAL`.

In: T = directory, A = user. Out (+1) success; +0 error (A). The buffer is unlocked at the end
(053656B-053660B).

## Steps (read in the bytes)

1. Slot = buffer word pair 5 + 2*(user/32) (the page of the user file for this user).
2. **No page yet** (slot = 0, 053444B-053447B):
   - `RSPAG`: take a free page; `WBFBU` (write the bit-file buffer); put the page in the slot.
   - `GDEVB` + `SETBL` (1024 zero words, word 053600B) + `WBLOC`: write the new page as zeros.
   - `GDDRT` field 17B (the user file's pointer), `WINDX` with X = buffer+3: put the page into the
     user file (T comes back = how many more pages that took, kept in `,B7`); `PDDRT` field 17B
     (store the pointer, which `WINDX` may have changed); `WBFBU`.
   - `GDDRT` field 23B-24B, subtract `,B7` + 1, `PDDRT` field 23B: **directory field 23B-24B is a
     free-page count, lowered by every page taken**; `WDIRE` writes the directory entry
     (053512B-053526B).
3. `RBLOC` the page, copy the 32-word entry from buffer+25B to (user AND 37B)*32 in the page
   (053530B-053546B).
4. Look through the page's 32 entries (up to word 1740B): if any has word 0 bit 15 set, `WBLOC`
   the page: done (053547B-053565B).
5. **No user left in the page** (053622B-053654B): `CL1DB`, `RLPAG` the page (gives it back to
   the bit file), `WBFBU`, free-page count (field 23B) + 1 with `PDDRT`, slot := 0, `WINDX` with
   buffer+3 to clear the page from the user file's index.
6. Error after pages were taken (053667B-053703B): field 23B is put back by `,B7` + 1.

## What follows
- A user-file page exists only while one of its 32 users exists: the last user removed gives the
  page back, and the first user in an empty page takes a new one (zeroed first).
- Directory field 23B-24B is the master block's unreserved-pages count (see `WOBJE`, checked on
  disc); WUSER lowers it by every user-file page it takes and raises it on give-back. It is kept
  by these callers, not by `ALPAG`/`RLPAG`.
- `WOBJE` calls the same set (`RSPAG`, `WINDX`, `CL1DB`, `RLPAG`, `WDIRE`, `TSTWP`), so object-file
  pages follow the same rule on the machine: lane 2 run OBG9 (nd-lang
  `tools/image/lane2-commands/OBG9.cmds` as committed in 3c0f95da8, later replaced by another OBG9; written up in `docs/measurements/s3fs-vs-ndfs-c-2026-12-19.md`)
  saw DELETE-FILE of the only file in an object-file page clear its index slot and free its bit.
  `WOBJE` (055750B) is read: its steps 5 do it.

NOT VALIDATED: what `WINDX` returns in T exactly (index pages taken, by its use here); `WDIRE`
(write the directory entry: the master block, by its name).

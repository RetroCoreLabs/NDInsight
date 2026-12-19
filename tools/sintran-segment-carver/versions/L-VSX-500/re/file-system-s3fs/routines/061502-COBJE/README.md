# COBJE 061502B - pick and fill a free object entry for a new file

S3FS (segment 006, L07), 061502B-061734B. Called by `CROBJ` (create object) and others (see the
index). Pseudo code: `COBJE.pseudo.c`.

## What it does (read in the bytes)

In: T = directory, A = user index, D -> the parsed name. Out (+1): A,D = (block, object index)
of the new entry. +0: error; 77B when every permitted block is full (061714B), which lane 2
prints as ATTEMPT TO CREATE TOO MANY FILES.

1. `GUSEN`, `RUSER`: read the user's word 27B: `,B24` = maximum-1 (word >> 4), `,B25` =
   allocated-1 (word AND 17B). `RUSEB`.
2. `GMUSI`, `RUSER` again (directory = T >> 8, user = T AND 377B, T from `GMUSI`) and keep word 51B of that
   buffer in `,B17` (it becomes the new file's access word). Buffer word 51B = user-entry word 24B = bytes 40-41,
   where ndfs-c reads `default_file_access`. Which user `GMUSI` names (the owner or the one
   logged in) is NOT VALIDATED.
3. For block = 0 .. maximum-1, for entry = 0 .. 255 (`,B22`, `,B21`; limit 400B at 061717B):
   object index = user * 256 + entry (`SHA ZIN 10` = 8, 061574B-061600B); `ROBJE`(block, index).
   The first entry whose word 0 bit 15 is clear (free) is taken (061605B-061611B).
4. Fill it (entry word n is buffer word 26B+n): clear 32 words, set word 0 bit 15 (in use), copy
   the name (16 characters) and the type (4), entry words 13B and 14B (buffer 41B, 42B) := the
   object index (both version links point to itself), entry word 16B (buffer 44B) := block << 12,
   entry word 15B (buffer 43B) := `,B17`, entry words 24B-25B := `GDATE` (the date now), entry word
   21B := the object index, entry words 34B-35B := -1,-1 (061612B-061655B). `WOBJE` writes it.
5. If the block is above the allocated number: `RUSER`, word 27B := (word AND 360B) + block, so the
   allocated nibble becomes the block and **byte 46 is cleared**; `WUSER` (061662B-061676B).

So a user's files fill block 0 first, then block 1, ...; inside a block the lowest free entry.

## Where the entry is on the disc (read in ROBJE)

`ROBJE` turns (block, index) into the object-file page `block*2048 + (index >> 8)*8 + entry/32`
= `block*2048 + user*8 + entry/32` (055607B-055611B: the 32-bit (block, index) shifted right 8
then left 3), and the entry at (entry AND 37B)*32 words in that page. That is the same page as
`TAOBL` checks; it settles row 9 of the comparison page from the creating side.

## Checked on lane 2
nd-lang `docs/measurements/object-blocks-on-disc-2026-12-19.md` section 5 (OBG7): F162, the
first file of block 1, sat at the start of the new object-file page, entry word 16 = 010000B
(block 1 << 12), and SYSTEM's word 27B became 000021B (allocated-1 = 1). Both as read here.

## NOT VALIDATED
- What `GUSEN`, `GMUSI` return, and so which user's word 51B gives the access word.
- That `WOBJE` takes the object-file page (and the index / sub-index pages) when it is missing:
  lane 2 saw exactly one data page, one index page and one sub-index page taken; `WOBJE` calls
  `RSPAG`, `WINDX`, `WBLOC`, but is not read yet.

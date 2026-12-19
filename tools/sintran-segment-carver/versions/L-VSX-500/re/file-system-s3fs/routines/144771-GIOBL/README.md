# GIOBL 144771B / TAOBL 144767B - give and take object blocks

S3FS (segment 006, L07), span 144767B-145213B. Bytes: `GIOBL.ASM` in this folder. Pseudo code: `GIOBL.pseudo.c`.

## What it does

One body with two doors. `TAOBL` (take) sets status bit K and jumps into the body; `GIOBL` (give)
clears it. The body is the command `@GIVE-OBJECT-BLOCKS` / `@TAKE-OBJECT-BLOCKS`: it changes the
number of object blocks (256 files each) a user may hold.

1. `COLUN` reads the user name (and directory) from the command line. `GNFLA` returns a flag word:
   bit 3 set gives error `3212B`; bit 13 clear makes it call `TUSSY` (a rights test; which right is
   NOT VALIDATED).
2. `CLPAR` with the parameter descriptor `DNOBL` (044633B) reads the count. The count must fit in
   one word and be at most `17B` (15), else error `174B`.
3. `RUSER` reads the user entry into a buffer. The user entry copy sits at buffer+25B (read in
   `RUSER`, see its README), so buffer word `54B` is user-entry word `27B` = disc bytes 46-47.
   That word holds two numbers: bits 4-15 = maximum blocks minus 1, bits 0-3 = allocated blocks
   minus 1.
4. Give: new maximum-minus-1 = old + count. Over `17B` (16 blocks) gives error `210B`.
5. Take: new maximum-minus-1 = old - count. Below 0 gives error `174B`. Then, while the allocated
   number is above the new maximum, it looks at the top allocated block: it builds the 32-bit
   value `block * 2^13 + user * 2^3`, hands it to `FINDX`, and if `FINDX` returns 8 double
   words, all 8 must be zero, else error `52B`. Then the allocated number is lowered by one.
   **So TAKE lowers the allocated count too**, as long as the dropped blocks are empty.
6. Both write the word back with `WUSER`. Errors after `RUSER` call `RUSEB` first (releases the
   user buffer).

## Validated in the bytes

- The two doors, the flag, the count limits `17B`, the error numbers `3212B`, `174B`, `210B`,
  `52B` (constants read at 145171B, 145176B, and immediates at 145032B, 145066B, 145135B).
- Word `54B` of the RUSER buffer, both nibble fields, and the whole-word shift (byte 46 is part
  of the maximum field as SINTRAN computes it).
- Buffer+25B = the user entry: `RUSER` copies 40B words to buffer+25B (053337B-053342B). The
  FILSYS names agree: `UNAME=26B`, `UPASS=36B`, `UXOBL=54B` are entry bytes 2, 18, 46 when 25B
  is taken off, which is where ndfs-c reads the name, password and object-block byte.
- The calling convention (frame layout, error return at link+0, success at link+1): read in
  `SPUSH` 003752B and `SPOP` 003776B in `resident/SINTRAN-DATA_commoncode.bin`.

## NOT VALIDATED

- What `FINDX` returns, what unit the value `block*2^13 + user*2^3` is in, and what the 8 double
  words are (index entries of the object file are the obvious guess). `FINDX` runs into code
  under the label `PRKEY`; it is the next routine to read.
- The texts of the error numbers. Which right `TUSSY` tests. What `GNFLA` bits 3 and 13 mean.
- How the command processor reaches `GIOBL` (no caller inside S3FS).
- Not yet checked on the running machine (lane 2).

## Calls

`SPUSH`, `COLUN`, `GNFLA`, `TUSSY`, `CLPAR`, `RUSER`, `GDDRT`, `FINDX`, `WUSER`, `RUSEB`, `SPOP`.

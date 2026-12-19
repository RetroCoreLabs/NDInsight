# SHRIN 061735B - give back the pages of an open file past a computed page K (at close)

S3FS (segment 006, L07), 061735B-062060B. Frame 10B words. Called by `FCL2` (071026B) when block
word 7 bit 10 is set and (flag bit 3 clear or flag bit 2 set).

In: X = the open-file block. Out: +1 with A:D and T as `DLSPA` returns them; +0 error.

## Steps (read in the bytes)
1. Reads two resident words through 062050B (004004B) and 062051B: if the first is 0, K = 40B;
   if the second is not negative, K = it (061742B-061750B); both lead straight to step 4.
2. Otherwise (061751B-062023B): `RUSER` of the owner; room = limit (entry words 16B-17B) - used
   (20B-21B) - 1; `,B7` = a margin taken from the resident word and that room (never below 0).
   `ROBJE` the file's entry; K = the entry's pages in file (words 32B-33B) + block words 23B-24B
   - `,B7`, and if that is below the word at 062056B (777B) ... (062024B-062033B).
3. (the comparison picks K or 777B; NOT VALIDATED in detail)
4. **`DLSPA` with A = K**: every page of the open file from page K on is given back
   (`DLPAG` in its open-file mode). `FCL2` then takes that number off the owner (`CUSED`).

NOT VALIDATED: what the two resident words are (a system setting, by their use); what block
word 7 bit 10 means (by this use: pages were taken ahead of need and are now trimmed).

# CUSED 055206B - change a user's count of pages in use

S3FS (segment 006, L07), 055206B-055262B. Frame 10B words.

In: T = directory, X = user, A:D = the change (a signed 32-bit number; callers pass 1 and -1).
Out: +1 success; +0 error with A = the error number.

## Steps (read in the bytes)
1. `RUSER` (T, A = user) fills the user buffer; error -> back to the caller.
2. New count = buffer words 45B-46B (user entry words 20B-21B) + A:D, a 32-bit add
   (`RADD ADC` carries the low word into the high word), 055216B-055226B.
3. If buffer words 43B-44B (entry words 16B-17B) minus the new count is negative:
   `RUSEB` (unlock the user buffer), error 75B (055227B-055240B).
4. Else store the new count in buffer words 45B-46B and `WUSER` (055242B-055247B).

So entry words 16B-17B are a limit and 20B-21B the pages counted against it. Callers read so far:
`WOBJE` (+1 when an object-file page is taken, -1 when it is given back).

NOT VALIDATED: the names of entry words 16B-17B and 20B-21B as SINTRAN prints them; the text of
error 75B; the other callers of CUSED.

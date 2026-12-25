# LIST-USERS in L07 (LIUSE 145374)

Carve 2026-12-25 in `../006-S3FS.dis`. [V] read in the bytes, [I] inferred, [OPEN] not read. Why: the NOTIS ID
installer sends `LIST-USERS PACK-ONE:NOTIS,(SYSTEM)TEMP-FILE-1D:TEMP` through 317B (P=076076).

## Path [V]

LIUSE 145374 (SSK=0) and USEST 145376 (USER-STATISTICS, SSK=1) share one body. ,B 110 = 0 for LIST-USERS.

1. TUSEN 053174 (145412): if it fails, the command ends with its code in A (145614).
2. CLPAR, T=44 (145420): reads the user parameter.
3. COLFI 033571 (145422): the output file. This is the same routine LIST-FILES uses.
4. SEPST 042237 (145437): splits the name into a directory part (,B 100) and a user part (,B 70).
5. A loop over the directory table (GDIRT 050124, step 30B words, 145444-145550). It keeps only entered
   directories (bit tests at 145462-145466).
   - When the directory part is not empty, it compares that part with the directory name using COMPS, T=20
     (145503).
6. A loop over the users of each directory (RUSER 053246, 145510-145541). It skips users whose word 25 bit 15 is
   clear.
   - It compares the user part with the user name using COMPS, T=20 (145531).
7. When both parts match (145626): it copies the user entry, then prints the line.
8. At the end (145551): skip return, CLOUT 033646 (close the output), A = -116B.

## (1) How the name is matched

- Both compares are COMPS with T=20, the same call LIST-FILES makes on file names (155772) [V].
- Whether COMPS allows an abbreviation was not read in COMPS itself [OPEN]. Lane 2 boot 16 showed that a short name
  matches in 54B (ZQE54 deleted ZQE54B:DATA), but that is a different routine.
- **No match:** the loops just end and the command returns. No text is printed [V].
- **Several matches:** every matching user is printed, because the loop does not stop at the first one [V].

## (2) The line for each user [V for the calls, I for one character]

```
OUTRC "USER "   DECIM <user index>   OUTRC " : "   OUTST <directory name>   OUTRC ":"   OUTST <user name>
```

- The user index is printed in DECIM, which is decimal. Lane 2 boot 16 agrees.
- LIST-USERS (,B 110 = 0) then goes to 146205 and calls OUTRC with the word 022047, "$'". That `$` is OUTRC's
  new-line code is [I]. If it is, the line is `USER n : PACK-ONE:NAME` CR LF, as ndmonlib prints.

## (3) The output file (COLFI 033571) [V]

- CLPAR, T=74, reads the file parameter.
- If its first character is `'`, meaning the parameter is empty, no file is opened and the output stays on the
  terminal.
- Otherwise it calls **FOPEN 067432 with T=0**: access 0, sequential write, the same open as MON 50B. So a quoted
  name that does not exist is created and an unquoted one is not, by the 50B rules (lane 2 M50F).
- What access 0 does to an existing file's contents is done inside FOPEN/FCON and was not read here [OPEN]. Lane 2
  boot 20 saw the file emptied.
- The file number is kept (033617), and **CLOUT runs on every way out** (145552 is reached from the success end and
  from each error exit) [V].
  - So the command itself leaves no file open, if CLOUT closes what COLFI opened [I, CLOUT not read].
  - Boot 16's FILE ALREADY OPEN would then need another cause, for example the earlier COPY or the 317B caller
    still holding the file [OPEN].

## (4) Program or @ prompt

LIUSE makes no test of how it was called [V]. Any difference comes from the 317B/70B path in front of it [OPEN].

## Why boot 16 said FILE ALREADY OPEN and boot 20 did not (added 2026-12-25)

These are the MON lane low transcripts of boots 16 and 20.

- [V] Boot 16: the first LIST-USERS wrote 26 bytes to TEMP-FILE-1D:TEMP, and FILE-STATISTICS then showed "OPENED 1 TIME" with no read date. Next came `COPY-FILE TERMINAL,(SYSTEM)TEMP-FILE-1D:TEMP`, which failed with "NOT MASS STORAGE FILE". The second LIST-USERS gave FILE ALREADY OPEN. FILE-STATISTICS straight after it showed "OPENED 2 TIMES" and "OPENED FOR READ 09.34.50", with the bytes unchanged.
- [V] Boot 20 has no COPY-FILE between its two LIST-USERS runs. There the second run opened LU1:SYMB again and emptied it (0 bytes).
- [I] The read open belongs to the failed COPY-FILE. COPY-FILE takes the destination first and the source second, so it opened the TEMP file (the source) for read and failed on TERMINAL (the destination) without closing it. LIST-USERS' write open (COLFI, FOPEN T=0) then found the file open on this terminal. So the difference comes from the session state, not from the file type (:TEMP or :SYMB) and not from CLOUT. NOT VALIDATED: the COPY-FILE code path that leaves the source open, and whether the file was still open, rather than only counted, when LIST-USERS ran.

# LIST-USERS in SINTRAN L07: names, output line and output file (LIUSE 145374)

Read in `../006-S3FS.dis`. [V] read in the bytes or seen on a running system, [I] inferred, [OPEN] not read.
"Seen" means on SINTRAN III L on the nd100x emulator.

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

## How the name is matched

- Both compares are COMPS with T=20, the same call LIST-FILES makes on file names (155772) [V].
- Whether COMPS allows an abbreviation was not read in COMPS itself [OPEN]. A short name is known to
  match in 54B (ZQE54 deleted ZQE54B:DATA), but that is a different routine.
- **No match:** the loops just end and the command returns. No text is printed [V].
- **Several matches:** every matching user is printed, because the loop does not stop at the first one [V].

## The line for each user [V for the calls, I for one character]

```
OUTRC "USER "   DECIM <user index>   OUTRC " : "   OUTST <directory name>   OUTRC ":"   OUTST <user name>
```

- The user index is printed in DECIM, which is decimal (also seen).
- LIST-USERS (,B 110 = 0) then goes to 146205 and calls OUTRC with the word 022047, "$'". That `$` is OUTRC's
  new-line code is [I]. If it is, the line is `USER n : PACK-ONE:NAME` CR LF.

## The output file (COLFI 033571) [V]

- CLPAR, T=74, reads the file parameter.
- If its first character is `'`, meaning the parameter is empty, no file is opened and the output stays on the
  terminal.
- Otherwise it calls **FOPEN 067432 with T=0**: access 0, sequential write, the same open as MON 50B. So a quoted
  name that does not exist is created and an unquoted one is not, by the 50B rules.
- What access 0 does to an existing file's contents is done inside FOPEN/FCON and was not read here [OPEN]. The file
  was seen to be emptied.
- The file number is kept (033617), and **CLOUT runs on every way out** (145552 is reached from the success end and
  from each error exit) [V].
  So the command itself leaves no file open, if CLOUT closes what COLFI opened [I, CLOUT not read].

## FILE ALREADY OPEN on the output file

- [V] LIST-USERS to (SYSTEM)TEMP-FILE-1D:TEMP wrote 26 bytes. `COPY-FILE TERMINAL,(SYSTEM)TEMP-FILE-1D:TEMP` then failed with "NOT MASS STORAGE FILE", and the next LIST-USERS to the same file gave FILE ALREADY OPEN. FILE-STATISTICS showed "OPENED 2 TIMES" and a read date.
- [V] Without the COPY-FILE, the second LIST-USERS opened its file (LU1:SYMB) again and emptied it (0 bytes).
- The failed COPY-FILE leaves its source file open (`COPY-FILE-FAILURE-PATHS-2026-12-25.md`). So the message comes from the session state, not from the file type and not from LIST-USERS.

## Program or @ prompt

LIUSE makes no test of how it was called [V]. Any difference comes from the 317B/70B path in front of it [OPEN].

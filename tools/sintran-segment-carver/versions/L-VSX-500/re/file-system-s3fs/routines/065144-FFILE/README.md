# FFILE 065144B - pick the version of a file to open, and check it can be opened

S3FS (segment 006, L07), 065144B-066071B. Frame 37B words. `,B1` = caller T (the open mode),
`,B0`/`,B2` = caller X/A (the name). Buffer words: entry word n = `,X 26B+n` (so `,X44` = word
16B flags, `,X50` = word 22B open count).

## Steps (read in the bytes)
1. `GCFIL` finds the file; its error goes straight back (065154B).
2. The open mode in `,B1` must be 0-10B, else **error 104B** (065170B-065177B).
3. Inside the version loop of step 4, for a peripheral version (flag bit 1, 065216B): `MON 140` (WHDEV) is called twice with the same
   parameter block at `,B32`: its first word is the address of entry word 17B (the device number),
   its last word (`,B34`) is 0 the first time and 1 the second (065221B-065246B); an answer of -1 counts as 0, the answers go
   to `,B17` and `,B20`. If both are 0, entry word 0 bit 13 is set and the entry is written back
   (`WOBJE`). What 0 and 1 ask for is NOT VALIDATED.
4. Loop over all versions (065212B-065504B, `ROBJE` then `GNEXV`). For each version it:
   - counts open versions (open count not 0, `,B21`) and versions with word 0 bit 14 (`,B23`);
   - counts versions with flag bit 2 (spooling) and word 0 bit 12 clear (`,B22`);
   - picks candidates by the wanted access (`,B27`, from the caller) against `GFIAC`;
   - remembers the first fitting version (`,B24`) and the asked-for one (`,B25`).
5. No fitting version: **error 106B or 110B-114B**, chosen by bits 0, 1 and 3 of the wanted
   access (065532B-065564B); `,B36` not 0: **error 115B**.
6. Open conflicts, by mode (065665B-065722B): mode 1 or 3 with a version marked (`,B23`):
   **116B** (or **156B**); mode other than 6/7 with an open version (`,B21`): **105B** (or
   **155B**). Which of the pair depends on `,B15` (built from entry word 20B and word 0).
7. `SDATF` or `CDATF` on the picked version (065652B-065654B) when the flags allow it.
8. Modes 6-10B: a file with neither flag bit 4 (contiguous) nor bit 5 (allocated) is
   **error 102B** (065747B-065765B). Mode 10B on a version with word 0 bit 14 set and bit 11
   clear: **error 156B** when `,B15` is not 0.
9. Success (066004B-066025B): `GFIAC` again; return A = access, `,B1` = directory, `,B3` =
   flags AND a mask; `MIN ,B4`.
10. Every error leaves through 066036B: on 105B the caller's registers get the file's details
    (for the "file is open" message); the directory is unlocked (`GDIRA`, `XUNLO`).

NOT VALIDATED: what each open mode 0-10B is called (the manual's names not yet matched to
these numbers); what word 0 bits 12-14 and `,B15` mean; the exact rule that picks between the
first fitting and the asked-for version; what `SDATF`/`CDATF` set.
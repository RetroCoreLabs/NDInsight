# CRNEW 064410B - create versions of an existing file (outline)

S3FS (segment 006, L07), 064410B-064667B. Frame 51B words. Only the outline is read; the version
counting in the middle is NOT VALIDATED.

## Calls in order (read in the bytes)
1. `SEPOB` parses the object name into the frame (064415B-064424B): T -> `,B40` (directory),
   A -> `,B41`, D -> `,B42` (the user, by its use with `GUSAC`).
2. `SEPFS` (064436B-064450B), then `GVERS` gives a number kept in `,B47`; 0 is replaced by the
   word at 064651B = 1000B (064451B-064473B).
3. `GETCH`: a `'` (47B) next picks D = the caller's A, else D = X (064474B-064506B).
4. `GOBJI` finds the file's object index -> `,B43:B44` (064507B-064515B).
5. `GUSAC` on the user: word bit 4 clear = error 70B. `GNFLA`: bit 3 set = error 70B
   (064517B-064533B; the same test as `CROBJ`).
6. Walk the versions with `GNEXV`, counting in `,B50` (064534B-064562B). Then either
   `CNEWV` once (064563B), or `CHIGV` in a loop (064575B-064623B). See
   `routines/063315-CHIGV/README.md`.
7. Errors: `GDIRA`, `XUNLO` of the directory lock, A to the caller (064643B-064650B).

NOT VALIDATED: what `,B47` counts (versions wanted, by the name `GVERS`), how the walk in step 6
chooses CNEWV or CHIGV, and what the two words returned in A and D at 064624B-064631B are.

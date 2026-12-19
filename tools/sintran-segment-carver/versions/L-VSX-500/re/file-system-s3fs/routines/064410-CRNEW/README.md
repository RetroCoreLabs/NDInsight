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
6. The version walk, as the bytes go (n = `,B47`, k = `,B50` from 0, cur = the found version):
   - while k <= n-2: `GNEXV` gives the next version; if it is cur itself (cur is the last), go
     to the second branch (if n = 1000B, k := n first); else cur := next, k + 1 (064534B-064562B);
   - **first branch**, the walk got past n-2 steps: `CNEWV` cur once (a new version before it),
     success (064563B-064574B);
   - **second branch**, the list ended first: `CHIGV` cur, then k + 2, and while k <= n-1
     `CHIGV` the newest again, k + 1 (064575B-064623B); success.
   See `routines/063315-CHIGV/README.md` for what CNEWV and CHIGV do.
   `GOBJI` (step 4) returns T = 1 for an exact name; its abbreviation rules are in
   `routines/056326-GOBJI/README.md`.
7. Errors: `GDIRA`, `XUNLO` of the directory lock, A to the caller (064643B-064650B).

Lane 2 (run S3SP1, see `routines/063315-CHIGV/README.md`): `CREATE-NEW-VERSION S3-PRINT:;3` on a
file with one version made two new versions after it, so n is the number of versions wanted in
all and the second branch is the one that fills up to n.

NOT VALIDATED: what the first branch is for (the list already long enough); and what the two words returned in A and D at 064624B-064631B are.

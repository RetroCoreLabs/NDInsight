# ALNVE 116136B - create a file or new versions on pages the caller names

S3FS (segment 006, L07), 116136B-116622B. Built like `CRNVE` (see `routines/115436-CRNVE/README.md`):
the same mode pick from SSM/SSK, `CRNEW` for new versions or `CROBJ` for a new file, `REMCH`/`FILUS`
for a remote name. The difference: the caller gives the first page (`,B121:B122`) as well as the page
count (`,B123:B124`).

## Steps (read in the bytes)
1. `GSIZE` gives the pack size. Count 0: done, success (116331B-116335B).
2. Count negative: **error 100B** (116341B). `CUSED` charges the pages to the owner.
3. First page + count beyond the pack size, or a negative first page: **error 100B**
   (116346B-116373B).
4. Every page of the run is tested with `TPAGF`; one already in use is **error 72B** (116417B-116442B).
   No search: the caller's place is used or the command fails.
5. `ALPAG` takes each page, `WBFBU`; entry words 36B-37B = first page, 32B-33B = count; word 16B keeps
   its top four bits and gets flag bit 5 (allocated) (116473B-116503B); `WOBJE`.
6. More than one new version: the next one starts at the page after the previous run
   (116521B-116523B), so the versions lie one after another on the pack.
7. On an error: the charge is taken back (`CUSED` with minus the count) and the new versions are deleted
   with `DLOBJ` (116542B on).

NOT VALIDATED: the exact edge of the size test at 116355B-116363B.

## Who enters here (read in the bytes)
The command table of segment 003 (S3CP, 053256B-053311B) holds, for each command, a pointer to its
name string and its entry address. Decoded:

| Command | Name string | Entry |
|---|---|---|
| CREATE-FILE | 054627B | 115425B (CRFIL, SSK=0 SSM=0, same body as CRNVE) |
| CREATE-NEW-VERSION | 054644B | 115436B CRNVE (SSK=1 SSM=0) |
| ALLOCATE-FILE | 054233B | 116125B (same body as ALNVE) |
| ALLOCATE-NEW-VERSION | 054242B | 116136B ALNVE |
| EXPAND-FILE | 055511B | 116625B EXFIL (SSK=1) |
| DELETE-FILE | 055135B | 120071B DLFIL (SSK=1) |
| RENAME-FILE | 056653B | 117354B RNFIL (SSK=1) |

The other entry words before each body (115430B, 115433B in CRNVE; 116131B, 116133B in ALNVE; the
`JMP 2` words before EXFIL, RNFIL and DLFIL) enter with other SSK/SSM settings; `mon-analysis/221B-CreateFile`
names 115425B as the MON 221B entry. Which MON calls use the other entries is NOT VALIDATED here.
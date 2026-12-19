# CRNVE 115436B - create a file or new versions, with a number of pages given now

S3FS (segment 006, L07), 115436B-116125B. The SSM/SSK flags at entry pick a mode 1-3 (115445B-115457B);
modes 1 and 3 go through `CRNEW` (new versions), the other through `CROBJ` (a new file) (115574B-115606B).
Name parsing by `CLPAR`/`FLPAR`, a remote name to `FILUS` (via `REMCH`). The wanted page count is the
double word `,B121:B122`.

## Steps (read in the bytes)
1. `CRNEW`/`CROBJ` make the entries; the first and last object indexes go to `,B112` and `,B115`.
2. `GSIZE` gives the pack size (`,B123:B124`). Page count 0: nothing more, success (115630B-115634B).
   A negative count: **error 67B**.
3. For each new version, first to last (loop back at 116025B):
   - `CUSED` charges the pages to the owner;
   - **contiguous search from the top of the pack downward**: the start is pack size - 1 - count
     (115645B-115654B); each page is tested with `TPAGF`; on a used page the start moves to just below
     it and the test begins again (115736B-115746B); a start below 0 is **error 67B** (115677B-115702B);
   - `ALPAG` takes every page of the run, `WBFBU` writes the bit file;
   - entry words 36B-37B = first page, 32B-33B = page count; word 16B keeps only its top four bits
     (the block number) and gets flag bit 4 (contiguous) (115777B-116007B); `WOBJE`.
4. Unlock the directory, return success.
5. On an error after step 1 (116044B-116117B): the charge is taken back (`CUSED` with minus the
   count) and every new version is deleted with `DLOBJ`; the error number goes back to the caller.

So a file made with a page count is always contiguous, placed as high on the pack as a free run
allows, and every other flag bit of word 16B is cleared.

NOT VALIDATED:
whether "pack size - 1 - count" is off by one against the last page (the carry steps at 115651B
were not worked through to a number).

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
# EXFIL 116625B - add pages to a contiguous or allocated file

S3FS (segment 006, L07), 116625B-117351B. Name by `CLPAR`/`FLPAR`, remote names to `FILUS`
(via `REMCH`), the file by `GFILI`; the added page count is `,B124:B125`. It loops over the versions
the name gives (`GNEXV`, back to 116766B at 117305B).

## Steps per version (read in the bytes)
1. `GFIAC`: access bit 2 (append, `NDFS_ACC_APPEND` in ndfs-c) clear is **error 120B** (116773B-116776B).
2. Open count (entry word 22B) not 0: **error 105B** (117002B-117005B).
3. Neither flag bit 4 (contiguous) nor bit 5 (allocated): **error 102B** (117021B-117027B).
4. Negative count: **error 67B**; `CUSED` charges the added pages.
5. The pages are tested with `TPAGF` (two loops, 117054B-117123B and 117141B-117212B); a page in use
   is **error 72B** (117213B); a range past the pack is **error 100B** (117165B).
6. `ALPAG` takes each page, `WBFBU`. If entry words 36B-37B (first page) were 0, they get the first
   new page and flag bit 4 (117245B-117257B). Words 32B-33B (pages in file) become old + added
   (117260B-117267B). `WOBJE`.
7. On an error: the charge is taken back with `CUSED` (117340B).

NOT VALIDATED: what the first loop (117054B-117123B) does that the second does not (it may search for
a new place for a contiguous file and the second check the pages right after an allocated one - not
worked through); whether the added pages go right after the old ones in both cases; which command
name enters here (EXPAND-FILE by the name, not traced).

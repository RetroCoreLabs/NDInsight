# FCL1 067772B - close one file-number slot (outline)

S3FS (segment 006, L07), 067772B-070131B. No frame of its own: it uses the caller's frame words
(`,B12`-`,B15`, `,B36`) and ends with `EXIT`, so it is a subroutine of `FCLOS` (067612B).

In: X = a two-word slot of a file-number table (it points to the open-file block). Read in the
bytes: an empty slot returns at once; the slot is cleared (070012B-070014B); if block word 3
bit 14 and block word 7 bit 8 are set, the close goes through the resident `FILUS` and `RBUF`
(070015B-070101B); otherwise **`FCL2`** closes the disc file (070102B).

NOT VALIDATED: what kind of file takes the `FILUS` path (by the names: a peripheral or spooled
file, not a disc file).
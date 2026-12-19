# GPADR 074521B (with GPREA, GPCOP, DFPAG) - disc address of one page of an open file

S3FS (segment 006, L07), 074510B-076012B. Frame 21B words. This is an outline: the steps named
below are read in the bytes; the many word-by-word details of the open-file block are not all
pinned down (see NOT VALIDATED).

## Four entries, one body (read in the bytes)
Each entry sets the SSM and SSK flags and jumps to 074523B; 074530B-074545B turns them into a
mode in `,B10`:

| Entry | SSM | SSK | Mode | What a missing page does (read below) |
|---|---|---|---|---|
| GPADR 074521B | 0 | 0 | 0 | **takes a new page** (`GPAGE`) and puts it in the index |
| GPREA 074516B | 0 | 1 | 1 | error 22B |
| GPCOP 074513B | 1 | 0 | 2 | looks for the next page that exists; error 22B with the distance to it in T:X (075217B-075303B, 075720B-076002B) |
| DFPAG 074510B | 1 | 1 | 3 | an existing page is **given back** (`RLPAG`), its pointer cleared (075115B-075202B) |

In: X = an open-file block (`,B0`); A:D = the page number in the file. Out: +1 with A:D = the
disc page; +0 error, A = number.

## The open-file block, as far as used here
- word 3: the lock taken with `XLOCK`/`XUNLO` around index work (`,B20`);
- word 5: compared with 1, 3, 7 and with 2 (an access kind, NOT VALIDATED);
- word 6: flags; bit 6 set = the file is handled as one run of pages from word 25B-26B, with a
  bound in words 23B-24B (074551B-074613B; beyond it error 3);
- word 7: bit 14 = which of the two cache slots is replaced next, bit 12 and bit 11 = slot 1 /
  slot 2 changed and not yet written back (`WBACK`);
- word 15B: directory; word 16B high byte: user (passed to `CUSED`);
- words 23B-24B: a page count, lowered by one when DFPAG gives a page back (075166B-075172B);
- words 25B-26B: the file's pointer (as for `RINDX`/`WINDX`);
- **a cache of two groups of 8 page pointers**: words 27B-30B = first page of group 1, words
  31B-50B its 8 pointers; words 51B-52B = first page of group 2, words 53B-72B its pointers
  (074703B-074735B). A miss fills the slot named by word 7 bit 14 with `RINDX` (or `GP5IX`),
  after writing a changed slot back.

## Taking a page (mode 0, 075310B-075475B, 075514B-075544B)
1. `XLOCK`, `GPAGE` takes the page, `XUNLO`.
2. A changed cache slot is written into the index with `WINDX`; the file pointer that `WINDX`
   returns is stored in words 25B-26B; T (index pages taken) is added up in `,B17`.
3. `WBFBU`, then `STDUO` + `ROBJE` / `STDUO` + `WOBJE`: the file's object entry is updated (the
   pointer into its word pair at block word 64B, words 21B-22B and 60B-61B; details NOT
   VALIDATED).
4. **`CUSED` with `,B17`: the index pages taken are charged to the file's owner**
   (075514B-075526B). If block word 6 bit 2 is set, a double word reached through the pointer
   at 075635B is lowered by the same number under a lock (075527B-075544B; what it is: NOT
   VALIDATED).
5. If `CUSED` answers 75B (over the user's limit): `DFPAG` gives the new page back again, then
   `CUSED` +1 (075601B-075632B), and error 75B goes to the caller. That the +1 undoes the -1
   that DFPAG makes on its way (075200B) is a reading, NOT VALIDATED.

`GPAGE` (read) charges the data page itself to the owner (`CUSED` +1) and adds one to block words
23B-24B. `GP5IX` is `RINDX` in its creating mode. `STDUO` (071413B) loads T = block word 15B
(directory), A = block word 6 >> 12, D = block word 16B: the arguments of `ROBJE`/`WOBJE` for
the file's own object entry.

NOT VALIDATED: block words 5,
21B-22B, 60B-65B; the word reached through 075635B.

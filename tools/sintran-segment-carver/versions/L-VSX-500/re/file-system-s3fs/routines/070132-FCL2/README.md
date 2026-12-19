# FCL2 070132B - close an open file (first parts read)

S3FS (segment 006, L07), 070132B-071376B, 694 words. Only the parts below are read; the rest
is a list of calls (see `FCL2.ASM`). X (`,B15`) = the open-file block (as in `GPADR`).

## Read in the bytes
- **Open count** (070276B-070327B): under the directory lock, `STDUO` + `ROBJE` read the file's
  object entry. Entry word 22B (bytes 36-37, ndfs-c `current_open_count`) is lowered by one, not
  below 0. When it reaches 0, entry word 0 is ANDed with 133777B: **bits 14 and 12 are cleared**.
  Before that, if entry word 0 bit 13 is set, `CDATF` is called with entry word 17B (what it
  does: NOT VALIDATED).
- **DLSPA** (070411B-070452B) is `DLPAG` in its second mode (060147B: `BSET ONE SSK`, `JMP`
  060152B): pointer from block words 25B-26B, directory from word 15B. Here it is called with
  K = 0, and the number of pages it gave back is then taken off the owner's pages-in-use
  (`CUSED` with minus that number). It runs only when block word 6 bit 2 is clear (or bit 6 is
  set), `,B42` is not 1, and block word 7 bit 13 is clear (070411B-070425B).

## Also read (round 5b)
- 070132B-070152B: `GDIRT` of the directory (block word 15B); if block word 6 bit 0 is clear,
  or bit 1 is set, the object entry is read first (`STDUO`, `ROBJE`).
- After `DLSPA` (070511B-070525B): the file pointer, if sub-indexed, is turned into an indexed
  pointer on the same page, block words 21B-22B := -1, and the walk goes on at 071235B; while
  words 21B-22B are not -1 the `DLSPA` step is repeated (070604B-070612B).
- 070615B-070741B: `INSQB`, `USCPS`, `SPACI` (by its name: append to a spooling queue), with
  `,B42` = 2 taking a separate branch. With `SPACI` in this path, the page give-back above reads
  like the close of a **spooled** file, NOT VALIDATED.

## Calls in the rest, in order (not read)
`WRBUF`, `WBACK` x2, `RBUF`; `INSQB`, `USCPS`, `COPYS`, `SPACI`, `FINDQ`, `APPEQ` (queues);
`SHRIN` + `CUSED`; `GPREV`/`GNEXV` and several `ROBJE`/`WOBJE` pairs (version links);
`STDUO` + `WOBJE`, `GDIRA` at the end.

NOT VALIDATED: what block word 6 bits 2 and 6, word 7 bit 13 and `,B42` mean, so **when** a
close gives back all pages through DLSPA (it reads like the close of a file that is to be
removed, not checked); what bits 14 and 12 of entry word 0 mean (by their clearing at open
count 0: "open" marks).

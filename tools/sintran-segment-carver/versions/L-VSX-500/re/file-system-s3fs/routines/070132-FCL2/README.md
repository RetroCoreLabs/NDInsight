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

## The end of a normal close (071235B-071365B, read)
- object entry words 36B-37B (bytes 60-63, the file pointer) := block words 25B-26B;
- entry words 32B-33B (bytes 52-55, pages in file) := block words 23B-24B when the flags (entry
  word 16B) have bit 4 or bit 5 set; otherwise a sum with the old value, or (when `,B6` = -1) a
  value built from `,B6` (071253B-071304B; NOT VALIDATED in detail);
- entry words 34B-35B (bytes 56-59, bytes in file - 1) := block words 21B-22B;
- open count (entry word 22B) - 1, not below 0; at 0 entry word 0 is ANDed with 130000B (only
  bits 15, 13, 12 kept), and bit 12 is cleared too when `,B7` is set or (`,B42` = 1 and the
  caller's A is not 0);
- `STDUO` + `WOBJE`, then **directory table word 0, bits 0-9, is lowered by one** (a count of
  open files in that directory, by its use), `XUNLO`, `RBUF`.

## 071015B-071225B (read, meaning open)
- `SHRIN` when block word 7 bit 10 is set and (flags bit 3 clear or bit 2 set); the pages it
  reports are taken off the owner (`CUSED` minus them).
- If flags bit 6 is clear, `,B42` is not 0 and the access code is 0 or 2: the version list is
  walked with `GPREV`/`GNEXV` and this version is moved within it (several `ROBJE`/`WOBJE` of the
  neighbours). NOT VALIDATED what this achieves.

## Calls in the rest, in order (not read)
`WRBUF`, `WBACK` x2, `RBUF`; `INSQB`, `USCPS`, `COPYS`, `SPACI`, `FINDQ`, `APPEQ` (queues);
`SHRIN` + `CUSED`; `GPREV`/`GNEXV` and several `ROBJE`/`WOBJE` pairs (version links);
`STDUO` + `WOBJE`, `GDIRA` at the end.

NOT VALIDATED: what block word 6 bits 2 and 6, word 7 bit 13 and `,B42` mean, so **when** a
close gives back all pages through DLSPA (it reads like the close of a file that is to be
removed, not checked); what bits 14 and 12 of entry word 0 mean (by their clearing at open
count 0: "open" marks).

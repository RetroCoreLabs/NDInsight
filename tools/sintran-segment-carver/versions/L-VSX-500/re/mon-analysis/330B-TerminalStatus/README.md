# MON 330B TerminalStatus (TERST) - the worker TRTER, L07

Static carve of the L07 worker for MON 330B, made to say what SINTRAN writes from byte 24 of the 22-word buffer
for a terminal with a user. Written 2026-12-25 for MON lane high (sintranx/ndmonlib BUGS M55). Tags: [V] read
in the bytes; [I] inferred from the bytes; [OPEN] not known.

## Where the worker is

- `TRTER=122606` (SYMBOL-1-LIST; `0xA586 T TRTER` in `l07-kallsyms.txt`, 0xA586 = 122606B). [V]
- `SINTRAN/OS/35-MON-CALL-LEVEL-AND-PAGE-TABLE.md` line 327: 330 TerminalStatus, `122606`, background level 1,
  page table "4 FPIT". [V, that table]
- Which image: at 122606 the candidates were disassembled (`nd100-dis -a -o -b 0<base>` on the byte-swapped carve).
  - `006-S3FS` / `012-S3SFS` (base 026000) land in the middle of a test pair: `LDA ,X 3` / `BSKP ZRO 160 DA` /
    `JMP 3`. That is not an entry.
  - `003-S3CP` / `013-S3SCP` (base 030000 / 026000) give a clean block start right after a pool of pointer words.
    It has its own frame (`,B -200`...), its own error exit, and `EXIT` at 123233.
  - So the worker is taken from `003-S3CP` (the MON-CALL-INDEX row says "resident / 003-S3CP" too). [I, structural
    coherence]
  - [OPEN] How this fits "page table 4" in doc 35 has not been checked live.
- Disassembly used: `segments/003-S3CP.bin`, byte-swapped, `nd100-dis -a -o -b 030000`, addresses 122606-123251.

## What the worker does (the parts that matter for bytes 24-43)

| Address | Code | Meaning |
|---|---|---|
| 122606-122610 | `LDX 102` (word 122710 = 144200), `SWAP SB DX`, `STX ,B -200` | B becomes 144200, a fixed work area; the caller's B is kept in 144000 (`,B -200`). [V code, I meaning] |
| 122611-122617 | `RADD CLD SL DA` / `STA ,B -177`; `LDA ,X 11` / `STA ,B -176`; `JAF`; else `SAA 174` / `JMP I 72` | `,B -177` := L; `,B -176` := the caller's word 11, the write pointer; if it is 0, error 174B. [V code, I meaning] |
| 122620-122653 | `LDA ,X 44` -> `,B -173`; `LDA ,X 12` -> `,B -174`; a table look-up by `,B -173` (`MPY 55` ...) | finds the target terminal's block (`,B -171`). [I] |
| 122751-122752 | `LDT ,X 12` (X = target block) / `STT ,B -175` | `,B -175` := word 12 of the target block: the address space used to read the text (passed in T to GET1L). [V code, I meaning] |
| 123112-123113 | `LDA 33` (word 123145 = 144744) / `STA ,B -173` | the text is read from address 144744 in that space. [V] |
| 123150-123151 | `SAA -12` / `STA ,B -171` | at most 10 words (20 bytes) of text. [V] |
| 123152-123155 | `LDT ,B -175`, `LDX ,B -173`, `JPL I 66` (pointer 123242 -> `015013` = `GET1L`), `JMP 63` | read one word at 144744 + n through GET1L; its error return goes to 123240 (`SAA 153`, error 153B). [V] |
| 123156-123171 | `MIN ,B -173`; `STA ,B -167`; `SHA ZIN SHR 10`; `SAT 15`; equal -> `SAA -1` / `STA ,B -171`, `LDA 54` (word 123243 = 023400) | if the HIGH byte is CR (15B), the word becomes `'` and 0 (023400), and this is the last word. [V] |
| 123172-123204 | `AND 51` (word 123244 = 000177) / `SAT 15`; equal -> `SAA -1` / `STA ,B -171`; `AND 43` (123245 = 177400), `ORA 43` (123246 = 000047) | if the LOW byte is CR, the word becomes the high byte and `'`, and this is the last word. [V] |
| 123206-123212 | `STA I ,X 40` (X = `,B -176`), `MIN ,B -176`, `MIN ,B -171`, `JMP -40` | store the word, step the write pointer, loop until 10 words or a CR. [V] |
| 123213-123233 | `JPL I 30` (pointer 123250 -> `006512` = `CPYTU`), `EXIT` | copy the built words to the user's buffer, then return. [V code; the length copied is `,B -177`/`,B -176`, I] |

`GET1L=015013`, `CPYTU=006512` and `PUT1L=015016` are SYMBOL-1-LIST names. [V]

## What this says about bytes 24-43 [I unless marked]

- The text is NOT built from a program name or a file name. It is copied word for word from address 144744 in the
  target terminal's address space. On lane 2 the command processor runs with B = 144200 (MON lane high's REGSA
  measurement), so 144744 is offset 544B into the command processor's per-terminal area. The guess is that this
  area holds the terminal's command line. [I]
- The copy runs until it meets a CR (15B), in either byte of a word. The CR is replaced by an apostrophe (`'`).
  When the CR is in the high byte, the low byte of that word is 0. [V]
- It copies at most 10 words (20 bytes, bytes 24-43). A line of 20 characters or more gets no apostrophe at all. [V]
- Nothing after the last word written is written by this loop. Bytes after the apostrophe keep what the user's
  buffer held, unless CPYTU copies more than the words built. [I; OPEN which, see the probe]
- Letters are not changed: no upper-casing is in the loop. [V for the loop; whatever stored the line may have changed them, OPEN]

## Predictions for the probe row (MON lane low, boot 8a, probe MONUS key P = own terminal)

Each line below is what the carve predicts, if 144744 holds the line as typed, starting at the command word. That
starting point is [OPEN]. MONUS fills the buffer with 052525 first.

| Typed at @ | Predicted bytes from 24 |
|---|---|
| `PMONUS` (control, measured before as `PMONUS'`) | `PMONUS'`, then the rest as filled (052525) |
| `PMON` | `PMON'` - the line as typed, not the file's full name |
| `(SYSTEM)PMONUS` | `(SYSTEM)PMONUS'` (15 bytes) |
| `pmonus` | `pmonus'` in small letters, unless the line is stored in capitals |
| `PMONUS A,B` | `PMONUS A,B'` - the parameters are on the line |
| key Q after `LIST-FILES ,,,` on the other terminal | `LIST-FILES ,,,'` |
| key Q after `DIRECTORY-STATISTICS PACK-ONE` | `DIRECTORY-STATISTIC` and `S` = the first 20 bytes, no apostrophe |

- If the probe shows only the command word (no prefix, no parameters), then 144744 holds a stored command name,
  not the line. The loop above still holds; only the meaning of 144744 changes.
- If the bytes after the apostrophe come back 0, CPYTU copies the whole work area. If they come back 052525, it
  copies only the words built.

## For IN-BCKMAN-XX-B02 on sintranx

The call was T=1 (own terminal), with the line `(211226B02-XX-01D:FLOPPY-USER)IN-BCKMAN-XX-B02`, which is 46
characters. If the carve's reading holds, bytes 24-43 are its first 20 characters, `(211226B02-XX-01D:FL`, with no
apostrophe. [I, wait for the probe]

## Not done

- The name words 0-7 and words 8-11 (1, 1, CPU minutes, minutes logged on; measured on lane 2) were not traced in
  this carve.
- The block at 123114-123132 (`LDA I 32`, bit test, compares with `,B -67`, `,B -141`) is [OPEN].
- Live check: a breakpoint at 123155 (after GET1L) on lane 2 would show the words read from 144744.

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

## Words 0-11 and the check before the text (added 2026-12-25)

The words are built in a work area and then copied out. Every store goes through one pool word, `145513`, which is
`UESCR` in SYMBOL-1-LIST. The pool word is reached as `STA I ,X <d>`; X is the word index in `,B -176`, and the
pool words at 123035, 123133 and 123247 all hold 145513. [V]

| Words | Code | What is stored |
|---|---|---|
| 0-7 | 122760-122766 `LDX 50` / `JPL I 50` (pointer 123034 -> `016561` = `FILSY`), then 122767-122776 a loop of `LDA I ,X 40` (pointer 123033 = 145116 = `WORKA`) / `STA I ,X 41` (pointer 123035 = `UESCR`) while X < 8 | the user name: a file-system call (FILSY) fills WORKA, and 8 words are copied from it. [V code; I that FILSY gives the name of the target's user. Lane 2 measured the name, an apostrophe, then left-over bytes: the left-over bytes are WORKA's old contents.] |
| index set | 122777-123000 `SAA 10` / `STA ,B -176` | the next word written is word 8. [V] |
| 8 | 123001-123021: X = target block; if its word 13 is non-zero: 3 when its word 0 is non-zero, else 4; if word 13 is 0: 2 when `,B -170` is 2, else 1 (`SAT 2` / `SKP IF DA UEQ ST` / `JMP 2` / `SAA 1`) | the terminal's mode. Measured 1 on lane 2. [V code; meaning I] |
| 9 | 123036-123044: `,B -167`, made 1 when it is more than 1 (`SAT 1` / `SKP IF DT LST SA` / `JMP 2` / `SAA 1`) | the state. Measured 1. `,B -167` is set at 122736-122747 from two calls through pointers 123025/123030; 1 when neither path applies. [V code; meaning I] |
| 10 | 123046-123064: (`,B -171` minus the word at pointer 123133's base ...), `RDIV` by 26B, then a scale through 123134-123136 | CPU minutes (measured: 1 after 60 s of CPU). The arithmetic is read; the inputs are [I]. |
| 11 | 123066-123110: two calls through pointers 123142/123143 (`GET1L` / its error exit), a double subtract, `RDIV` by the word at pointer 123133 + 33 | minutes logged on (measured 5). [I] |

### The check at 123114-123132: whose text may be shown

```
123112 LDA 33 / STA ,B -173      ; text address := 144744
123114 LDA I 32                  ; A := word 004266 = EXSEC (SYMBOL-1-LIST)
123115 BSKP ONE 0 DA             ; bit 0 of EXSEC set?
123116 JMP 32  -> 123150         ;   no: copy the text
123117 LDX 30  (word 123147 = 144111 = CURUS)
123120 LDT ,B -175 / JPL I 21    ; A := GET1L(target's space, 144111): the target terminal's CURUS
123123 LDT ,B -67                ; T := own 144111 (B = 144200, so ,B -67 = 144111 = CURUS)
123124 SKP IF DA UEQ ST / JMP 5  ; same user as the caller -> 123132 -> copy the text
123126 LDA ,B -141 / SAT 2       ; own 144037 = PASST (SYMBOL-1-LIST)
123130 SKP IF DA EQL ST / JMP 34 ;   not 2 -> 123165: text := "'" only
123132 JMP 16  -> 123150         ;   2 -> copy the text
```

[V for the code and the symbol names; I for their meaning:]

- When EXSEC bit 0 is off, every terminal's text is shown.
- When it is on, another terminal's text is shown only if that terminal's current user (CURUS) is the caller's own,
  or the caller's PASST word is 2. Otherwise bytes 24-25 become `'` and 0, and nothing more is written.
- This may explain an earlier lane-2 case where the text was only `'`. That is [OPEN]: the console idle at @ may
  simply have had an empty line.
- For the probe: EXSEC on the lane-2 pack is [OPEN]. If key Q (another terminal, another user) gives only `'`,
  this check is the reason. Log in as the same user, or as SYSTEM, to compare.

## Not done

- The inputs of words 10 and 11 (which counters) are not traced to symbols.
- Live check: a breakpoint at 123155 (after GET1L) on lane 2 would show the words read from 144744, and a read
  of 004266 would show EXSEC.

## Prediction for boot 8a's MONUS, A=37B, 22-word buffer (2026-12-25) [I from the carve above]

| Words | Expected |
|---|---|
| 0-7 | the target terminal's user name from WORKA, an apostrophe, then WORKA's left-over bytes |
| 8 | mode: 1 for a plain logged-in terminal (3 or 4 if target word 13 is set) |
| 9 | state: 1 |
| 10 | CPU minutes used |
| 11 | minutes logged on |
| 12-21 (bytes 24-43) | the text at 144744 in the target's space, word for word, up to the first CR, which becomes `'`; at most 10 words (20 bytes, and then no apostrophe) |

- The text is shown only if EXSEC bit 0 is off, or the target's current user is the caller's,
  or the caller's PASST is 2. Otherwise bytes 24-25 are `'` and 0.
- Words after the apostrophe keep what the buffer held, unless CPYTU copies more [OPEN].
- That 144744 holds the last command line as typed is [I]. A breakpoint at 123155 on lane 2
  shows the words read.
- **For the build:** words 10-11 need the CPU-time and logon-time counters. Their inputs are not
  traced to symbols [OPEN]. Use MONUS's measured values.

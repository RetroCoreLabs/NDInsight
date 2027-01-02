# How the COSMOS file server refuses an operation

What D100's file server (`*FA-SERVER`, program `COS-FA-SERV-E04`, on SINTRAN K in the RetroCore emulator) answers when a client opens a file that does not exist and goes
on anyway, and what the code `4104` in such answers means.

## The answers

The client sent the usual steps of a read for a file that exists and for one that does not. All refused answers, in order:

```
OpenFile      07F0 0002 81 00 9169 92 0005 92 0002  F2 0001  A2 002E  F2 00FF 00
SetBlockSize  07F0 0002 82 00 9169 92 0007 92 0003  F2 0001  A2 4104  F2 00FF 00
SiiiSpecial   07F0 0002 83 00 9169 92 000C 92 0004  F2 0001  A2 4104  F2 00FF 00
ReadFile      07F0 0002 84 00 9169 92 0008 92 0005  F2 0001  A2 4104  F2 00FF 00
```

The answer to a `ReadFile` that works has no selector 1:

```
ReadFile      07F0 0002 84 00 914C 92 0008 92 0005           F2 00FF 8C
```

So a refusal is an answer on the very step that failed. A client that does not look at selector 1 goes on, gets a refusal for each further
step, and then waits for data that never comes.

## What the parts are

The body is a row of QFORM selectors and values: `0xF2` is a selector with a two-byte field number, `0xA2` a two-byte integer.

- **`F2 0001` (selector 1) marks a refusal.** An answer that succeeds leaves selector 1 out. In a complete read of a file it does not occur
  once.
- **The value after it is a SINTRAN error number.** `A2 002E` = 46 = "NO SUCH FILE NAME".
- **`81 00`, `82 00`, `83 00`, `84 00`** is the session byte, one higher for each operation.
- **`9169`**, the word after it, is the same in all answers of one run and another in the next run (`914C`, `9169`, `9186`, `91A3`).
  [COS-FA-SERV-E04-Analysis.md](COSMOS-RE/Analysis/COS-FA-SERV-E04-Analysis.md) finds no place where the server writes it: it looks like
  what was left on its stack.
- Two missing names (`NOSUCH:LIST` and `ZZTOP:DATA`), and the same name twice, gave the same bytes except for that word. Nothing in the
  refusal comes from the name.

## `4104` means: no file is open

A file entry was reserved and the block size set, with **no `OpenFile`** in between, for a file that exists (`CHATSV:LIST`):

```
ReserveFileEntry  07F0 0002 80 00 9081 92 0002 92 0001           F2 00FF     <- ACCEPTED, no selector 1
SetBlockSize      07F0 0002 81 00 9081 92 0007 92 0002  F2 0001  A2 4104  F2 00FF
```

The reserve was accepted, nothing had failed, and the next operation still got `4104`. So the value does not say that something failed
earlier; it says that the operation needs an open file and there is none. After a refused `OpenFile`, `SetBlockSize`, `SIII-special` and
`ReadFile` all report the same.

`4104` hexadecimal is 16644, or 040404 octal. It is not an error number from any list that was looked at:

| It is not | because |
|---|---|
| an XMSG error as the TAD driver converts it | the rule is `41000B OR (-XMSG code)` (`20-COS-TAD-POF-CODE.NPL` lines 625-627), at least 16896 |
| an XROUT error | `XRXXX = 041100B` = 16960 (`SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`); `XMXRUNN` = 16962, `XMXRDDF` = 16963 |
| an ordinary SINTRAN file error | those seen are small: 0, 46, 48, 97, 129, 197, 211 ([protocols/fa-qform.json](protocols/fa-qform.json)) |
| a word of XMSG options | the options are in bits 7 to 15; bit 2, which is set here, is none of them |

The file server's program, `COS-FA-SERV-E04.PROG`, holds the pattern five times (`ram:169b`, `1839`, `5163`, `5260`, `545c`), none of them
in code that is known to be reached. The answers are built at `ram:0a41` and `ram:2403`; where the value comes from has not been found.

A search for `4104` in a hex dump also hits `02 41 | 04 06`, which is the end of one header word and the start of the next.

## The names of the operations

They stand in the server's program as one table of texts (`BANK2::8731` onwards): `File-entry-disconnect`, `Reserve-file-entry`,
`Release-file-entry`, `Change-file-entry-id`, `Open-file`, `Close-file`, `Set-block-size`, `Read-file`, `Write-file`, `Create-file`,
`Delete-file`, `SIII-special`, `Device-function`. See
[FA-COMMAND-NAMES-READ-FROM-BINARY-2026-08-06.md](FA-COMMAND-NAMES-READ-FROM-BINARY-2026-08-06.md).

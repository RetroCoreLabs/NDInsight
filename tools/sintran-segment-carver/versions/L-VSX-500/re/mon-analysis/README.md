# Monitor calls read from the SINTRAN III L07 code

One folder per monitor call, with a `README.md` (what the call does, how it is reached, its parameters), and for most calls an `.ASM`
listing and a `.pseudo.c` model. The full list of calls and folders, made from the carved monitor-call table `MCTAB`, is
[../MON-CALL-INDEX.md](../MON-CALL-INDEX.md).

Good places to start:

- [GOLDEN-PATH.md](GOLDEN-PATH.md) - how a call gets from the program to its worker.
- [../TASK-05-results.md](../TASK-05-results.md) - parameters of 31 little-known calls in one page.
- [../TASK-05-mismatches.md](../TASK-05-mismatches.md) - where monitor-call code lives, and mistakes that are easy to make.

**How a call finds its worker.** An ND-100 call N goes `ENT14` -> `GOTAB[N]` -> (224 of the 256 words are `MFELL`) -> `CALLP` ->
`MCTAB[N]` = the worker. `GOTAB` is at `071233B` in `026-S3IMPIT` / `017-S3SMPIT`, `MCTAB` at `005620B` in `044-S3IDPIT`. An ND-500 call 400B-440B
goes to word `040041B + N` in `030-S3SM5`. The level-12 calls 500B-523B are in `026-S3IMPIT`.

## MON 60B / N500M (the ND-500 monitor call)

The folder [`60B-N500M/`](60B-N500M/README.md) has one folder per subfunction (README + `.pseudo.c` + verbatim `.npl`), the `5IFUNC`
dispatch table,
the list of documented subfunctions, and [the call seen from both ends](60B-N500M/60B-CROSS-ANALYSIS-caller-vs-worker.md). The
ND-500 system monitor that `5NOPAR` hands the call on to is in
[`../ND500-SYSTEM-MONITOR/`](../ND500-SYSTEM-MONITOR/README.md). The `re/` tree index is
[`../README.md`](../README.md).

## Little-known ND-100 calls

The worker is the word in `MCTAB`, with its name from the L07 symbol lists.

| MON | Folder | Worker |
|-----|--------|--------|
| 5B | [005B-ReadScratchFile](005B-ReadScratchFile/README.md) | 102021B RDISK |
| 6B | [006B-WriteScratchFile](006B-WriteScratchFile/README.md) | 102023B WDISK |
| 13B | [013B-ClearInBuffer](013B-ClearInBuffer/README.md) | 044120B CIBUF |
| 14B | [014B-ClearOutBuffer](014B-ClearOutBuffer/README.md) | 044125B COBUF |
| 15B | [015B-Undocumented](015B-Undocumented/README.md) | 103417B SETUP |
| 42B | [042B-Undocumented](042B-Undocumented/README.md) | 103037B OLDOP |
| 45B | [045B-DefineBreakpoint](045B-DefineBreakpoint/README.md) | 002235B BDBRK |
| 51B | [051B-DMACBreakpoint](051B-DMACBreakpoint/README.md) | 014263B GBRKD |
| 67B | [067B-OutBufferSpace](067B-OutBufferSpace/README.md) | 044231B OSIZE |
| 74B | [074B-SetStartByte](074B-SetStartByte/README.md) | 103720B SETBY |
| 75B | [075B-GetStartByte](075B-GetStartByte/README.md) | 104005B REABT |
| 120B | [120B-WriteToFile](120B-WriteToFile/README.md) | 026407B XWFIL |
| 144B | [144B-DeviceFunction](144B-DeviceFunction/README.md) | 026354B MAGTP |
| 304B | [304B-SendSIBASMessage](304B-SendSIBASMessage/README.md) | 103675B (no name found); the folder's listing is NPL source of another version |
| 313B | [313B-InBufferState](313B-InBufferState/README.md) | 110543B (no name found); the folder's listing is NPL source of another version |
| 327B | [327B-FileSystemFunction](327B-FileSystemFunction/README.md) | 111563B MFFSC |

Some of these folders still describe the way to the worker with words read at `071233B` in the resident common-code image. That is
not `GOTAB`; where a folder and this table disagree, this table is right.

## Little-known ND-500 calls

| MON | Folder | Worker |
|-----|--------|--------|
| 410B | [410B-FixInMemory](410B-FixInMemory/README.md) | 131722B MO410 |
| 411B | [411B-MemoryUnfix](411B-MemoryUnfix/README.md) | 132124B MO411 |
| 413B | [413B-FileNotAsSegment](413B-FileNotAsSegment/README.md) | 133020B MO413 |
| 416B | [416B-SaveND500Segment](416B-SaveND500Segment/README.md) | 133310B MO416 |
| 417B | [417B-MaxPagesInMemory](417B-MaxPagesInMemory/README.md) | 133426B MO417 |
| 425B | [425B-SetProcessName](425B-SetProcessName/README.md) | 135154B MO425 |
| 426B | [426B-GetProcessNo](426B-GetProcessNo/README.md) | 135235B MO426 |
| 427B | [427B-GetOwnProcessInfo](427B-GetOwnProcessInfo/README.md) | 135341B MO427 |
| 500B | [500B-StartProcess](500B-StartProcess/README.md) | level-12 handler in S3MPIT |
| 501B | [501B-StopProcess](501B-StopProcess/README.md) | level-12 handler in S3MPIT |
| 505B | [505B-GetTrapReason](505B-GetTrapReason/README.md) | level-12 handler in S3MPIT |
| 510B | [510B-CallSwapper](510B-CallSwapper/README.md) | level-12 handler in S3MPIT |
| 511B | [511B-DVIO](511B-DVIO/README.md) | level-12 handler in S3MPIT |
| 512B | [512B-XMSGCallA](512B-XMSGCallA/README.md) | level-12 handler in S3MPIT |
| 513B | [513B-XMSGCallB](513B-XMSGCallB/README.md) | level-12 handler in S3MPIT |
| 515B | [515B-MultipleDataTransfer](515B-MultipleDataTransfer/README.md) | level-12 handler in S3MPIT |

The listings in the folders 410B-427B, except 413B's page, were made with the wrong table start (byte `0x60` instead of word `040041B`).
They show the code of another call, and 425B-427B are not empty as their pages say. The addresses in this table were read in the
right table.

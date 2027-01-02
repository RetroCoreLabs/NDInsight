# ND-500 and ND-100: how they talk to each other - overview and index

This page is the way in to everything in this repository about how the ND-100 and the ND-500 (or ND-5000) work together in SINTRAN III: the monitor calls in both
directions, the message block in shared memory, the control store, loading a domain, the swapper, and traps. It gives the main facts with their addresses, says where each is
described in full, and ends with a list of what is not known.

The version is SINTRAN III **L07** (`L-VSX-500`) and ND-500 monitor **J04**, unless something else is said. Numbers with a `B`, and addresses without a mark, are octal. The ND-100 side (segments, dispatch of monitor calls) is in
[../CARVING-HANDOFF.md](../CARVING-HANDOFF.md).

Contents: [1 How sure](#1-how-sure-a-statement-is) · [2 ND-500 to ND-100](#2-from-the-nd-500-to-the-nd-100-level-12) · [3 ND-100 to ND-500](#3-from-the-nd-100-to-the-nd-500-mon-60b) ·
[4 Monitor calls](#4-where-the-nd-500-monitor-calls-are-handled) · [5 Loading a domain](#5-loading-and-running-a-domain) · [6 Traps](#6-traps) ·
[7 Answers and microcode](#7-the-answers-of-mon-60b-and-microcode-facts) · [8 Swapper](#8-the-swapper) · [9 ND-5000 and octobus](#9-nd-5000-octobus-and-domino) ·
[10 Linker](#10-the-nd-linker-b01) · [11 Not known](#11-what-is-not-known) · [12 All pages](#12-all-pages)

---

## 1. How sure a statement is

| Mark | Means |
|---|---|
| **bytes** | read in the program code (a carved `.bin`) |
| **symbol** | read in a symbol table. It gives a value, not a layout |
| **NPL** | from NPL source. The source is another revision than the L07 code: good for the logic, not for addresses |
| **manual** | from an ND manual |
| **inferred** | reasoned from other facts |
| **emulator** | seen only when SINTRAN ran on an emulator |

`[V]` in the pages means verified in bytes or in the source named, `[I]` inferred.

---

## 2. From the ND-500 to the ND-100: level 12

### 2.1 The way a monitor call takes

```
ND-500 executes a monitor call
  -> the microcode stops the process, sets STOPR, writes MCNO and the parameters in the message in 5MPM,
     sets the status to ANSWER (3) and clears 5ILOCK
  -> interrupt to the ND-100 on level 12
  -> 5STDRIV    (MP-P2-N500.NPL:659)        L07 135010
  -> checks for power fail and errors, then goes through the queue from MAILINK
  -> CHN5STATUS (MP-P2-N500.NPL:730-759)    L07 135205
  -> on ANSWER: DECOMESS (:803-818)         L07 135361
  -> STOPR = MOCALL (1) or 5FMOCALL (3): MCHANDEL (:1251-1406)   L07 137206
  -> MCHANDEL reads MCNO (offset 13B) and saves it in SMCNO (offset 37B)
  -> 500B <= MCNO <= 523B: the jump table of section 2.2
     otherwise NORMMC (:1277) -> 5RRTWT -> level 1 / the background monitor
  -> back through MONICO (CC-P2-N500.NPL:363-372, L07 023030):
     writes FUNCV, KFLIP, MICFU = 3MONCO (24B), status MSGN500 (1), PSTAT = 5ACTIVE, then XACTRDY -> LCON5 = 5
```

The four routines are in `017-S3SMPIT` and `026-S3IMPIT` (the same bytes, load address `32000B`). Listing:
[ND500-LEVEL12-RETURN-PATH.ASM](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-LEVEL12-RETURN-PATH.ASM). Other names in that area: `NORMM=137167`, `N5MPA=137525`, `N5FUD=137727`.

**The completion is an interrupt, not a poll.** `5STDRIV` reads `RSTA5` only for the error bits (4 `5PAGF`, 6 `5DMAER`, 7 `5PFAIL`, 8 `5POWOF`) and then always empties the queue; the message field `N5STA` tells what the
answer is. `RSTA5` has no "finished" bit (`XC-P2-N500.NPL:41-45`). [CARVE-ANSWER-Q7-COMPLETION-POLL-VS-INTERRUPT.md](CARVE-ANSWER-Q7-COMPLETION-POLL-VS-INTERRUPT.md).

**When SINTRAN says `ND-500(0) timeout`:** `N500TMR` (`RP-P2-N500.NPL:300-341`, at 127642-127660) finds that `RN5STATUS` is not `ANSWER` and `MAILINK.X5BRK` is 0, and raises `N5TIMOUT` (`2000B`); or
`MP-P2-N500.NPL:362` and `:545` find bit `5ALIVE` of `CPUAVAILABLE` cleared. So three things are needed: the message status becomes `ANSWER`, `5ALIVE` is set, and a level-12 interrupt comes whose `IDENT PL12` points through `ITB12` (`153563B`) to a real datafield.

### 2.2 The jump table for 500B-523B

Read in the bytes of both segments, and every address has its name in `SYMBOL-2-LIST`:

- the routine is `N5MPA=137525B`: saves MCNO in `137665B`, checks the range (`137532B`-`137537B`, limits `000500` and `000523` at `137623B`/`137624B`), subtracts 500B (`137543B`) and jumps with `RADD SA DP` into 20 `JMP I`
  instructions at `137545B`-`137570B`;
- their pointer table is at `137625B`-`137650B` (file offset `0x1172A`);
- MON 347B is tested first (`137621B`) and goes to `050211B` = `5SERV`; `[137610B]=023030B` = `MONIC`.

| MON | Address | Name | Folder |
|---|---|---|---|
| 500B | `140356` | STAPR/SWITP | [500B-StartProcess](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/500B-StartProcess/) |
| 501B | `140511` | NSTOP | [501B-StopProcess](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/501B-StopProcess/) |
| 502B | `140356` | SWITP | same code as 500B |
| 503B | `141272` | NINST (inner entry `XNINS=141277`) | [503B-InputString](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/503B-InputString/) |
| 504B | `141027` | NOUTS, the same entry as DVIO (`OSTRS=141205` is an inner routine) | [504B-OutputString](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/504B-OutputString/) |
| 505B | `141633` | GERRC | [505B-GetTrapReason](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/505B-GetTrapReason/) |
| 506B | `141716` | 5SIBM | |
| 507B | `142033` | SPRIO | |
| 510B | `142153` | SWMC | [510B-CallSwapper](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/510B-CallSwapper/) |
| 511B | `141027` | DVIO/NOUTS | [511B-DVIO](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/511B-DVIO/) |
| 512B | `142253` | A5XMS | [512B-XMSGCallA](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/512B-XMSGCallA/) |
| 513B | `142253` | B5XMS, same code as 512B | [513B-XMSGCallB](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/513B-XMSGCallB/) |
| 514B | `140563` | M5TMO | [514B-ND500TimeOut](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/514B-ND500TimeOut/) |
| 515B | `143445` | 5MTRA | [515B-MultipleDataTransfer](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/515B-MultipleDataTransfer/) |
| 516B-523B | `137651`-`137663` | M516-M523 | not implemented: six stubs that all go to `NORMM` through `[137726B]`, as a number outside the range does through `[137620B]` |

Limits in the source: `L12MIN=500`, `L12MAX=523`, `CERN=376`, `N5SWAP=377` (`MP-P2-N500.NPL:1269-1273`, table at 1385-1390). Every number, also those below 500B: [ND500-TO-SINTRAN-MON-MAPPING.md](ND500-TO-SINTRAN-MON-MAPPING.md).

### 2.3 Message fields and status values

From [`swapper/N500-SYMBOLS.SYMB`](swapper/N500-SYMBOLS.SYMB) (names cut to five characters):

| Field | Offset | | Field | Offset |
|---|---|---|---|---|
| `N5STA` status | `000002` | | `STOPR` stop reason | `000011` |
| `SENDE` sender | `000003` | | `NUMPA` number of parameters | `000012` |
| `X5CPU` | `000004` | | `MCNO` monitor call number | `000013` |
| `X5ACT` | `000005` | | `MSWMC` | `000014` |
| `MICFU` function for the microcode | `000006` | | `TRAPN` trap number | `000016` |
| `KFLIP` (answer) | `000011` | | `SMCNO` saved MCNO | `000037` |
| `FUNCV` (answer) | `000013` | | | |

`X5CPU` and `X5ACT` belong to the per-CPU block `MAILINK`, not to the message.

| Status | Value |
|---|---|
| free (no symbol; inferred from the manual) | 0 |
| `MSGN500` - message to the ND-500 | 1 |
| `WAITING` - the ND-500 is working on it | 2 |
| `ANSWER` | 3 |
| `5ERANSWER` - answer with error | 4 |

Other values: `MOCAL=1`, `TRAPC=2`, `5FMOC=3`; MICFU `3STAR=23B`, `3MONC=24B`, `3TRAC=25B`, `3WMON=26B`, `3MONO=34B`, `33MON=46B`; the stop reason is also bits 10-14 of `RSTA5`, mask `037000B`.

The symbol file is a flat, sorted list. Equal values (`FUNCV` and `MCNO`, `KFLIP` and `STOPR`, `N5STA` and `WAITI`) are different name spaces, not errors. The whole message with every function code is in
[ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md).

Some older texts describe a "TAG protocol" where codes 8, 9 and 16 mean monitor call, page fault and operation complete. There is no such protocol, neither in the hardware nor in SINTRAN.

---

## 3. From the ND-100 to the ND-500: MON 60B

The ND-500 monitor (`ND-500-MON:PROG`, on the ND-100) starts, stops, loads and examines the ND-500 with **MON 60B (`N500M`)**. Nearly every command goes this way.

### 3.1 The chain

| Step | Where |
|---|---|
| The only `MON 60` instruction of the monitor program | `146256B` in `MON-DEBUG:PROG` J04; the program has no `IOXT`, so it never touches the 3022 registers itself |
| How the wrapper uses it | A = address of the parameter list (`AAA -173`); skip return (`JMP 2`) = good, direct return (`JPL I 23`) = error; `JMP -21` goes back to `146254` to try again. On error `002032B` (constant at `146304`, `ECSLOAD`, "CONTROL STORE MUST BE LOADED") the code at `146244` loads the control store. What the second constant `004017` at `146305` means is not known |
| Dispatch in SINTRAN | `GOTAB[60B]` = `MFELL` (`072114B`) -> `CALLP` (`032201B`) -> `MCTAB[60B]` (word `005700B`) = `N500M=030416B` |
| The worker | `030416B` in `050-S3I5PIT` (load address `26000B`). PIT 5 has MON 60 at pages 13-17 and the system monitor from page 20 (`40000B`): ND-860230-6-EN section 8.2. It checks the range (`177B`) and jumps by table |
| The subfunction table | `5IFUNC`, 128 entries (`5P-P2-MON60.NPL`), all described in [60B-5IFUNC-dispatch-table.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/60B-N500M/60B-5IFUNC-dispatch-table.md), one folder for each |
| On to the system monitor | `5NOPAR` -> `FPT2ENTRY=040003B` in `030-S3SM5` (load address `40000B`): `125001 JMP I 1` through `[040004]` = `142231B` = `5FP2E` |
| The operations | `FUNCS=142031B`, 128 entries, numbered as `5IFUNC`: [FUNCS-dispatch-table.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/FUNCS-dispatch-table.md) |
| The 3022 bus interface | the driver from `051023B` (`WADR`, `WRDAT`, `RDATL`, `REDAT`, `WRTAG`, `RSTAT`): [ND500-3022-IOX-INTERFACE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-3022-IOX-INTERFACE.md) |
| The message and its activation (`ACT50`) | [ND500-5MPM-MESSAGE-AND-ACTIVATION.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-5MPM-MESSAGE-AND-ACTIVATION.md) |

`N500M` has its name in `SYMBOL-2-LIST`, not in `N500-SYMBOLS`. In the common-code overlay the same address `030416B` is a block of data (`N500M, CMD, NSECT, MNBLK, NOOK, DSKAD, 0PCOU, MPAGS, PGCOP, STOP, PAGTA, SECTA`).
The command table of the monitor program is in section 5.1, and the two sides are compared in
[60B-CROSS-ANALYSIS-caller-vs-worker.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/60B-N500M/60B-CROSS-ANALYSIS-caller-vs-worker.md).

Subfunctions 100B and 101B (`RRFLAG`, `WWFLAG`) do not cross the 3022: they read `FF500=166004B` and write `FT500=166002B` in the data segment of the process. The regular traffic on an idle ND-500 is the watchdog, `3RMICV`
(MICFU = 1, SENDE = -1). [CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md](CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md).

### 3.2 The shared memory

`MEMORY-CONFIGURATION` works without a loaded control store. Output of J04 on the RetroCore emulator:

```
   PART       WIDTH        N100   N500P  N500D
     0B      0B-  7777B      Y      Y      Y     (part 0 = pages 0..7777B, all three ports)

                             PAGE          WORD(ND-100)   BYTE(ND-500)
                        ND-100  ND-500
ND-500 address zero:    004100  000000    00010200000    00000000000
ND-500 register block:  004212  000112    00010424000    00000450000
Physical segment table: 004252  000152    00010524000    00000650000
WIP/PGU table:          004211  000111    00010422000    00000444000
```

- ND-100 page = first page + ND-500 page. The first page (`4100B` here, word `010200000B`) is the parameter "ND-100 page number for ND-500 physical address 0" of `DEFINE-MEMORY-CONFIGURATION`, so it differs from one installation to the next.
- The ND-100 counts words, the ND-500 bytes. One page is 1024 words = 2048 bytes.
- The register block of the ND-500 is in this shared memory (word `010424000B` here), not behind IOX instructions.

### 3.3 The control store

**What it is.** The ND-500 has a writable control store: an ND-500 with nothing loaded does not work. The microprogram is the file `(SYSTEM)CONTROL-STORE:DATA` (ND-05.012.01 section 16.4, line 2852): 8 K words of 144 bits = 18 bytes, 8192 x 18 =
147456 bytes. The ND-5000 uses 16384 words of 128 bits, and the two cannot be exchanged. The normal start is `MASTER-CLEAR`, `MICRO-START 0`, `LOAD-SWAPPER SWAPPER`, `START-SWAPPER`, `GIVE <pages>` (lines 2861-2872).
`LOAD-CONTROL-STORE CONTROL-STORE,16010,200` is for a user's own microcode; the default size is 20000B words. ND made the file with its microcode assembler `@N500-8K-ASSEM` (section 14.8) from `:SYMB` files and the tables `N500-MNE-SYMBOLS:SYMB` and
`N500-MNE-VALUES:DATA`; the default output file is `N500-MICRO-OBJEC:DATA`.

**How SINTRAN sees that it is missing.** The driver reads the interface status (`RSTA5`, IOX device+2). **Bit 9 (`001000B`, `5CLOST`, "micro clock stopped") set** means not loaded, and gives `ECSLOAD` (`2032B`). A ready ND-500 that does nothing has bit 9, bit 5 (`5ILOCK`) and the error
bits clear. Without the file the monitor prints `> Loading Control Store`, `Error when loading Control Store`, `NO SUCH FILE NAME`; the command `VERSION` tries for ever, and the machine must be started again. A real machine without an ND-500 prints
`No ND-500(0) CPU found`. [ND500-CONTROL-STORE-GATE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-CONTROL-STORE-GATE.md). The whole load with its verify pass: [ND500-CS-LOAD-TRACE-FINDINGS-2026-07-16.md](ND500-CS-LOAD-TRACE-FINDINGS-2026-07-16.md).

**Which product it is.** One diskette for each CPU model, not part of the system package ND-211305 (ND-860230-6-EN section 1.2, lines 353-368):

| Product | CPU | Microprogram version | Type |
|-------------|----------------|----------------------|-------------|
| ND-210786 D | ND-550/560/570 | 15211 | ND-500/2 |
| ND-210787 D | ND-530 | 15311 | ND-500/2 |
| ND-210701 F | ND-580 | 15111 (revision H: 15113) | ND-500/2 |
| ND-211272 C | ND-5200 | 11529 | ND-5000 |
| ND-211273 C | ND-5400 | 11629 | ND-5000 |
| ND-211274 C | ND-5500 | 11729 | ND-5000 |
| ND-211275 C | ND-5700 | 11829 | ND-5000 |
| ND-211276 C | ND-5800 | 11929 | ND-5000 |

The version number is a family and a revision (ND-05.012.01 section 16, lines 2271-2276):

| Family | Meaning | Machine |
|----------------|----------------------------------------------|-------------------|
| 103xx | CX | ND-500/1 |
| 104xx | AX option | ND-500/1 |
| 105xx | standard | ND-500/1 |
| 106xx | CX and AX option | ND-500/1 |
| 15xxx | ND-530/550/560/570/580 | ND-500/2 |
| 11xxx | ND-5200 to ND-5800 | ND-5000 |

The AX option adds the instructions for array processing. Free space for a user's microcode: 13000B-17777B with 105xx and 103xx, 16000B-17777B with 104xx and 106xx.

File names on the diskettes: `CONT-STORE-15xxx:DATA` for the ND-500 (ND-30.003.007 lines 3546-3642, installed with `@COPY-FILE CONTROL-STORE:DATA,CONT-STORE-151:DATA`) and `MIC-5xxx-2-500:DATA` for the ND-5000 (`@COPY-FILE CONTROL-STORE:DATA (211:)MIC-5xxx-2-500:DATA`). The M release
also has `(21):CONT-STORE:DATA`. From version K a system with several CPUs uses `CONTROL-1-STORE:DATA`, `CONTROL-2-STORE:DATA`; a system with one CPU uses `CONTROL-STORE:DATA` unless `CONTROL-1-STORE:DATA` exists (K release information, section 17.7.13).

---

## 4. Where the ND-500 monitor calls are handled

**500B-523B:** section 2.2. **400B-440B:** word `040041B + N` of `030-S3SM5` holds the address of the code:

| MON | Address | | MON | Address |
|---|---|---|---|---|
| 262B GetSystemInfo | `110066` | | 420B GetUserRegisters | `133600` |
| 264B ND500ReadFile | `122247` | | 422B GetScratchSegment | `134066` |
| 265B ND500WriteFile | `122464` | | 423B CopyCapability | `134205` |
| 266B ND500MagTape | `122640` | | 425B SetProcessName | `135154` |
| 410B FixInMemory | `131722` | | 426B GetProcessNo | `135235` |
| 411B MemoryUnfix | `132124` | | 427B GetOwnProcessInfo | `135341` |
| 412B FileAsSegment | `132224` | | 436B SetND500Param | `136766` |
| 413B FileNotAsSegment | `133020` | | 437B GetND500Param | `137017` |
| 416B SaveND500Segment | `133310` | | | |
| 417B MaxPagesInMemory | `133426` | | | |

Some pages and listings in `mon-analysis` start the table at byte `0x60` instead. They then show the code of another call, and say that 425B, 426B, 427B, 436B and 437B are missing. That is wrong.

**Calls with a worker on the ND-100 side** (`MCTAB`, at `005620B` in `044-S3IDPIT`):

| MON | Worker | Segment |
|---|---|---|
| 60B N500M | `N500M=030416` | `050-S3I5PIT` |
| 157B SegmentToPageTable | `ENTSG=067764` | resident / `025-S3IRPIT` |
| 262B GetSystemInfo | `CPUST=063022` | `006-S3FS` |
| 264B | `500RF=026375` | `006-S3FS` |
| 265B | `500WF=026401` | `006-S3FS` |
| 266B | `500MT=026351` | `006-S3FS` |
| 322B GetSegmentNo | `GSGNO=041424` | resident / `003-S3CP` |

The full list: [MON-CALL-INDEX.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/MON-CALL-INDEX.md).

---

## 5. Loading and running a domain

### 5.1 `RECOVER-DOMAIN`, seen from the monitor calls

The MON 60B calls of one `RECOVER-DOMAIN` of the LINKAGE-LOADER (L07, ND-500 monitor J04, recorded on the RetroCore emulator). All come from
`146256B` in the monitor program, its only MON 60 instruction. MON 60 takes its parameters the FORTRAN way: A points at a parameter list whose first entry is the address of the
function code (`Developer/MON/calls/60B_N500M.yaml`).

| # | Code | Subfunction |
|---|---|---|
| 1 | `017` | list open files |
| 2 | `046` | IDEFSWAP - define swap file (from a `define-swap-file` in the same session) |
| 3 | `050` | (test function) |
| 4 | `055` | **ISPLACE - START-PLACE** |
| 5 | `006` | **ISEGLOAD - load (place) one segment** (`:PSEG`) |
| 6 | `006` | **ISEGLOAD - load (place) one segment** (`:DSEG`) |
| 7 | `056` | **IEPLACE - END-PLACE** |
| 8 | `142` | (redefine default infant file) |
| 9 | `077` | IRMESS - read message |
| 10 | `170` | read ND-500 CPU type and microprogram version |

In the monitor program J04 the calls are made here (bank 1):

```
043547 -> subfn 140
043552 -> subfn 055  START-PLACE
043571 -> 042115  segment loader -> 042230 -> subfn 006  ISEGLOAD
044031 -> 042115  segment loader -> 042535 -> subfn 006  ISEGLOAD
044062 -> subfn 056  END-PLACE
```

`006` is called from two places only, both in the routine at `042115` (445 words). That routine has no `MON` and no `IOX` instruction. All 159 places in bank 1 that call a MON 60 thunk, with their
subfunction, can be listed with `tools/sintran-segment-carver/thunkmap.py`. See
[nd-500-mon/RECOVER-DOMAIN-WORKER-AND-SEGMENT-LOAD-CARVED-2026-08-02.md](nd-500-mon/RECOVER-DOMAIN-WORKER-AND-SEGMENT-LOAD-CARVED-2026-08-02.md).

**The command dispatch of `MON-DEBUG:PROG` J04** `[V]`:

- handler address = `bank2[020671B + ordinal]`, one word per command, 151 commands;
- the ordinals come from an array of 3-word descriptors at bank 2 `011547B`-`012453B` (name pointer, zero, byte length); the command strings start at `012454B`;
- the dispatch is three words at bank 1 `003260B`: `RADD CLD SA DX` / `LDX I ,X 50` / `JMP ,X 0`. `057050` has I=1 and X=1, which on the ND-100 is post-indexing: the
  address is `M[P+disp] + X`;
- RECOVER-DOMAIN is ordinal 8 -> handler bank 1 `003577B` -> routine bank 1 `030302B`, and comes back to the command loop at `003527B`. `012533B` in **bank 2** is its command string, not code.

All commands: [nd-500-mon/COMMAND-DISPATCH-TABLE-CARVED-2026-08-02.md](nd-500-mon/COMMAND-DISPATCH-TABLE-CARVED-2026-08-02.md).

### 5.2 No part of the placing reads the contents of a segment

```
RECOVER-DOMAIN -> 042115 loader -> subfn 006
  -> [worker]  5IFUNC[006] ISEGLOAD (copies the name) -> 5NOPAR -> FPT2ENTRY
  -> [sysmon]  5FP2E @142231 -> FUNCS[006] = SGLOA @142637 -> the segment place
```

- **`ISEGLOAD`** copies the segment **name** into the MON 60 buffer (`5P-P2-MON60.NPL:031625`). In the table `5IFUNC` (`5P-P2-MON60.NPL:1320`) index `006` = `ISEGLOAD`, `007` = `IPLSWAPPER`
  (place swapper), `055` = `ISPLACE`, `056` = `IEPLACE`, `160` = `IN5SEGLOAD` (a second segment load). It is called with five parameters, three of which are addresses where SINTRAN may write back.
- **`5NOPAR`** (`s3vs-4.symb:78722`, `034337`) finds the process number, saves the user's `RSEGM`, gets into the ND-500 data segment, copies the MON-call info block there
  (`*MOVAA`, `5DFSIZE` words, "SAVE MONCALL INFO ON ND-500 DATA SEGM.") and does `CALL FPT2ENTRY`. No disc access.
- **`FPT2ENTRY`, "ENTER ND-500 SYSTEM MONITOR"**, goes to segment `030-S3SM5`. That segment is the system monitor *for* the ND-500 and is **ND-100 code, run by the ND-100**. Its load address is `40000B`
  (`FPT2E = 40000+3` in `s3vs-4.symb:76989`); word `040003` is `125001 JMP I 1`, through the pointer at `040004` to `142231B` (`5FP2E`).
- **`SGLOA`** (457 words) has one `MON` instruction: `MON 43` (CLOSE) at `143517`. It opens a file at `143352` through the helper at `100732` (`MON 50` at `100735`) and closes it, with no read
  between. It fills in the tables of section 5.3.
- After the return, `FUNCS[006] = RET5` (table at `034534`) does nothing.

The `RFILE` calls in `030-S3SM5` (`154026`, `154255`, `154334`, `155120`, `155216`, `155375`) belong to `CSLOA` (`FUNCS[037] @153441`, load control store), which reads the microcode file.
`FUNCS[040] = DEFMC @155742` ends that body. The other operations of the 60-entry table `FUNCS` work on registers, memory (logical, physical, examine, deposit, physical segment),
control store, place, swapper, swap file, processes, name segments and memory configuration. None reads a file into ND-500 memory; the data comes from the caller (`PMWRI`, `DMWRI`, `AMEMW`, `WPHSG`) or goes back to it (`RPHSG`, `AMEMR`).
`076 TOSWP` is "message to swapper" (`166733`; `s3vs-4.symb:78328`). `110 WPHSG` is called from one place in the monitor, `055736`, which is not in the placing.

That the contents are paged in later by the swapper is a hypothesis. **Not known: what writes the domain to the swap file before the swapper reads it.** Listing:
[SGLOA-SEGMENT-PLACE-CARVED-2026-08-03.md](SGLOA-SEGMENT-PLACE-CARVED-2026-08-03.md).

### 5.3 What `SGLOA` writes: PSPHS, PSLLI, PSULI, PSMOD

The stores through `B-176` are indexed by the segment number (`I` with `X` and without `B` is post-indexed: `EA = M[P+disp] + X`), into four resident tables:

| Store | Table | Address | Value |
|---|---|---|---|
| `STA I ,X 71` | `PSPHS` | `177401B` | physical start (`M[B-174]` OR `M[B-75]`) |
| `STZ I ,X 57` | `PSLLI` | `175341B` | 0 |
| `STA I ,X 57` | `PSULI` | `175441B` | size-1, or -1 when the size word is absent |
| `STA I ,X 47` | `PSMOD` | `175541B` | 0/1 from bit 9 of a descriptor word |

Each `PS*` table has a `DS*` twin (`DSLLI`, `DSULI`, `DSMOD`, `DSPHS`), on a grid of 40B = 32 words. What `M[B-174]` holds is not known.
[PSPHS-PHYSICAL-SEGMENT-TABLES-CARVED-2026-08-03.md](PSPHS-PHYSICAL-SEGMENT-TABLES-CARVED-2026-08-03.md).

**These tables are not the physical segment table (PST) that the ND-500's MMU uses** `[V by elimination, and the manual]`. The base of the PST is allocated by SINTRAN (`ALLOC @171076` -> `SSYSE`; MEM-CONF
lists it) and given to the CPU as control-store cell 21B (`PSTP = cell21 << 11`). Its entries are kept by the **swapper**: ND-05.017.01 says so in the text at lines 4648, 4658, 4662 and 4801.
The swapper writes them with ordinary stores into mapped data space: it has 25+ `dctsb`/`pctsb` and no `wphs`. `RESIWR`, `13B` and `14B` carry segment contents and the page lists of the swapper's loader, never
PST entries. Not known: the store instructions in the swapper, the instructions that patch cell 21B, and the seeding of the "first page" that the manual's start chart shows (line 3681).
[CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md](CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md).

### 5.4 The names inside a description file

When a domain is recovered from a product floppy, the monitor opens (MON 50B):

```
(210319H02-XX-01D:FLOPPY-USER)LINKAGE-LOAD-H02    <- description file: from the command line
(210319H02:FLOPPY-USER)LINKAGE-LOAD-H02:PSEG      <- segment: name from inside the description file
(210319H02:FLOPPY-USER)LINKAGE-LOAD-H02:DSEG      <- segment: name from inside the description file
```

On this floppy the volume label is `210319H02-XX-01D` (byte 0x7E0 of the image) but the description file names the directory `210319H02` (bytes 0xCD805, 0xCD8C5, 0xCF801). If the floppy is entered without a directory name,
SINTRAN takes the name from the label, the segment files are not found, and nothing is read from the floppy. So enter it with the name that the description file uses:

```
@enter-dir 210319H02,f-d-1,0
ND-5000: recover-domain (210319H02:FLOPPY-USER)LINKAGE-LOAD-H02
ND-5000: copy-domain (210319H02:FLOPPY-USER)LINKAGE-LOAD-H02,"LINKAGE-LOAD-H02"
```

`@SET-AVAIL` must be given after login and before `@ND-500`. Without an ND-500 swap file no domain can be loaded ("SWAPPING SPACE NOT AVAILABLE", error 553); it is made as in
ND-30.003.007 section 3.3.9: `give-user-space system 8000`, `create-file swap-file-0:swap` with 5000 pages, `define-swap-file`, and checked with `LIST-SWAP-FILE-INFO`.

### 5.5 A swapper page read

The swapper asks with MON 377B, function `LSWPAGE` (`MP-P2-N500.NPL:136112`, "% Disk I/O"). In one recorded request arg[2] = `0x240` = 1100B, the **logical device number of the swap file** (as shown by `LIST-SWAP-FILE-INFO`), and arg[3] = `0x30` = 60B =
`XABSFUNC`. SINTRAN then read 1024 words from byte 65159168 of the disc, the first page of SWAP-FILE-0, to core address `0x27C800`. A DMA core address is a **word** address: `0x27C800` is byte `0x4F9000`.

---

## 6. Traps

### 6.1 P and P1

The ND-500/5000 has two program registers. `P` is the **restart** address and runs ahead of a fault; **`P1` is the address of the instruction that failed**. In ND-05.017.01 chapter 6, STEP 2, the engineer does
`ATTACH-PROCESS 0` / `LOOK-AT-REGISTER P` and reads `P1 : ...:<Failing instruction>`. The address in a trap report is `P`, so it does not have to be the start of an instruction.

### 6.2 `RPHS` and `WPHS`

`RPHS` (`0xFFF5`) and `WPHS` (`0xFFF4`) have **one ordinary operand**, the domain number: an address code followed by what that code needs. Example from the swapper:

```
1000010525:  377 365 | 304 | 010 001 115 054    rphs  <abs 0o1000246454>    7 bytes
1000010534:  300 057                            go    $57
```

`0o304` is "32-bit absolute address follows"; `1000010477: 104 304 010 002 075 154` is `w test $1000436554` in the same routine. The rest is in registers (ND-05.009.4 sections 16.31 and 16.32): `I1` = number of bytes, `I2` = address in the domain, `I3` = address in the physical
segment, `I4` = physical segment number. They move only to the end of a page, so the program must loop.

A CPU that takes the operand as four inline bytes goes on at 1000010533B, inside the operand, and the swapper (5SWAP) traps with a protect violation at program address `1 10533B` whatever domain is run. Details:
[5SWAP-TRAP-ROOT-CAUSE-RPHS-OPERAND-ENCODING-2026-08-03.md](5SWAP-TRAP-ROOT-CAUSE-RPHS-OPERAND-ENCODING-2026-08-03.md).

### 6.3 The trap record

Read from the trap writers of the ND-5000 B30 microcode and of the classic ND-500 control store CONT-STORE-10611. Offsets are 16-bit words (octal) from the start of the message:

| Offset | Content |
|---|---|
| 11B | STOPR (2 = trap) |
| 12B-13B | P1, the trapping P |
| 14B-15B | P, the restart address |
| 16B | TRAPN |
| 17B on | depends on the trap and on the CPU |

**ND-5000 (B30)**, [CARVE-ANSWER-TRAP-RECORD-OFFSETS-AND-MMS-BITS-2026-08-11.md](CARVE-ANSWER-TRAP-RECORD-OFFSETS-AND-MMS-BITS-2026-08-11.md):

- Page fault (TRAPN = 46B, `TRAP_GEN4` 013560-013605): logical address in 17B-20B, physical segment (`DMM,CAP & 017777`) in 21B, MMS status in 22B-23B.
- The other stop traps (`TRAP_GEN3`; protect violation, trace, handler missing, hardware fault 51B): logical address 17B-20B, MMS status 21B-22B, physical address 23B-24B, physical segment 25B, WR 26B, ASTS 27B, BADAP 30B.
- MMS status word (ND-05.017.01 A.12): **bits 31-29** tell the kind of request (100 = read, 101 = write, 000/001 = paging-off read/write, 110/111 = physical segment read/write); **bit 6** 0 = data, 1 = program; bit 11 = TSB miss;
  bits 3-0 the trap subcode (1101 = zero in the PST entry). "WR" is the WR register (link.26), the physical page address that failed.

**Classic ND-500 (CONT-STORE-10611)**, writer `011271-011337`, [CARVE-ANSWER-CLASSIC-TRAPWRITER-S2-CONTROL-2026-08-11.md](CARVE-ANSWER-CLASSIC-TRAPWRITER-S2-CONTROL-2026-08-11.md):

- 46B: logical address 17B-20B, physical segment 21B (mask `7777B`), and one status word 22B (`TRAPINF<<8 | subtype`, bit 6 = program).
- 44B and 51B: real address 17B-20B (24 bits), logical address 21B-22B, DSTS1/2 23B, DSTS0 24B, loop state 25B-26B, DCINHLL 27B-30B, status 31B.
- 25B, 26B, 27B: LL 17B-20B and context word 124B in 21B-22B.
- 45B and all others: no parameters.

SINTRAN's level 12 reads only TRAPN (`TRAPDECODER`/`DECOERRMESS`). The details are decoded by the ND-500 monitor from the stop block: `RUNN` copies 200B words to the user (`TOUSMOVE(dest=5P2, len=200B)`), and the builder at `064300` in `030-S3SM5`
(chosen by STOPR at `146726-146742`: 1-3, otherwise `N5FAT`) fills it with 30B words from message word 12B (`064415-064426`, `M[064437]=000012`). So word 0 of the stop block is the trapping P, word 4 TRAPN, words 5-6 the logical address; words 24-63 (decimal) are not written. The stop reason `5DD1` is `(0, TRAPN)`
(`065141-065143`). [CARVE-ANSWER-PRSTART-STOPINFO-SOURCE-2026-08-11.md](CARVE-ANSWER-PRSTART-STOPINFO-SOURCE-2026-08-11.md).

---

## 7. The answers of MON 60B, and microcode facts

- **Answers.** The stores `,X 40/43/46/47` in the bodies of `FUNCS` go to the info block of MON 60: `5DD1..5DD5` (32-bit values at 40/43/46/51/54B) and `5P1..5P5` (user addresses at 42/45/50/53/56B), three words apart (`B-11 = S500DF-ZPREG = 165777B`).
  After the return `FUNCS @034534` copies `5DDn -> [5Pn]`. They are not offsets in the mailbox message; the message is reached through `B-67`.
  - **RSTAT 041B (STATUS):** 5DD1 = {5015 CSCNT-read half, live RSTA5 half}, 5DD2 = MAR (two IOXT, upper part & 377B), 5DD3 low = 5015 WA register & 37777B (-1 on an ND-5000).
  - **REGRE 000** = microcode function 16B `3EXAR` (message[7] = register number, answer in message[10B-11B]); **REGWR 001** = 17B `3DEPR` (the value in message[10B-11B]).
  - **Examine 06B/32B** answer at message[11B-12B], request address at message[7-10B]; deposits 07B/33B the same way.
  - **`3RMICV`** answers message[7] = version and message[10B] = CPU parameter. `CSLOA` sends a `3RMICV` after it has started the microprogram and **compares message[7] with the version word of the control-store file** (word 7 or
    10B of the image, buffer @166056B), then keeps message[10B] in `CPUDF[20B]`; `CPUDF[-7]` = version.
  - `GETCP 170B` only reads the saved values (`CPUDF[27B]&7` = type, `(CPUDF[20B]<<16)|CPUDF[-7]`); **`RMVER 057B` on a classic ND-500 sends a `3RMICV`**.
  - **SPRES 043B** gives nothing back; the caller's `STD ,X 6` word is the input 5DD1.
  - Full layouts: [CARVE-ANSWER-RESULT-BLOCKS-2026-08-10.md](CARVE-ANSWER-RESULT-BLOCKS-2026-08-10.md).
- **Classic microcode (CONT-STORE-10611).** Dispatch `007636+fn` (limit 50B, illegal -> answer status 4 @007740); function 1 answers `LARG 24563B` (= 10611, its own number) with one DMA write, TAG code 7; function 44B writes P (32 bits, message[7-10B], as
  `HISTSAMPLE`), the process, and AM#15.
- **Queue and resume, classic.** The micro-trap sorter is at `011022` (vector set by init word `000627`), the poll for a status-2 message in it at `011066/011067`. An activation while a program runs resumes the program because the queue walk takes `N5STA` 1 **and** 2. `011473` skips the
  context load when the process is already current; re-entry `011370 -> 011377-011401` (`DP:=P; PRF,START; JMPMAP`).
- **CONTROL bits 6 and 8, classic.** Bit 8 = save for power fail at this terminate (`010750`: saves the 35B registers to the context block, writes the written-in-page bytes to memory, STATUS |= 210B, unlock, idle; the loader for it is `011000-011013`). SINTRAN sets it at power fail: `PH-P2-RESTART.NPL @032246`, `LCON5:=400B` + SLOC5 + TERM5.
  Bit 6 only decides if a terminate that stops a message in progress sets `AL#10` bit 0 ("no current macro process", read by function 44B). No NPL source of SINTRAN writes bit 6 (LCON5 values used: 0, 1, 5, 10B, 40B, 400B).
- **`DEFMC` programs no MPM base register.** `051302B-051450B` holds `RLSWM`/`RELAA`/`RELAL`/`PTOS3`, which free memory, without one `IOX` or `IOXT`. The base and limit of an MPM-5 port are set only from the cabinet's own Test and Maintenance console (ND-10.004.01 section 2). `DEFMC` answers from software: the
  ADRZERO value is an allocation (`ALLOC` @171076 -> `SSYSE` store @170705). [CARVE-ANSWER-DEFMC-MPM-BASE-051302-2026-08-10.md](CARVE-ANSWER-DEFMC-MPM-BASE-051302-2026-08-10.md).

---

## 8. The swapper

The swapper is an ND-500 program that moves pages between the swap files and memory. It is a client of SINTRAN: it fetches its messages with `RIOM`, chooses between 29 functions, and asks SINTRAN with **MON 377B** (`N5SWAP`). Analysis:
[swapper/swapper-k01-deep-analysis.md](swapper/swapper-k01-deep-analysis.md).

- **It is ordinary ND-500 machine code, not microcode.** `> Loading Control Store` and `> Loading Swapper` are step 0 and step 3 of the same start-up routine, `500IN` at `075150B` (finished when the mask is `217B`), so both are printed on one machine.
- **How it is loaded** `[V]`: `LDSWA` (`143551`-`143621`; no test of the CPU type, only of bit 3 of `mem[mem[B-57]-22]`, "swapper already loaded") -> `PLSWA` (`144212`) -> `144002` (MON 50B, and `GFMAD`, `GFDEV`, `GFSEC`) -> loop `143647` -> `144117` -> **MON 131B (ABSTR)**, a normal disc transfer to
  memory, into pages from **MON 61B (FIXC5)**. Between `143600` and `144400` there is no IOX and no mailbox message.
- **Where it was seen** (SINTRAN L on the RetroCore emulator): `SWAPPER-K01.PSEG`, 38161 bytes, 19 pages from byte `0x06F800` of the shared memory; its program page table at `0x6E800` (`00DF 00E0 ...`, `0xDF << 11` = `0x06F800`), its data page table at `0x6E000` (`0049 004A ...` = `0x024800`, 107 pages) and a descriptor at `0x6F000`
  (`02 C0` at +3) that is not decoded. The data segment (218117 bytes) is at `0x024800`.
- **Its logical segment is 1.** The start is `init $1000441124,$44,$17504` = `0x08024254`, the bottom of the stack (`0x24254`-`0x26197`, 8004 bytes). Program and data share the number and are kept apart by the program and data capabilities.
- **Its first register image** is made by neither SINTRAN nor its message. `SWMESS` (`MP-P2-N500.NPL:428-462`) writes only the message. The microcode reads the registers from the context block (4000B + 400B * process, in bytes; P at offset 0), and sets `PSTP` and `PUWP` only when the CPU is
  initialised. [CARVE-SWAPPER-CONTEXT-BLOCK-BUILDER-2026-07-20.md](CARVE-SWAPPER-CONTEXT-BLOCK-BUILDER-2026-07-20.md), [SWAPPER-START-CPU-MMU-SETUP-CARVE-2026-07-21.md](SWAPPER-START-CPU-MMU-SETUP-CARVE-2026-07-21.md).
- **When it gets work.** `5ACTSWAPPER` (`MP-P2-N500.NPL:2851`, `144762`) gives the swapper a message only when a running process has a page fault: STOP message -> `DECOMESS` -> STOPR 2 -> `TRAPDECODER` (`135314`) -> trap 46B -> `5ACTSWAPPER` -> the page is read (`5SWRT`, `RP-P2-N500.NPL:12-58`, MON 131B) -> the process
  is started again. [CARVE-RUN-TO-WORK-POSTING-CHAIN-2026-07-20.md](CARVE-RUN-TO-WORK-POSTING-CHAIN-2026-07-20.md).
- **It waits for messages** at `1000003167B` (MON 377B with two arguments, in a loop).

---

## 9. ND-5000, octobus and DOMINO

- **The activation of an ND-5000** is a word in memory, not a register: `X5ACT`, word 5 of the per-CPU block `MAILINK` (200B words for each CPU). It is -1 at the start and set to 0 for "work is waiting" (`145500B`, `MP-P2-N500.NPL:3027`). The message address goes into the queue and the ring `X5FIF`. The octobus kick is used only to interrupt a running
  process. [CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md](../ND5000/CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md).
- **Where the mailbox is:** at a page allocated at start, `5MBBANK = 5FPMAILBOX<<10`. SINTRAN writes system parameters into the first page of `CONTROL-STORE:DATA` before the load (ND-05.017.01 line 3961); words `000025` (`SAMSON_CPU`) and `000026` (`START_MESS`, a byte address counted from the start of the shared memory) are there. The file on disc
  holds other values. No ACCP command carries the address. [CARVE-ANSWER-OCTOBUS-MAILBOX-ACTIVATION-2026-07-19.md](../ND5000/CARVE-ANSWER-OCTOBUS-MAILBOX-ACTIVATION-2026-07-19.md).
- **The checksum of a control-store region** has its addend at `base + N*8` (`ABSRE`, `044642`-`044644`).
- **System parameters:** the three words of micro command 1 are `5OMDNO<<8, 0, 0`, not the 16-word block `SYSPAR` (111B) that subfunctions 103B and 104B use. [CARVE-ANSWER-SYSPAR-LSYSPAR-DISAMBIGUATION.md](../ND5000/CARVE-ANSWER-SYSPAR-LSYSPAR-DISAMBIGUATION.md).
- **"Microprogram error: Wrong microprogram"** is SINTRAN status `EWRON = 002203B`, set on the ND-100. [CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md](../ND5000/CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md).
- **DOMINO discs, NUCLEUS and the octobus driver** (L07, with listings) are in
  [`re/domino-nucleus-io/`](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/README.md):
  [the disc driver](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/BDIO-DOMINO-DRIVER-CARVE.md) (functions 166B read, 167B write, 213B compare),
  [the octobus driver routines](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/OCTOBUS-DRIVER-ROUTINES-CARVE.md),
  [the NUCLEUS routines](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/NUCLEUS-PRIMITIVES-CARVE.md),
  [incoming kicks](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/CONKI-KICKENT-CARVE.md),
  [the DOMINO tables of the file system](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/DOMDF-INITIALIZER-CARVE.md),
  [the NUCLEUS server](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/NKSE-SERVER-INTERIOR-CARVE.md),
  [segments 104-107](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/NUCLEUS-SEGMENTS-RECON.md),
  [PROMAN](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/PROMAN-AUTORUN-RECON.md).
- **An ND-500 program reaches NUCLEUS with MON 347B**: `MCTAB[347B]=047072B` = `SERVE`; from level 12 it goes to `ENUCL = 050123B`, function code in message word 102B, answers through `NURET` (`047315B`) in words 110B, 0 and 2. The owner number of an ND-500 process is `CLUST` (`041574B`) + process number.

---

## 10. The ND linker B01

Why `LOAD B:NRF` can give error `(-677:52)`: [CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md](CARVE-ANSWER-LINKER-LOAD-ERROR52-V10.md), which lists the earlier pages of the series. The questions the linker asks at start:
[CARVE-ANSWER-LINKER-B01-CONFIG-PROMPTS.md](CARVE-ANSWER-LINKER-B01-CONFIG-PROMPTS.md).

---

## 11. What is not known

The full list is [OPEN-QUESTIONS-REGISTER-2026-07-20.md](OPEN-QUESTIONS-REGISTER-2026-07-20.md). The main points:

- What writes a domain to the swap file before the swapper reads it (section 5.2), and what `M[B-174]` in `SGLOA` holds.
- Which instructions of the swapper write the physical segment table, which instructions patch control-store word 21B, and how the "first page" of that table is filled on the ND-100 (ND-05.017.01 line 3681).
- How the segment number of a program reaches the CPU: in the recorded start of the swapper, function 21B carries `P = 0x00000004`, without segment bits.
- Which monitor command uses which MON 60B subfunction, for the commands that are not traced in the code.
- Where `GPRNA`, the ND-100 part of MON 427B, is.
- `ENKIC=047526` (N500-SYMBOLS) fits none of the carved segments that were tried; it is called from `007-S3DMAC`, `130-CFT`, `135-XFTRAD` and `134-SNA3270`.
- Where the "last 64 messages" of the monitor are kept: not found in the shared memory or the carved segments.
- The segment field of a capability: one source gives 11 bits, another 12 ([ND500-PLACE-LIBRARY-C9-FINDINGS.md](ND500-PLACE-LIBRARY-C9-FINDINGS.md), [ND500-EVIDENCE-AND-CONTRADICTIONS.md](ND500-EVIDENCE-AND-CONTRADICTIONS.md)).
- Whether `MCHANDLE` and `5MONICO`, found in one page, are other names for `MCHANDEL`.

---

## 12. All pages

### Overview
| Page | What |
|---|---|
| [README.md](README.md) | the folder |
| [../CARVING-HANDOFF.md](../CARVING-HANDOFF.md) | SINTRAN segments and monitor calls on the ND-100 side |
| [ANSWERED.md](ANSWERED.md) | list of the questions answered by the `CARVE-*` pages |
| [ND500-EVIDENCE-AND-CONTRADICTIONS.md](ND500-EVIDENCE-AND-CONTRADICTIONS.md) | where sources disagree |
| [OPEN-QUESTIONS-REGISTER-2026-07-20.md](OPEN-QUESTIONS-REGISTER-2026-07-20.md) | what is not known |
| [ND500-L-PACKAGE-CONTENTS.md](ND500-L-PACKAGE-CONTENTS.md) | what the ND-500 package of SINTRAN L holds |

### Interface and messages
| Page | What |
|---|---|
| [ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md) | every field and function code of the 5MPM message |
| [ND500-WHO-ANSWERS-THE-MAILBOX.md](ND500-WHO-ANSWERS-THE-MAILBOX.md) | the microcode answers the mailbox, not the 5015 and not the swapper |
| [ND500-SERVICER-IMPLEMENTATION-REFERENCE-2026-07-17.md](ND500-SERVICER-IMPLEMENTATION-REFERENCE-2026-07-17.md) | what each function code must do |
| [ND500-BUS-INTERFACE-REFERENCE.md](ND500-BUS-INTERFACE-REFERENCE.md) | the 3022 bus interface |
| [ND500-BUS-INTERFACE-VALIDATION.md](ND500-BUS-INTERFACE-VALIDATION.md) | the 3022 as the code of SINTRAN L07 uses it |
| [ND500-BUS-INTERFACE-COMMAND-LADDER-ANALYSIS-2026-07-19.md](ND500-BUS-INTERFACE-COMMAND-LADDER-ANALYSIS-2026-07-19.md) | which monitor commands make which traffic on the 3022 |
| [ND500-CS-LOAD-TRACE-FINDINGS-2026-07-16.md](ND500-CS-LOAD-TRACE-FINDINGS-2026-07-16.md) | the control-store load step by step, with the verify of words 0-7 |
| [CARVE-ANSWER-Q7-COMPLETION-POLL-VS-INTERRUPT.md](CARVE-ANSWER-Q7-COMPLETION-POLL-VS-INTERRUPT.md) | completion is a level-12 interrupt |
| [CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md](CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md) | receive and send flags, the watchdog |
| [CARVE-ANSWER-RESULT-BLOCKS-2026-08-10.md](CARVE-ANSWER-RESULT-BLOCKS-2026-08-10.md) | what each MON 60B subfunction gives back |
| [CARVE-ANSWER-DEFMC-MPM-BASE-051302-2026-08-10.md](CARVE-ANSWER-DEFMC-MPM-BASE-051302-2026-08-10.md) | `DEFMC` sets no memory-port register |
| [ND500-BUS-OCTOBUS-HW-INTERFACE.md](ND500-BUS-OCTOBUS-HW-INTERFACE.md) · [ND500-ND5000-INTERFACE-COMPREHENSIVE-GUIDE.md](ND500-ND5000-INTERFACE-COMPREHENSIVE-GUIDE.md) · [ND500-VS-ND5000-SHARED-VS-TRANSPORT-MAP-2026-07-19.md](ND500-VS-ND5000-SHARED-VS-TRANSPORT-MAP-2026-07-19.md) | ND-500 and ND-5000 compared |
| [ND500-IF-LOCKING.md](ND500-IF-LOCKING.md) · [ND500-IF-USAGE-DEEP-ANALYSIS.md](ND500-IF-USAGE-DEEP-ANALYSIS.md) | locking and use of the interface |
| [WHERE-IS-5MPM-LOCATED.md](WHERE-IS-5MPM-LOCATED.md) · [XMSINIT-BUFFER-GEOMETRY-CARVE-2026-07-19.md](XMSINIT-BUFFER-GEOMETRY-CARVE-2026-07-19.md) | where the shared memory and its buffers are |
| [ND5000-SAMSON-ARCHITECTURE.md](ND5000-SAMSON-ARCHITECTURE.md) | the ND-5000 CPU |
| [NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md](NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md) | the same interface in the source of the NDIX kernel: MON 600B as the only way out, and the message protocol in ND-05.012.01 section 13 |

### Traps and microcode
| Page | What |
|---|---|
| [CARVE-ANSWER-TRAP-RECORD-OFFSETS-AND-MMS-BITS-2026-08-11.md](CARVE-ANSWER-TRAP-RECORD-OFFSETS-AND-MMS-BITS-2026-08-11.md) | trap record and status bits, ND-5000 |
| [CARVE-ANSWER-CLASSIC-TRAPWRITER-S2-CONTROL-2026-08-11.md](CARVE-ANSWER-CLASSIC-TRAPWRITER-S2-CONTROL-2026-08-11.md) | trap record, resume and control bits, classic ND-500 |
| [CARVE-ANSWER-PRSTART-STOPINFO-SOURCE-2026-08-11.md](CARVE-ANSWER-PRSTART-STOPINFO-SOURCE-2026-08-11.md) | the 200B words of stop information |
| [CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md](CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md) | who keeps the physical segment table |
| [TRAP-PRINTER-HUNT-2026-08-03.md](TRAP-PRINTER-HUNT-2026-08-03.md) · [5SWAP-TRAP-ROOT-CAUSE-RPHS-OPERAND-ENCODING-2026-08-03.md](5SWAP-TRAP-ROOT-CAUSE-RPHS-OPERAND-ENCODING-2026-08-03.md) | how a trap is printed; the operand of `RPHS` |
| [MICROCODE-ANSWER-MON-CALL-SCREENING-2026-09-26.md](MICROCODE-ANSWER-MON-CALL-SCREENING-2026-09-26.md) | which monitor calls the ND-5000 microcode treats in a special way: inline buffer copy for 504B, 511B and 512B (at most 4000B bytes), the local start and stop for 500B-502B that SINTRAN L07 leaves off |
| [MICROCODE-ANSWER-TRAP-REPORT-FIELDS-2026-07-20.md](MICROCODE-ANSWER-TRAP-REPORT-FIELDS-2026-07-20.md) · [MICROCODE-ANSWER-PSTP-AND-SEGMENT-2026-07-20.md](MICROCODE-ANSWER-PSTP-AND-SEGMENT-2026-07-20.md) · [MICROCODE-ANSWER-MMU-WALK-AND-ENABLE-2026-07-20.md](MICROCODE-ANSWER-MMU-WALK-AND-ENABLE-2026-07-20.md) · [MICROCODE-ANSWER-C1-PCB-PST-BUILDER-2026-07-20.md](MICROCODE-ANSWER-C1-PCB-PST-BUILDER-2026-07-20.md) · [MICROCODE-ANSWER-21B-REGISTER-ORDER-2026-07-20.md](MICROCODE-ANSWER-21B-REGISTER-ORDER-2026-07-20.md) · [MICROCODE-ANSWER-INIT-SAMSON-AND-13B-2026-07-17.md](MICROCODE-ANSWER-INIT-SAMSON-AND-13B-2026-07-17.md) | other microcode questions |
| [ND500-1987-INSTRUCTIONS-AND-STRING-RESTART.md](ND500-1987-INSTRUCTIONS-AND-STRING-RESTART.md) | instructions added in 1987 |

### Monitor calls
| Page | What |
|---|---|
| [ND500-TO-SINTRAN-MON-MAPPING.md](ND500-TO-SINTRAN-MON-MAPPING.md) | every call number from the ND-500 and how the parameters are passed |
| [ND500-MONITOR-CALL-MECHANISM.md](ND500-MONITOR-CALL-MECHANISM.md) · [ND500-MONITOR-CALL-PARAMETER-PASSING.md](ND500-MONITOR-CALL-PARAMETER-PASSING.md) | the mechanism, from NPL and symbols |
| [MON/](MON/README.md) | routing map, activation |
| [ND500-MON-RE-FINDINGS.md](ND500-MON-RE-FINDINGS.md) | findings |
| [mon-oracle-for-NC/](mon-oracle-for-NC/) | calls used by the C compiler NC |
| [nd-500-mon/](nd-500-mon/README.md) | the ND-500 monitor program J04: commands, MON 60B callers, 101 folders |
| [60B-N500M/](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/60B-N500M/README.md) | the worker of MON 60B |
| [ND500-SYSTEM-MONITOR/](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/README.md) | `030-S3SM5` |

### Swapper and domains
| Page | What |
|---|---|
| [swapper/](swapper/README.md) | the program itself, its listing, and the symbol file |
| [OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) · [ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md) | the start of the swapper and its messages, ND-5000 and classic |
| [N5SWAP-SWMSG-FIELD-DOSSIER-RELAY-2026-08-17.md](N5SWAP-SWMSG-FIELD-DOSSIER-RELAY-2026-08-17.md) · [FN5-COMPLETION-STAGING-CARVE-RELAY-2026-08-17.md](FN5-COMPLETION-STAGING-CARVE-RELAY-2026-08-17.md) · [CARVE-ANSWER-N5SWAP-FUNCTION-VOCABULARY-2026-08-17.md](CARVE-ANSWER-N5SWAP-FUNCTION-VOCABULARY-2026-08-17.md) | the messages of MON 377B |
| [CARVE-MSWIN-MESSAGE-SENDER-2026-07-21.md](CARVE-MSWIN-MESSAGE-SENDER-2026-07-21.md) · [CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md](CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md) | who fills the "swap in" message |
| [CARVE-S3SM5-CSLOAD-VERIFY-LOOP-2026-07-21.md](CARVE-S3SM5-CSLOAD-VERIFY-LOOP-2026-07-21.md) · [CORRECTION-HOT-LOOP-IS-IOX-POLL-NOT-S3SM5-2026-07-21.md](CORRECTION-HOT-LOOP-IS-IOX-POLL-NOT-S3SM5-2026-07-21.md) | the load loop in `030-S3SM5` |
| [SWAP-FILE-WRITER-SEARCH-2026-08-03.md](SWAP-FILE-WRITER-SEARCH-2026-08-03.md) | who writes the swap file |
| [ND500-SWAPPER-ANALYSIS.md](ND500-SWAPPER-ANALYSIS.md) · [ND500-SWAPPER-LOADING-MECHANISM.md](ND500-SWAPPER-LOADING-MECHANISM.md) · [SWAPPER-START-MECHANISM-CARVE-2026-07-19.md](SWAPPER-START-MECHANISM-CARVE-2026-07-19.md) | the swapper from the NPL side |
| [DOMAIN-HANDLING-TWO-INTERFACE-EXPECTATION-TABLES-2026-07-19.md](DOMAIN-HANDLING-TWO-INTERFACE-EXPECTATION-TABLES-2026-07-19.md) · [ND500-DOMAIN-HANDLING-TEST-COMMAND-SEQUENCE.md](ND500-DOMAIN-HANDLING-TEST-COMMAND-SEQUENCE.md) · [DOMAIN-INFORMATION-TABLE-SYNTHESIS-2026-07-23.md](DOMAIN-INFORMATION-TABLE-SYNTHESIS-2026-07-23.md) | domain commands and tables |
| [ND500-INITIALIZATION-AND-EXECUTION-GUIDE.md](ND500-INITIALIZATION-AND-EXECUTION-GUIDE.md) · [ND500-SCHEDULING-ANALYSIS.md](ND500-SCHEDULING-ANALYSIS.md) · [SINTRAN-DOMAIN-SETUP-DEEP-DIVE.md](SINTRAN-DOMAIN-SETUP-DEEP-DIVE.md) · [ND500-PLACE-LIBRARY-C9-FINDINGS.md](ND500-PLACE-LIBRARY-C9-FINDINGS.md) | starting, scheduling, domains |
| [NLL-LINKAGE-LOADER-OVERVIEW.md](NLL-LINKAGE-LOADER-OVERVIEW.md) · [NC-C-COMPILE-AND-LINK-PATH-2026-07-25.md](NC-C-COMPILE-AND-LINK-PATH-2026-07-25.md) | the linkage loader, compiling and linking C |

### NPL source described
[MP-P2-N500.md](MP-P2-N500.md) (the driver) · [CC-P2-N500.md](CC-P2-N500.md) (`MONICO`) · [RP-P2-N500.md](RP-P2-N500.md) · [XC-P2-N500.md](XC-P2-N500.md)

### Older pages
[old/](old/README.md), and the emulator notes in [../Emulator/](../Emulator/).

### Files
| Path | What |
|---|---|
| `tools/sintran-segment-carver/versions/L-VSX-500/segments/` | all carved segments |
| `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/` | one folder for each monitor call |
| `SINTRAN/NPL-SOURCE/SYMBOLS/` (K03, L07, M06) | symbol tables |

ND-500 segments: `030-S3SM5` and `062-S3SSM5` (system monitor), `046-S3S5PIT` and `050-S3I5PIT` (page table 5), `020-S3SDT5` (device tables), `021-S3NMS5` (messages), `025-S3IRPIT` and `026-S3IMPIT` (resident tables).

**Listings and offsets.** `*AAX <offset>; LDATX` is how SINTRAN reads a message field. In older ND-100 listings the instructions `LDATX`, `LDXTX`, `LDDTX`, `LDBTX`, `STATX`, `STZTX` and `STDTX` were printed without their offset (bits 5-3 of the word). This is still so in the three
`kernel-carving/SCSI-DRIVER/*.dis`, in `nd-500-mon-j04.prog.asm` (3 places) and in `006-S3FS.annotated.dis`.

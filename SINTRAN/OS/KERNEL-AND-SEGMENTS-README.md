# SINTRAN III Kernel, Segments, Disk Layout and MON Calls: Where to Read What

A short map. Each topic has a few lines, the documents that hold the detail, and what is **not** done yet.
Nothing is described twice: the detail lives in the linked document.

Version to work in: **L07** (most carving done). See
[../../tools/sintran-segment-carver/CARVING-OVERVIEW.md](../../tools/sintran-segment-carver/CARVING-OVERVIEW.md).

---

# Part A - The kernel

## A1. Overall architecture

SINTRAN is built around the ND-100's **16 interrupt levels**: each level has its own registers and its own
paging control register (PCR), and each kernel job has a fixed level. Programs (RT and background) all run on
level 1; the monitor and scheduler run on level 2; drivers on levels 10-13; monitor calls and faults enter on 14.

| What | Where |
|---|---|
| System overview, components, glossary | [00-SINTRAN-ARCHITECTURE-OVERVIEW.md](00-SINTRAN-ARCHITECTURE-OVERVIEW.md) |
| Boot and start-up | [01-BOOT-SEQUENCE.md](01-BOOT-SEQUENCE.md), [24-INITIAL-COMMANDS-AND-STARTUP.md](24-INITIAL-COMMANDS-AND-STARTUP.md) |
| Physical memory map | [19-MEMORY-MAP-REFERENCE.md](19-MEMORY-MAP-REFERENCE.md) |

## A2. What each interrupt level does

**One place:** [../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md)
- all 16 levels with ND's own job names, page tables per level (from the carved PCCS), pictures, and where the
scheduler, paging and file system are.

## A3. How execution moves between levels

| What | Where |
|---|---|
| An interrupt raises the level; level 14 (internal interrupts, MON calls, page faults) | [13-INT14-HANDLER-DETAILED.md](13-INT14-HANDLER-DETAILED.md) |
| Monitor level, the scheduler (`STUPR`), going back to level 1 | [17-SCHEDULER-AND-PRIORITIES.md](17-SCHEDULER-AND-PRIORITIES.md) |
| Page fault on 14 handed to segment administration on 3 | [16-PAGE-FAULT-HANDLER.md](16-PAGE-FAULT-HANDLER.md), [SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) section 7 |
| Driver levels and their queues | [18-DEVICE-DRIVER-FRAMEWORK.md](18-DEVICE-DRIVER-FRAMEWORK.md), [02-QUEUE-STRUCTURES-DETAILED.md](02-QUEUE-STRUCTURES-DETAILED.md) |

## A4. Page tables and alternative page tables

The PCR of each level names a **normal** page table (code and P-relative references) and an
**alternative** one (data, when status bit PTM is 1). SINTRAN VSX uses 16 page tables.

| What | Where |
|---|---|
| Register bits (PCR in both layouts, STS, page table entry), with pictures | [04-MMU-CONTEXT-SWITCHING.md](04-MMU-CONTEXT-SWITCHING.md) section 2 |
| What each of the 16 page tables holds, per level and per version | [../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md) sections 3-5 |
| Which system segments sit in which page table, per release | [30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md](30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md) section 1 |

## A5. How the mapping changes with the context

On level 1 the kernel switches page tables **for the running program** by rewriting its level-1 PCR word
(`ACTPRI`) and loading it with `TRR PCR`: SPIT for the command processor, RPIT for resident code, FPIT for the
file system, 5PIT for ND-500 calls.

**Where:** [04-MMU-CONTEXT-SWITCHING.md](04-MMU-CONTEXT-SWITCHING.md) sections 6-7, and
[SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) section 10.

## A6. MON calls: dispatch, run, return

See [section 2](#2-mon-calls-and-the-code-that-runs-them) below. The path in, the dispatch table `GOTAB` and the
level a handler runs on are in [23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md](23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md).

The **return** to the calling program (`RET`, or through the scheduler `STUPR`) is in
[14-MONITOR-KERNEL-MONCALLS.md](14-MONITOR-KERNEL-MONCALLS.md) section 3.4. That document predates the carving and
has not been checked against the bytes; it also spells `STUPR` out as "Set User Program", while the NPL source
comment says "START HIGHEST PRIORITY READY PROGRAM".

## A7. Important routines, data structures and entry points

| What | Where |
|---|---|
| Kernel data structures (RT description, datafields, queues, segment table) | [../SINTRAN Structures/SINTRAN-STRUCTURES.md](../SINTRAN%20Structures/SINTRAN-STRUCTURES.md) |
| Field offsets of every kernel symbol, per version | `../NPL-SOURCE/SYMBOLS/<version>/` (K03, K05, L07, M06, J) |
| Semaphores, message passing | [21-SEMAPHORES-EXPLAINED.md](21-SEMAPHORES-EXPLAINED.md), [08-MESSAGE-PASSING-DETAILED.md](08-MESSAGE-PASSING-DETAILED.md) |
| The NPL source files and what is in each | [../NPL-SOURCE/README.md](../NPL-SOURCE/README.md) |
| Named routines in the carved segments | [../../tools/sintran-segment-carver/versions/L-VSX-500/README.md](../../tools/sintran-segment-carver/versions/L-VSX-500/README.md) |

| Entry points and kernel data roots with their address in K05, L07 and M06 | [32-KERNEL-ENTRY-POINTS.md](32-KERNEL-ENTRY-POINTS.md) |

> Caution: several of the older numbered documents (00, 13, 14, 16, 17) were written before the carving
> and contain C# sketches and claims not checked against the bytes. Where a newer document disagrees,
> the newer one (with a "corrected" or "verified" mark) wins.

---

# Part B - Segments, disk layout and MON calls

## 1. The carved segments and what each one is for

SINTRAN keeps its own code and data in numbered **system segments**, stored in the segment file SEGFIL0.
The L07 carve contains 79 segment files (`versions/L-VSX-500/segments/*.bin`, each with a `.meta.json`).

| What | Where |
|---|---|
| Name, purpose and page table of every system segment 2-127, per release J-N | [30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md](30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md) section 3 |
| Save / image / running copy of a segment (why most exist three times) | [11-RT-SEGMENTS-AND-SEGFIL.md](11-RT-SEGMENTS-AND-SEGFIL.md) section 3 |
| Which NPL source file ended up in which segment | [29-SEGMENT-MAP-FROM-THE-GENERATION.md](29-SEGMENT-MAP-FROM-THE-GENERATION.md) |
| The carved files themselves, per version | [../../tools/sintran-segment-carver/versions/README.md](../../tools/sintran-segment-carver/versions/README.md) |

Segments 131 (QED editor), 140 (COSMOS file server FA-SERVER-TAD) and 141 (COSMOS FS-ADMINISTRATOR) were identified by matching their bytes to program files; 133 is still not known:
[UNNAMED-SEGMENTS-131-133-140-141.md](../../tools/sintran-segment-carver/versions/L-VSX-500/segments/UNNAMED-SEGMENTS-131-133-140-141.md).

## 2. MON calls and the code that runs them

| What | Where |
|---|---|
| How a `MON` instruction reaches its handler (level 14, `MONCALL`, `GOTAB`) | [23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md](23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md) |
| Which level a handler runs on | same document, section 6; and [../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md) |
| One folder per analysed call (159 folders, L07 bytes) | [mon-analysis/README.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/README.md), method in `GOLDEN-PATH.md` there |
| What each call does, from the manual | [../../Developer/MON/README.md](../../Developer/MON/README.md) |
| Kernel side of monitor calls | [14-MONITOR-KERNEL-MONCALLS.md](14-MONITOR-KERNEL-MONCALLS.md) |

| Every MON number with its handler and level, read from `GOTAB` and `MCTAB` in the carved L07 bytes | [31-MON-CALL-HANDLER-TABLE.md](31-MON-CALL-HANDLER-TABLE.md) |

**Not done:** which segment each handler lives in (overlays share addresses), and the routing of calls 400B and up
on the ND-500 side. Several mon-analysis folders are stubs ("carved-only"); its README marks which.

## 3. How segments sit on the disk

SEGFIL0 is an ordinary file on the system pack. A segment starts at `MADR * 2048` bytes into it and is
`SEGLE * 2048` bytes long (`MADR` and `SEGLE` from the segment table).

| What | Where |
|---|---|
| The page/carve model, and how to extract SEGFIL0 and the segment table | [../../tools/sintran-segment-carver/EXTRACTING-SEGMENTS.md](../../tools/sintran-segment-carver/EXTRACTING-SEGMENTS.md) section 2 |
| The five segment files and their three areas, disk address calculation | [SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) section 8 |
| The disk layout as the generation listing shows it, with a checked formula | [29-SEGMENT-MAP-FROM-THE-GENERATION.md](29-SEGMENT-MAP-FROM-THE-GENERATION.md) sections 3-4 |
| System layout on disk, per release | [30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md](30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md) section 2 |

## 4. Disk place -> segment number -> virtual address -> physical memory

The chain: the **segment table** entry (by segment number) gives the disk place (`MADR`) and the logical
address (`LOGAD`); a **page table** (one of 16, chosen by the level's PCR) maps the 1K-word virtual page
to a physical page; the **core map** records which segment owns each physical page.

| Step | Where |
|---|---|
| Segment table entry (8 words), core map, root pointers | [SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) sections 2-3 |
| Segment -> page table (`SGMAP`) | same document, section 4 |
| Page table -> level, PCR bits, page-table-entry bits (with pictures) | [../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md), [04-MMU-CONTEXT-SWITCHING.md](04-MMU-CONTEXT-SWITCHING.md) section 2 |
| Reading the tables from a running machine; what `LOGAD` really is | [22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md](22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md) section 3 |

**Worked example:** the file-system routine `GFILI` followed from its byte in SEGFIL0 to its page table entry:
[33-DISK-TO-MEMORY-WORKED-EXAMPLE.md](33-DISK-TO-MEMORY-WORKED-EXAMPLE.md). The physical page itself can only be
read on a running machine.

## 5. Loading, mapping, activating and replacing segments

| What | Where |
|---|---|
| Boot: which segments are loaded first, cold vs warm start | [01-BOOT-SEQUENCE.md](01-BOOT-SEQUENCE.md) |
| A program's segments become active (SEGMC/SEGMB/SEGMA, `ACTPRI`) | [SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) sections 5 and 10 |
| Page fault -> load the page (`PAGEFAULT`, `SEGIN`), with an example | same document, section 7 |
| Replacement: fixing, LRU, writing dirty pages back | same document, section 12 |
| Shared (reentrant) segments and copy on write | same document, section 6 |
| RT loader, how programs get loaded | same document, section 13; [11-RT-SEGMENTS-AND-SEGFIL.md](11-RT-SEGMENTS-AND-SEGFIL.md) sections 4-5 |
| Switching page tables while running | [04-MMU-CONTEXT-SWITCHING.md](04-MMU-CONTEXT-SWITCHING.md) |

# The SINTRAN III kernel: index of this folder

This folder explains how the SINTRAN III kernel works: boot, scheduling, page tables, segments, monitor calls, drivers, and how it
runs the ND-500. This page lists the documents, and then gives a few facts worth knowing before you read them.

Start with [KERNEL-AND-SEGMENTS-README.md](KERNEL-AND-SEGMENTS-README.md).

---

## The documents

### The kernel, in numbered chapters

| Document | Description |
|----------|-------------|
| [KERNEL-AND-SEGMENTS-README.md](KERNEL-AND-SEGMENTS-README.md) | **Start here:** the kernel (levels, page tables, level changes, MON dispatch, routines) and the segments (purposes, disk layout, addresses, loading and replacement), each topic pointing to the document that holds it |
| [00-SINTRAN-ARCHITECTURE-OVERVIEW.md](00-SINTRAN-ARCHITECTURE-OVERVIEW.md) | System overview and component map |
| [01-BOOT-SEQUENCE.md](01-BOOT-SEQUENCE.md) | The boot in five stages (firmware page-0 load, page-0 bootstrap loads S3IMAGE, SINTR with paging off, monitor up, initial commands and banner), the three copies of the data page, cold versus warm start; then the SINTR code step by step |
| [02-QUEUE-STRUCTURES-DETAILED.md](02-QUEUE-STRUCTURES-DETAILED.md) | Task scheduling queue structures |
| [03-CPU-DETECTION-AND-INITIALIZATION.md](03-CPU-DETECTION-AND-INITIALIZATION.md) | CPU variant detection at boot |
| [04-MMU-CONTEXT-SWITCHING.md](04-MMU-CONTEXT-SWITCHING.md) | MMU reconfiguration and context switching |
| [05-ND500-DMA-KERNEL.md](05-ND500-DMA-KERNEL.md) | ND-500 DMA and address translation |
| [05-ND500-PROGRAMS-SPECIAL.md](05-ND500-PROGRAMS-SPECIAL.md) | What makes ND-500 programs special |
| [06-MULTIPORT-MEMORY-AND-ND500-COMMUNICATION.md](06-MULTIPORT-MEMORY-AND-ND500-COMMUNICATION.md) | 5MPM shared memory and CPU communication |
| [06-MULTIPORT-MEMORY-PART2.md](06-MULTIPORT-MEMORY-PART2.md) | Multiport memory part 2 |
| [07-ND500-IO-AND-USER-INTERACTION.md](07-ND500-IO-AND-USER-INTERACTION.md) | ND-500 I/O and user interaction |
| [08-MESSAGE-PASSING-DETAILED.md](08-MESSAGE-PASSING-DETAILED.md) | Complete message passing flow ND-100↔ND-500 |
| [09-ND500-CODE-LOADING.md](09-ND500-CODE-LOADING.md) | Compilation, loading, PLACE-DOMAIN, execution |
| [10-ND500-STANDALONE-EMULATOR.md](10-ND500-STANDALONE-EMULATOR.md) | Standalone ND-500 without ND-100 |
| [11-RT-SEGMENTS-AND-SEGFIL.md](11-RT-SEGMENTS-AND-SEGFIL.md) | What a segment is (the 8-word table entry, where the table and the names are), the segment files on a pack (0 = SEGFIL0:DATA, 4 = SINTRAN:DATA / MACM-AREA:DATA), save copy / image copy / running segment; then RT programs, RTCOMMON and the ND-500 |
| [12-ND500-DOMAIN-SETUP-AND-MEMORY-MAPPING.md](12-ND500-DOMAIN-SETUP-AND-MEMORY-MAPPING.md) | How SINTRAN sets up ND-500 domains |
| [13-INT14-HANDLER-DETAILED.md](13-INT14-HANDLER-DETAILED.md) | Internal interrupt (level 14) handler |
| [14-MONITOR-KERNEL-MONCALLS.md](14-MONITOR-KERNEL-MONCALLS.md) | Monitor kernel and monitor calls |
| [15-DISK-IO-SUBSYSTEM.md](15-DISK-IO-SUBSYSTEM.md) | Disk I/O subsystem architecture |
| [16-PAGE-FAULT-HANDLER.md](16-PAGE-FAULT-HANDLER.md) | Page fault handling and demand paging |
| [17-SCHEDULER-AND-PRIORITIES.md](17-SCHEDULER-AND-PRIORITIES.md) | Task scheduler and priority system |
| [18-DEVICE-DRIVER-FRAMEWORK.md](18-DEVICE-DRIVER-FRAMEWORK.md) | Device driver architecture and framework |
| [19-MEMORY-MAP-REFERENCE.md](19-MEMORY-MAP-REFERENCE.md) | Complete memory map reference |
| [20-MPM-VS-LOCAL-MEMORY-DETECTION.md](20-MPM-VS-LOCAL-MEMORY-DETECTION.md) | MPM vs local memory detection (MFbus/Octobus) |
| [21-SEMAPHORES-EXPLAINED.md](21-SEMAPHORES-EXPLAINED.md) | Semaphores: ND-100 datafield reservation (BRESERVE/RESRV), ND-500/5000 shared-memory test-and-set (SLOCK/X5SEMA) |
| [21-SEMAPHORES-RECOVERED-CODE.md](21-SEMAPHORES-RECOVERED-CODE.md) | BRESERVE/BRELEASE/RESRV/RELES machine code recovered from a running SINTRAN L07 (annotated listings, live verification) |
| [22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md](22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md) | Direct memory-read of the RT-program list and segment table (version detection, root pointers, DPIT translation) - no JSON |
| [23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md](23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md) | How a MON call dispatches (level 14, GOTAB jump table, handler levels); reading it in memory, DAP breakpoints, disassembly |
| [24-INITIAL-COMMANDS-AND-STARTUP.md](24-INITIAL-COMMANDS-AND-STARTUP.md) | SINTRAN startup commands: the in-memory initial-command buffer (INICO / @LIST-INITIAL-COMMANDS) and the disk mode files (HENT-MODE / LOAD-MODE) |
| [25-ND120-MICROCODE-VERSION.md](25-ND120-MICROCODE-VERSION.md) | Where the ND-120 microcode keeps its version, which SINTRAN floppies carry version K and L, and the layout of the `MACM-1718K` file |
| [26-INITIAL-COMMAND-BUFFER-ON-DISK.md](26-INITIAL-COMMAND-BUFFER-ON-DISK.md) | Locate/decode/encode the SINTRAN initial-command buffer (INIBU) offline in an NDFS image |
| [27-CPU-TYPE-THE-THREE-MEANINGS.md](27-CPU-TYPE-THE-THREE-MEANINGS.md) | The three values called "CPU type": the order-form code (never read by the kernel), HWINFO(0) found by SYSEVAL, and 5CPUTYPE for the coprocessor |
| [28-CPU-NUMBER-AND-TYPE-ON-DISK.md](28-CPU-NUMBER-AND-TYPE-ON-DISK.md) | Where a pack holds its CPU number (SYSNO, FCPUN) and CPU type (HWINFO(2)): the three DPIT segments, the DMAC patch, per-build symbol addresses, the directory "entered by system N" stamp, and the spec for changing them offline |
| [29-SEGMENT-MAP-FROM-THE-GENERATION.md](29-SEGMENT-MAP-FROM-THE-GENERATION.md) | The generation listing s3vs-4.symb decoded: which NPL file produced which addresses (the @DEV ranges and the COMMON/RPIT/MPIT/IPIT/5PIT/DPIT parts), the SEGFIL0 disk layout symbols, every segment-table entry with its page table and disk page, and the method to place a routine in its segment |
| [30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md](30-SYSTEM-SEGMENTS-AND-PAGE-TABLES-BY-RELEASE.md) | Every system segment 2-127 by number, the name on the K and L packs, the manuals' name and description, its page table and plain purpose, J to N; the 16 page tables and what is mapped in each; the disk layout per release; the configuration-dependent segments seen on the packs |
| [31-MON-CALL-HANDLER-TABLE.md](31-MON-CALL-HANDLER-TABLE.md) | Every monitor call number with the handler L07 jumps to |
| [32-KERNEL-ENTRY-POINTS.md](32-KERNEL-ENTRY-POINTS.md) | Kernel entry points and main routines, with their addresses in K05, L07 and M06 |
| [33-DISK-TO-MEMORY-WORKED-EXAMPLE.md](33-DISK-TO-MEMORY-WORKED-EXAMPLE.md) | One routine followed from the disk to memory (L07) |
| [34-MON-CALL-DISPATCH-K05-L07-M06.md](34-MON-CALL-DISPATCH-K05-L07-M06.md) | Monitor call dispatch in K05, L07 and M06 side by side |
| [35-MON-CALL-LEVEL-AND-PAGE-TABLE.md](35-MON-CALL-LEVEL-AND-PAGE-TABLE.md) | The interrupt level and the page table of every monitor call, read from SINTRAN's own tables in K05, L07 and M06, with the carved image to read and the breakpoint condition; proven on a running L07. To read the code itself: the [kernel browser](../kernel-browser/index.html) |
| [36-DEVICE-INTERRUPTS-AND-BREAKPOINTS.md](36-DEVICE-INTERRUPTS-AND-BREAKPOINTS.md) | From a device interrupt to its driver in K05, L07 and M06: ident tables, device blocks, and the breakpoint that stops on one terminal, disk, floppy or HDLC card; HDLC set up, send and receive; tested on running K05 and L07 systems |
| [ndwiki-CPU-type.wiki](ndwiki-CPU-type.wiki) | The CPU type codes, as a wiki page |
| [SINTRAN-Boot-and-Segments-2026-10-29.pdf](SINTRAN-Boot-and-Segments-2026-10-29.pdf) | Onboarding guide in one printable document (11 chapters with diagrams): the machine, the words, what is on a pack, the boot in five stages, the page tables, the three copies of the data page, the lookup chain, the segments by job, the CPU number, the tools. Printed from [SINTRAN-Boot-and-Segments-2026-10-29.html](SINTRAN-Boot-and-Segments-2026-10-29.html) |

### Hardware and Device References

| Document | Description |
|----------|-------------|
| [BUS-EXPANDER-BUSC-REGISTER-REFERENCE.md](BUS-EXPANDER-BUSC-REGISTER-REFERENCE.md) | Bus expander and BUSC register map |
| [HOW-TO-DETECT-FIRST-2MB-AS-LOCAL-MEMORY.md](HOW-TO-DETECT-FIRST-2MB-AS-LOCAL-MEMORY.md) | Detecting first 2MB as local memory |
| [IOX-REGISTER-COMPLETE-REFERENCE.md](IOX-REGISTER-COMPLETE-REFERENCE.md) | Complete IOX device register reference |
| [MEMORY-TYPE-DETECTION.md](MEMORY-TYPE-DETECTION.md) | Memory type detection algorithms |
| [SINTRAN-DEVICE-DRIVER-IOX-EXR-COMPLETE.md](SINTRAN-DEVICE-DRIVER-IOX-EXR-COMPLETE.md) | Device driver IOX/EXR architecture with C code |

### MPM5 Documentation

| Document | Description |
|----------|-------------|
| [MPM5-KEY-FINDINGS.md](MPM5-KEY-FINDINGS.md) | Key findings from MPM5 analysis |
| [MPM5-MEMORY-DETECTION-AND-IDENTIFICATION.md](MPM5-MEMORY-DETECTION-AND-IDENTIFICATION.md) | MPM5 memory detection and identification |

### Reference

| Document | Description |
|----------|-------------|
| [N500DF-STRUCTURE-COMPLETE-REFERENCE.md](N500DF-STRUCTURE-COMPLETE-REFERENCE.md) | ND-500 datafield structure complete reference |
| [SEGMENTS-INTRO-AND-DEEP-DIVE.md](SEGMENTS-INTRO-AND-DEEP-DIVE.md) | Segments introduction and deep dive |

---

## Facts worth knowing first

### RT descriptions and the page tables of a program

Each RT program has an RT description of 26 octal (22) words. The cell `RTSTA` (004020B in K, L and M) holds the address of the first one
([chapter 22](22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md)). Three words of it, as octal offsets from the symbol lists
(`SINTRAN/NPL-SOURCE/SYMBOLS/`):

| Word | Offset | Content |
|---|---|---|
| `SEGM1`, `SEGM2` | 011, 012 | the program's two segments, as numbers in the segment table |
| `ACTPR` (written `ACTPRI` in the source) | 017 | the paging control register value to run with |
| `RSEGM` | 021 | the number of the reentrant segment |

A change of program changes the page tables with two instructions: load the word `ACTPRI` and `*TRR PCR`
([chapter 04](04-MMU-CONTEXT-SWITCHING.md)). Other cells, the same in K, L and M: `BEXQU` 004013B (head of the execution queue), `ATIME` 004136B, `MTIME` 004140B.

### Segments

- There is **one** segment table. An entry is 8 words: `SEGLI, PRESE, LOGAD, SEGLE, MADR, FLAG, SGSTA, BPAGL`. It has no name and no
  reference count. The segment file number is in `FLAG` bits 13-15; `MADR` and `SEGLE` count 1024-word pages
  ([chapter 11](11-RT-SEGMENTS-AND-SEGFIL.md) and [chapter 22](22-READING-RT-AND-SEGMENT-TABLES-FROM-MEMORY.md) section 3.3).
- There are at most four segment files for RT programs, 0-3, chosen at load time with `*SET-SEGMENT-FILE` (`ND-60.133.02A SINTRAN III Real Time
  Guide.md` lines 2597, 2605). No manual gives a file a purpose. "Segment file 4" is the kernel's absolute-save area
  (`SGFI4`; `PH-P2-OPPSTART.NPL` 749-751).
- ND-500 domains are `:PSEG` and `:DSEG` files, not SINTRAN segments ([chapter 09](09-ND500-CODE-LOADING.md)). Their pages are
  read in when they are first used, and changed pages go to the swap file.
- On K and L packs disk pages 1-63 are `(SYSTEM)SINTRAN:DATA` (the save copies), 64-127 `MACM-AREA:DATA`, and `SEGFIL0:DATA`
  starts at disk page 128.

### Cold and warm start

- A **cold start** copies the save copies of the system segments over the image copies. `PH-P2-OPPSTART.NPL` lines 772-841 hold 32 such copies
  (`CALL FAR CRWDISC`). The MACM command `)HENT`, "GET SINTRAN FROM SAVE-AREA" (`ND-30.003.007 EN SINTRAN III System Supervisor.md`
  line 4920), belongs to this kind of start.
- A **warm start** uses the image copies as they are: line 771 `IF HENTFLAG><0 GO FAR OVCO` skips the copying. Where `HENTFLAG` is set is not known; the
  NPL source here only reads it.

More in [chapter 01](01-BOOT-SEQUENCE.md) and [chapter 11](11-RT-SEGMENTS-AND-SEGFIL.md).

### The ND-500

- An ND-500 program is not an RT program. It runs on its own CPU and has a process descriptor and a message buffer in multiport memory (5MPM);
  the ND-100 starts it, serves its monitor calls and does its I/O by messages
  ([05-ND500-PROGRAMS-SPECIAL.md](05-ND500-PROGRAMS-SPECIAL.md), [chapter 08](08-MESSAGE-PASSING-DETAILED.md)).
- ND-100 addresses are turned into ND-500 addresses with the microcode instruction `*CNVWADR`
  ([05-ND500-DMA-KERNEL.md](05-ND500-DMA-KERNEL.md)).
- Chapters 05-12 also hold C# sketches of an emulator. They are ideas, not a description of the hardware. The registers, TAG codes and messages read from the
  real thing are in [ND500-BUS-INTERFACE-REFERENCE.md](../ND500/ND500-BUS-INTERFACE-REFERENCE.md), and the message fields in
  [ND500-MESSAGE-STRUCTURE-VERIFIED.md](../Emulator/ND500-MESSAGE-STRUCTURE-VERIFIED.md).

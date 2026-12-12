# Interrupt levels, page tables and segments in SINTRAN III

**For a reader new to SINTRAN.** This page explains what runs on each of the 16 interrupt levels,
which page table each level uses, and how that connects to the segments we carve. It answers
questions like "where does the scheduler run?", "where is paging done?" and "where is the file
system?". It covers K05, L07 and M06, the three carved versions.

Every value in the level tables was **read from the carved bytes** of each version. The release
documents and the source code were then checked against them, and section 6 lists the sources.

---

## 1. Four ideas you need first

![How a level, a page table and a segment fit together](images/level-to-memory-path.svg)

1. **Interrupt level.** The ND-100 CPU always runs on one of **16 levels**, numbered 0 to 15. Each level
   has its own set of registers. A higher level interrupts a lower one: when a disk finishes, the
   CPU drops what it is doing on a low level and runs the disk driver on level 11. SINTRAN gives
   each level one job (section 3).
2. **Page table (PIT, "page index table").** A program sees 64K words of logical address space, cut
   into 64 pages of 1K words. A page table has 64 entries, and each one says which physical page
   holds that logical page. The ND-100 has **16 page tables**, numbered 0 to 17 octal. SINTRAN
   gives each one a job too: one for the file system, one for XMSG, one for the monitor, and so on
   (section 4).
3. **Paging control register (PCR).** Each level has one. It says which page table the level uses
   for **code** (the normal PIT), which one it uses for **data** (the alternative PIT), and the
   **protection ring** (0 to 3). A higher ring has more rights: ring 0 is for user programs, ring 2 for
   the operating system, and ring 3 for the kernel. Only ring 3 may access the page tables themselves
   (ND-100 Reference Manual, section 2.3.6.2). When the CPU changes level, it
   changes page table at the same moment, with no extra instructions.
4. **Segment.** A piece of SINTRAN that is loaded into pages and entered into a page table: the file
   system, the command processor, XMSG, the ND-500 monitor, and so on. These are the pieces we
   carve (see [CARVING-OVERVIEW.md](CARVING-OVERVIEW.md)). The release document's segment list
   gives the page table each segment belongs in (the "PIT" column of section 8.3 in the L release notes).

**PCCS** is the table in SINTRAN that holds the start value of all 16 paging control registers.
SINTRAN loads them from it when it starts or restarts (`PH-P2-RESTART.NPL`, "INITIAL VALUES OF PCR
REGISTERS FOR ALL INTERRUPT LEVELS"). Reading PCCS out of a carved version therefore shows exactly
which page table each level runs in, for that version.

---

## 2. The picture

**L07 and M06** (identical, word for word):

![L07 and M06 levels and page tables](images/levels-and-page-tables-L07-M06.svg)

**K05** (differs on level 3 only):

![K05 levels and page tables](images/levels-and-page-tables-K05.svg)

---

## 3. The 16 levels

The **job** column is ND's own: the Norwegian operator's handbook ND-30.003.7, appendix E.3, figure 46
"SINTRAN VSX - Bruk av avbruddsnivåer" (translated). The **page table** columns are read from the carved PCCS.
Page tables are numbered in octal. "Alt" means the alternative (data) page table.

| Level | Job (ND, figure 46) | Normal PIT | Alt PIT | Ring | Also confirmed in the source |
|-------|---------------------|-----------|---------|------|------------------------------|
| 15 | very fast user interrupts (rarely used) | 0 | 0 | 0 | PCCS gives no page table; set when used |
| 14 | internal interrupts: monitor calls enter here (`ENT14`), page faults are caught here | 12 MPIT | 7 DPIT | 2 | `IP-P2-SEGADM.NPL` "MONITOR ENTRY FROM LEVEL 14 IF PAGE FAULT" |
| 13 | real-time clock, HDLC drivers | 12 MPIT | 7 DPIT | 2 | `MP-P2-1.NPL` "TIME-OUT ON LEVEL 12/13" |
| 12 | terminal input, and ND-100 to ND-500 communication | 12 MPIT | 7 DPIT | 2 | `MP-P2-1.NPL` "START DRIVER ON LEVEL 12" |
| 11 | mass storage input/output: disk, tape, SCSI | **K05: 12 MPIT** / **L07, M06: 15 IPIT** | 7 DPIT | 2 | `IP-P2-DISK-START.NPL` "LEVEL 11 ROUTINE TO PERFORM DRUM/DISK TRANSFERS" |
| 10 | terminal output (also printer, paper-tape punch) | 12 MPIT | 7 DPIT | 2 | `MP-P2-1.NPL` "ROUTINE ON LEVEL 10 TO HANDLE INTERRUPT FROM LP" |
| 9, 7, 6 | not used | 0 | 0 | 0 | |
| 8 | direct tasks | 0 | 0 | 0 | PCCS gives no page table; set when used |
| 5 | XMSG | 6 XPIT | 7 DPIT | 2 | PCCS uses `NXPIT` |
| 4 | I/O monitor calls (the INBT/OUTBT level) | 10 RPIT | 7 DPIT | 2 | L release notes 8.2: RPIT holds "Monitor calls B-level (level 4)" |
| 3 | segment administration: paging and swapping (`SEGADM`). Ring 3, because only ring 3 may change page tables | **K05: 10 RPIT** / **L07, M06: 15 IPIT** | 7 DPIT | **3** | K release notes 10.3: SegAdm on ring 3, "on RPIT in generation 500 and later" |
| 2 | SINTRAN III monitor. The scheduler `STUPR` ("start highest priority ready program") runs here | 12 MPIT | 7 DPIT | 2 | `DP-P2-VARIABLES.NPL` "level 2, monitor level"; `IP-P2-SEGADM.NPL` "GO STUPR; CALL GOMLEV" |
| 1 | real-time and background programs | 12 MPIT (start value only) | 7 DPIT | 2 | each program brings its own tables (UPITN 1, UPITA 2), loaded into level 1 when it runs (Monitor Calls manual, `INIPRI`) |
| 0 | idle loop | 12 MPIT | 7 DPIT | 2 | |

### So where is...

| Question | Answer |
|----------|--------|
| the **scheduler**? | `STUPR`, on **level 2**, the SINTRAN III monitor |
| **paging** (page faults, swapping)? | The fault arrives on **level 14** and is handed to segment administration on **level 3** (ring 3) |
| the **file system**? | It has **no level of its own**. It lives in **FPIT (page table 4)**, and "file-system monitor calls are processed in the file system PIT" (K release notes 10.3). It runs on **level 1, in the calling program's context**: the program's level-1 PCR word (`ACTPRI`) gets normal page table FPIT and is loaded with `*TRR PCR` (`RTREF.ACTPRI/\\NCLEAR+NFPIT=:X.ACTPRI; *TRR PCR`, `CC-P2-COMMON.NPL`). Read in the NPL source; not checked in the carved bytes. |
| **monitor calls**? | They enter on **level 14**. Most are carried out in **RPIT** (page table 10), a few in SPIT (11), and file-system calls in FPIT (4) |
| the **disk drivers**? | **Level 11**: in IPIT on L07 and M06, in MPIT on K05 |
| **XMSG**? | **Level 5**, page table 6 (XPIT) |
| the **ND-500 monitor**? | 5PIT (page table 5), "MON 60" and the ND-500 system monitor. It has no level of its own in PCCS |

---

## 4. The 16 page tables

**Names** are ND's own words, from the K release notes 10.3 (English) and the operator's handbook
ND-30.003.7 appendix E (Norwegian; the same text translated). **Holds** is from the release notes
(K 10.3, L 8.2, M 17.2). The used-by column comes from section 3.

| PIT (octal) | Short | ND's name for it | Holds | Used by level |
|-------------|-------|------------------|-------|---------------|
| 0 | POF | "Paging Off" area (ND-110 Functional Description 3.3.3: "SINTRAN start and restart") | nothing after start-up | levels 6-9, 15 until set |
| 1 | UPITN | "users normal PIT" | a program's normal page table | level 1, per program |
| 2 | UPITA | "users alternate PIT" | a program's alternative page table | level 1, per program |
| 3 | FUPIT | "remote file user PIT" | remote file access user | - |
| 4 | FPIT | "file system PIT" | the file system segment | file-system monitor calls |
| 5 | 5PIT | the ND-500 PIT | MON 60 and the ND-500 system monitor | ND-500 calls |
| 6 | XPIT | the XMSG PIT | XMSG | level 5 |
| 7 | DPIT | "Data PIT" | resident data: RT descriptions, datafields, system variables, all windows | **alternative table of every system level** |
| 10 | RPIT | "Resident code" | most monitor calls, INBT/OUTBT; K05 also segment administration | level 4; K05 also level 3 |
| 11 | SPIT | "SINTRAN PIT" | one at a time: command segment, RT loader, DMAC, error program; page 13 always the edit routines | - |
| 12 | MPIT | "Monitor PIT" | monitor level, internal interrupts, drivers for levels 10-13 | levels 0, 1 (start), 2, 10, 12, 13, 14; K05 also 11 |
| 13, 14 | X5DP1, X5DP2 (X5DPT) | "ND-500 name and standard domain segment PITs" | ND-500 name tables / standard domains | - |
| 15 | IPIT | **not spelled out in any ND document we have** | L and later: segment administration and mass storage | L07, M06: levels 3 and 11 |
| 16 | - | - | unused | - |
| 17 | DTPIT | user page table "for direct tasks" | direct tasks; maps DPIT during start-up | direct tasks |

Nearly every code table also holds the **micro-common** and the **common code** at its bottom pages:
the kernel routines that must be reachable whatever table is active.

---

## 5. What changed between the versions

| | K05 | L07 | M06 |
|---|-----|-----|-----|
| Level 3 (segment administration) | RPIT (10) | IPIT (15) | IPIT (15) |
| Level 11 (mass storage) | MPIT (12) | IPIT (15) | IPIT (15) |
| Symbol `NIPIT` (the IPIT constant) | does not exist | `064000` | `064000` |
| All other levels | same | same | same |

So L moved paging and the disk drivers out of the crowded tables into a new page table of their
own, IPIT. M kept the L layout.

---

## 5a. The registers, bit by bit

![PCR MMS-2](images/register-pcr-mms2.svg)

![PCR MMS-1](images/register-pcr-mms1.svg)

![STS](images/register-sts.svg)

![Page table entry](images/register-page-table-entry.svg)

## 6. How this was read, and how to check it

| Version | `PCCS` address (own symbols) | Read from |
|---------|------------------------------|-----------|
| K05 | `030001` (`SYMBOLS/K05/SYMBOL-2-LIST`) | `versions/K-VSX-500/resident/SINTRAN-DATA_commoncode.bin` |
| L07 | `031776` (`SYMBOLS/L07/SYMBOL-2-LIST`) | `versions/L-VSX-500/resident/SINTRAN-DATA_commoncode.bin` |
| M06 | `031777` (`SYMBOLS/M06/SYMBOL-2-LIST`) | `versions/M-VSX-500/resident/SINTRAN-M-DATA_commoncode.bin` |
| J | `120766` (`SYMBOLS/J/`) | no carve - not read |

Read 16 big-endian words at byte offset `address * 2`. Each word is decoded as:

```
bits 14-11  normal page table      bits 6-3  level (equals the table index - a built-in check)
bits 10-7   alternative page table bit 2     1 = 16-page-table mode
bits 1-0    ring
```

The format is from the Monitor Calls manual (`INIPRI`) and the VSX System Documentation
(`INIPRI`/`ACTPRI`). Three checks agree:
- the level field equals the table index in all 48 words;
- the symbol constants decode to the same table numbers: `NMPIT=050000` is 12, `NIPIT=064000` is 15,
  `NRPIT=040000` is 10, `NXPIT=030000` is 6, `ADPIT=001600` is 7;
- the source table in `SINTRAN/NPL-SOURCE/NPL/PH-P2-RESTART.NPL` uses the same constants.

**Corrected elsewhere on 2026-12-12** (each now points here):
- `SINTRAN/OS/04-MMU-CONTEXT-SWITCHING.md` 5.1-5.2: it showed only the 4-page-table layout (the original MMU), wrong `NMPIT`/`NIPIT` values, and the ring order backwards. Its later sections (5.3, 7, 8) still use the 4-page-table model and have not been reviewed.
- `SINTRAN/OS/00-SINTRAN-ARCHITECTURE-OVERVIEW.md` A.1: it called level 3 the monitor level.
- `SINTRAN/OS/SEGMENTS-INTRO-AND-DEEP-DIVE.md`: it said ring 3 gives less privilege.

Pictures: `images/*.svg`, drawn from the table in section 3. If the table changes, change the pictures with it.

# SINTRAN III MMU Reconfiguration During Context Switches

**Understanding Page Table Switching Between Processes**

**Version:** 1.0  
**Last Updated:** October 16, 2025  
**Purpose:** Explain how the SINTRAN III MMU is reconfigured with new page tables when switching between processes

---

## Table of Contents

1. [Overview](#1-overview)
2. [The ACTPRI Field](#2-the-actpri-field)
3. [Context Switch Mechanism](#3-context-switch-mechanism)
4. [RT-Description Structure](#4-rt-description-structure)
5. [PCR Format and Meaning](#5-pcr-format-and-meaning)
6. [Context Switch Examples](#6-context-switch-examples)
7. [PIT Selection Logic](#7-pit-selection-logic)
8. [C# Implementation](#8-csharp-implementation)

---

## 1. Overview

SINTRAN III uses the ND-100's **Memory Management Unit (MMU)** with **Page Index Tables (PITs)** to provide each program with its own virtual address space. When the operating system switches from one process to another, it must reconfigure the MMU to use the new process's page tables.

### Key Concepts

- **PCR (Paging Control Register)**: one per level; in SINTRAN VSX (16-page-table mode) it specifies the normal and alternative page table (0-17 octal), the level and the protection ring (corrected 2026-12-12)
- **ACTPRI Field**: word at offset 17 octal (15 decimal) in the RT description: the program's level-1 PCR word (corrected 2026-12-12)
- **TRR PCR**: Machine instruction that loads a new value into the PCR
- **Context Switch**: The process of saving one program's state and loading another's

---

## 2. The ACTPRI Field

### 2.1 Location and Size

**Corrected 2026-12-12.** Offsets from the symbol tables (identical in K05, L07 and M06):

```
RT description offset 17 (octal) = 15 (decimal): ACTPRI, the program's current level-1 PCR word
RT description offset 16 (octal) = 14 (decimal): INIPRI, its initial value
Size: 16 bits (1 word) each
```

This section earlier said offset 19 decimal (023 octal).

### 2.2 ACTPRI Word Format

`ACTPRI` is the whole paging control register (PCR) word; the source loads it straight into the PCR
(`*TRR PCR`). The PCR has two layouts. The drawings below are from RetroCore's ND-100 CPU code
(`Emulated.HW/ND/CPU/ND100/Registers.MMS.cs`, the PCR comment).

**MMS-1, 4 page tables** (the original ND-100 memory management):

```
+-----------+------+-------+---------+---+-------+
|15   -   11| 10-9 | 8 - 7 | 6  -  3 | 2 | 1 - 0 |
+-----------+------+-------+---------+---+-------+
| Not avail |  PT  | APT   | Level   | 0 | Ring  |
+-----------+------+-------+---------+---+-------+
```

![PCR, MMS-1 layout](../../tools/sintran-segment-carver/images/register-pcr-mms1.svg)

**MMS-2, 16 page tables** (used by SINTRAN VSX; bit 2 = 1 selects this layout):

```
+-----------+------+-------+---------+---+-------+
|15         | 14-11|10 - 7 | 6  -  3 | 2 | 1 - 0 |
+-----------+------+-------+---------+---+-------+
| Not avail |  PT  | APT   | Level   | 1 | Ring  |
+-----------+------+-------+---------+---+-------+
```

![PCR, MMS-2 layout](../../tools/sintran-segment-carver/images/register-pcr-mms2.svg)

- PT = normal page table, used for instruction fetch and P-relative references.
- APT = alternative page table, used for data when status bit 0 (PTM) is 1; see the status register picture below.
- Level = which of the 16 PCRs `TRR PCR` writes. Ring 3 is the most privileged.
- The MMS-2 layout matches the carved `PCCS` tables of K05, L07 and M06 byte for byte.

The other registers this document uses:

![Status register](../../tools/sintran-segment-carver/images/register-sts.svg)

![Page table entry](../../tools/sintran-segment-carver/images/register-page-table-entry.svg)

What each page table and level is: `../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md`.

### 2.3 Building an ACTPRI Value

Patterns from the source code (the NPL constants are added together):

```npl
% Resident code (RPIT, page table 10):
"NRPIT+ADPIT+ALEVB+ERNG2"=:RTREF.ACTPRI

% ND-500 monitor (5PIT, page table 5):
"N5PIT+ADPIT+ALEVB+ERNG2"=:RTREF.ACTPRI

% SINTRAN PIT (SPIT, page table 11): command segment, RT loader
"NSPIT+ADPIT+ALEVB+ERNG2"=:RTREF.ACTPRI
```

Where (values from the symbol tables):
- `NRPIT=040000`, `N5PIT=024000`, `NSPIT=044000` - the normal page table, in bits 14-11
- `ADPIT=001600` - alternative page table 7, DPIT (the data PIT)
- `ALEVB=000010` - level 1, in bits 6-3
- `ERNG2` - ring 2

---

## 3. Context Switch Mechanism

### 3.1 High-Level Context Switch Flow

```mermaid
flowchart TD
    A[Program A Running] -->|Timer interrupt or IO wait| B[Save A registers]
    B --> C[Save A CPU state to A RT Description]
    C --> D[Scheduler selects Program B]
    D --> E[Load B RT Description address into X]
    E --> F[Load B ACTPRI into A register]
    F --> G[Execute TRR PCR]
    G --> H[MMU now uses B page tables]
    H --> I[Restore B registers from RT Description]
    I --> J[Program B Running]

    style A fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#fff
    style J fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#fff
    style G fill:#F44336,stroke:#C62828,stroke-width:2px,color:#fff
    style H fill:#009688,stroke:#00695C,stroke-width:2px,color:#fff
```

### 3.2 Detailed NPL Code Example

From `MP-P2-N500.NPL` lines 74-78 (context switch to program in `X`):

```npl
IF X=CURPROG THEN
    "FROMESC"; *IRW ALEVB DP                % Force program to start in FROMESC
    "N5PIT+ADPIT+ALEVB+ERNG2"
    A=:X.ACTPRI; *TRR PCR                   % Store A into ACTPRI, then load A into the PCR
ELSE
    % Different handling for non-current program
FI
```

**Step-by-step:**
1. Check if `X` points to current program's RT-description
2. If yes:
   - Set restart address to `FROMESC`
   - Load the constant `"N5PIT+ADPIT+ALEVB+ERNG2"` into A (normal page table 5PIT, alternative DPIT, level 1, ring 2)
   - **Store** it into the program's `ACTPRI` (`A=:X` stores A into X; corrected 2026-12-12)
   - Execute `*TRR PCR`, which loads A into the paging control register

### 3.3 The TRR PCR Instruction

```
*TRR PCR - Transfer Register to PCR

Before: A register contains new PCR value
After:  PCR contains value from A
        MMU now uses PITs specified in new PCR
        All subsequent memory accesses use new page tables
```

**Hardware behavior:**
- Takes the 16-bit value from the A register (layout in section 2.2; corrected 2026-12-12, earlier said bits 0-5)
- Loads it into a paging control register: the source puts the target level in bits 6-3 (`ALEVB` = level 1)
- Whether a pipeline or cache flush is needed is not documented here (not checked)

---

## 4. RT-Description Structure

### 4.1 Complete RT-Description Layout

> **Not reliable - checked 2026-12-12 against the L07 symbol tables.** The offsets below are decimal and do
> not match the symbols (which are octal): `DTIM1=4`, `DTIM2=5`, `DTINT=6`, `STADR=10`, `INIPR=16`,
> `ACTPR=17`, `BRESL=20`, `RSEGM=21`. The saved registers `DPREG`..`DBREG` are offsets 0-7 of the
> separate **register block** (VSX System Documentation), not of the RT description. Use the symbol
> tables (`SINTRAN/NPL-SOURCE/SYMBOLS/<version>/`) until this table is rebuilt.


```
Offset  Field Name      Size    Description
─────────────────────────────────────────────────────────────────
  0     TLNK           16 bits  Time queue link
  1     STATE/PRIORITY 16 bits  State flags + priority
  2-3   DTIM1/DTIM2    32 bits  Scheduled time (DOUBLE)
  4-5   DTINT1/DTINT2  32 bits  Time interval (DOUBLE)
  6     STADR          16 bits  Start address
  7     SEGM           16 bits  Segment numbers (packed)
  8     DPREG          16 bits  Saved P register (PC)
  9     DXREG          16 bits  Saved X register
 10     DTREG          16 bits  Saved T register
 11     DAREG          16 bits  Saved A register
 12     DDREG          16 bits  Saved D register
 13     DLREG          16 bits  Saved L register
 14     DSREG          16 bits  Saved status register
 15     DBREG          16 bits  Saved B register
 16     WLNK           16 bits  Waiting/execution queue link
 17     ACTSEG1        16 bits  Active segment 1
 18     ACTSEG2        16 bits  Active segment 2
 19     ACTPRI         16 bits  *** ACTUAL PRIORITY + PCR VALUE ***
 20     BRESLINK       16 bits  Beginning of reservation queue
 21     RSEGM          16 bits  Reserved segment
 22-25  BITMAP-BITM3   64 bits  Segment bitmaps (4 words)
```

### 4.2 Why ACTPRI is Crucial

The `ACTPRI` field serves dual purposes:

1. **Scheduling**: Contains priority information (bits 0-7)
2. **Memory Management**: Contains PCR value specifying which page tables to use

When a program is activated, its `ACTPRI` is loaded into the CPU's PCR, immediately changing the memory mapping.

---

## 5. PCR Format and Meaning

### 5.1 PCR Bit Layout - two paging modes

**Correction 2026-12-12.** The ND paging hardware has two layouts:

- **Four page tables** ("normal" and "extended four-page-table" mode). This is the NORD-10 and original
  ND-100 MMU: "ND-100 has 4 page tables" (ND-06.014.2A section 2.3.6). This section earlier showed only this
  mode, with 2-bit page-table fields. Those bit positions have **not** been checked against the manual,
  because the OCR of its bit chart is damaged.
- **Sixteen page tables** (extended mode, ND-110 and later): "Extended mode may use either four or
  sixteen page tables" (ND-06.026.1 section 3.3). **SINTRAN III VSX runs in this mode.** Bit 2 of every
  PCR value SINTRAN loads is 1, meaning 16-page-table mode (VSX System Documentation, `INIPRI` format).

16-page-table layout, checked against the carved bytes of K05, L07 and M06:

| Bits | Field |
|------|-------|
| 14-11 | normal page table (0-17 octal) |
| 10-7 | alternative page table |
| 6-3 | program level |
| 2 | 1 = 16-page-table mode |
| 1-0 | ring |

**Rings: ring 3 is the MOST privileged**, ring 0 the least. Only ring 3 may access the page tables
(ND-06.014.2A section 2.3.6.2). This section earlier said the opposite.

### 5.2 Common PCR Values

**Correction 2026-12-12.** The symbol values listed here earlier (`NMPIT = 0`, `NRPIT = 1`, `NIPIT = 3`) were
wrong. The real values and the decoded `PCCS` table for every carved version, with what each level does,
are in one place: `../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md`. Short version:
`NMPIT` = page table 12 (MPIT), `NIPIT` = 15 (IPIT), `NRPIT` = 10 (RPIT), `NXPIT` = 6 (XPIT), `ADPIT` = alternative 7 (DPIT).

### 5.3 PIT to Address Space Mapping

**Corrected 2026-12-12.** This section earlier listed four page tables (0 Basic, 1 RPIT, 2 MPIT, 3 IPIT).
SINTRAN VSX uses sixteen, and the numbers were wrong. What each page table holds, under ND's own names,
is in `../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md` section 4.

---

## 6. Context Switch Examples

### 6.1 Example 1: Switching to RT Program

From `CC-P2-COMMON.NPL` lines 305-314:

```npl
RCTMOD: IF X.PORTNO=0 THEN EXITA FI
        A:=L+1=:"RETAD"
        X=:L
        "NRPIT+ADPIT+ALEVB+ERNG2"; *IOF    % Build PCR for RPIT
        A=:CURPROG.ACTPRI; *TRR PCR; ION   % Load and switch page tables
        MLEV; *MCL PIE                     % Mask interrupt level
        L=:X; CALL XISTAD; CALL CTMOD
        0/\0
        "NSPIT+ADPIT+ALEVB+ERNG2"; *IOF    % Restore original PCR
        X=:L
        A=:CURPROG.ACTPRI; *TRR PCR; ION   % Switch back
        MLEV; *MST PIE
        L=:X; GO RETAD
```

**What it does** (corrected 2026-12-12; in NPL, `A=:X` **stores** A into X):
1. `RCTMOD` is called from `TERMODE`, which runs in SPIT (source comment: "ROUTINE CALLED FROM TERMODE (SPIT)").
2. It builds a level-1 PCR value with normal page table RPIT (`NRPIT`), alternative DPIT (`ADPIT`), ring 2,
   **stores** it into the calling program's `ACTPRI`, and loads it with `*TRR PCR`.
3. It calls `CTMOD`, which is in RPIT, on level 1 in the program's context.
4. It stores and loads the SPIT value (`NSPIT`) the same way, and returns to SPIT.

So `ACTPRI` is the program's level-1 PCR word. System code running on behalf of a program changes it to
switch page tables (see 6.4).

### 6.2 Example 2: Temporary PIT Switch for Access

From `RP-P2-CONFG.NPL` lines 199-210:

```npl
XXVAL:  X=:XAREG; X:=L=:"XLREG"                     % Save registers
        RTREF.ACT1SEG=:XOLD1SEG; X.RSEGM=:XRSEGM    % Save old segments
        T=:X.ACT1SEG; 0=:X.RSEGM                    % Set new segment
        RTREF; CALL LAMINHIBIT                       % No LAMUS
        XAREG=:D:=XFLAG=:L; T:=XVAL                 % Get value and address
        RTREF.ACTPRI/\ACLEAR\/AUPIN=:X.ACTPRI
        *TRR PCR                                     % **Set up PCR to access segment**
        X:=D                                         % Address in X
        IF L=0 THEN
            T=:X.S0                                  % Put value
        ELSE
            T:=X.S0                                  % Get value
        FI
        *IOF
        "NRPIT+ADPIT+ALEVB+ERNG2"; *TRR PCR         % **Restore original PCR**
        A=:RTREF.ACTPRI; *ION
```

**What it does** (corrected 2026-12-12):
1. `RTREF.ACTPRI/\ACLEAR\/AUPIN`: clear the alternative-page-table field (`ACLEA=074177`) and set it to
   page table 1, UPITN (`AUPIN=000200`). That is the user's own normal page table, used for data.
2. `*TRR PCR`: the next data references go through the user's page table, so the value is read or written in the program's segment.
3. Load the RPIT value again and store it back into `ACTPRI`.

### 6.3 Example 3: ND-500 Specific Switch

From `CC-P2-N500.NPL` lines 72-78:

```npl
IF A=RTREF THEN EXIT FI
OD
A=:D
"N5PIT+ADPIT+ALEVB+ERNG2"
A=:RTREF.ACTPRI; *TRR PCR                 % Switch to 5PIT
T:=5MBBANK; X:=D.MESSBUFF                % X=ND-500 message addr
A:=L; *AAX LRET; STATX                    % Address to return to
```

**What it does** (corrected 2026-12-12): sets the level-1 normal page table to 5PIT (`N5PIT=024000`, page table 5),
where MON 60 and the ND-500 system monitor are mapped, to reach the ND-500 message buffer. It is not a page
table for "ND-500 programs".

### 6.4 Example 4: the file system (added 2026-12-12)

From `CC-P2-COMMON.NPL` (around address `020576`):

```npl
OUT:   % GET BACK FILE SYSTEM SEGMENT(S):
       T:=OLDSG; CALL M1MEXY
       % CHANGE PAGE TABLE TO FILE SYSTEM PIT:
       RTREF.ACTPRI/\NCLEAR+NFPIT=:X.ACTPRI; *TRR PCR
```

The file system has no interrupt level of its own. A file-system monitor call runs on **level 1, in the
calling program's context**: the normal-page-table field of that program's `ACTPRI` is cleared
(`NCLEA=003777`) and set to FPIT (`NFPIT=020000`, page table 4), then loaded into the PCR. This is source
code; it has not been checked in the carved bytes.

Constants (same in K05, L07 and M06 symbols): `NFPIT=020000` (4), `NSPIT=044000` (11), `N5PIT=024000` (5),
`NRPIT=040000` (10), `NMPIT=050000` (12), `NIPIT=064000` (15, not in K05), `ADPIT=001600` (alt 7),
`AUPIN=000200` (alt 1), `NCLEA=003777`, `ACLEA=074177`.

---

## 7. PIT Selection Logic

**Rewritten 2026-12-12.** The earlier decision tree (RT programs in "RPIT PIT 1", background in "MPIT PIT 2")
was wrong. What the source and the carved bytes show:

1. **Each interrupt level has a fixed job and page table**, set from `PCCS` at start-up:
   `../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md` section 3.
2. **Programs (RT and background) run on level 1** with their own page tables: UPITN (1) normal, UPITA (2)
   alternative. Their level-1 PCR word is `ACTPRI` in the RT description.
3. **System code that runs for a program stays on level 1 and swaps the program's page table** by rewriting
   `ACTPRI` and loading it with `*TRR PCR`: SPIT for the command segment and RT loader, RPIT for resident code,
   FPIT for the file system, 5PIT for ND-500 calls (section 6).
4. **The alternative page table is DPIT (7)** for system code, or the user's own table (UPITN, via `AUPIN`)
   when system code must reach the user's data.

---

## 8. C# Implementation

**Rewritten 2026-12-12.** The earlier code read the PCR from bits 8-13 of `ACTPRI` with 2-bit page-table fields,
and showed sample output that was never produced by a real run. `ACTPRI` **is** the PCR word: the source
loads it straight into the PCR (`A:=...ACTPRI; *TRR PCR`). The 16-page-table layout, checked against the
carved `PCCS` of K05, L07 and M06:

```csharp
/// <summary>
/// One SINTRAN VSX paging control register word (PCR), as held in PCCS and in an RT description's ACTPRI.
/// Layout (16-page-table mode): bits 14-11 normal page table, 10-7 alternative page table,
/// 6-3 program level, bit 2 = 1 for 16-page-table mode, bits 1-0 ring (3 = most privileged).
/// Source: carved PCCS in K05/L07/M06, VSX System Documentation (INIPRI/ACTPRI format).
/// </summary>
public readonly struct PagingControlWord
{
    public readonly ushort Value;

    public PagingControlWord(ushort value) => Value = value;

    public int NormalPageTable => (Value >> 11) & 0xF;      // e.g. 12 octal = MPIT
    public int AlternativePageTable => (Value >> 7) & 0xF;  // 7 = DPIT for system levels
    public int Level => (Value >> 3) & 0xF;
    public bool SixteenPageTableMode => (Value & 0x4) != 0;
    public int Ring => Value & 0x3;

    /// <summary>The file-system switch from CC-P2-COMMON.NPL: clear the normal field (NCLEA), set FPIT (NFPIT).</summary>
    public PagingControlWord WithNormalPageTable(int pit) =>
        new PagingControlWord((ushort)((Value & 0x07FF) | ((pit & 0xF) << 11)));
}
```

Example, L07 level 11 (`PCCS[11] = 065736` octal): normal 15 (IPIT), alternative 7 (DPIT), level 11, 16-table mode, ring 2.

---

## Summary

### Key Points

1. **ACTPRI field** at offset 17 octal in the RT description holds each program's level-1 PCR word
2. **Context switches** involve:
   - Saving current program's registers to its RT-Description
   - Loading new program's ACTPRI value
   - Executing `*TRR PCR` to reconfigure MMU
   - Restoring new program's registers

3. **PCR determines** (16-page-table mode in SINTRAN VSX):
   - Which PIT (0-17 octal) provides normal address mapping
   - Which PIT provides alternative address mapping  
   - What protection ring (0-3, 3 = most privileged) the program runs in

4. **PIT selection**: each level has a fixed page table from `PCCS`; programs run on level 1 with their own tables,
   and system code working for a program swaps the level-1 normal table (SPIT, RPIT, FPIT, 5PIT) by rewriting `ACTPRI`

5. **MMU switching is fast**:
   - Single instruction (`*TRR PCR`)
   - Whether a cache or TLB flush is needed: not documented here (not checked)
   - Immediate effect on all memory accesses

### Critical NPL Pattern

Every context switch follows this pattern:

```npl
% Switch the running program's page tables (A=:X STORES A into X)
A=:X.ACTPRI    % store the new PCR word into the program's ACTPRI
*TRR PCR       % and load it into the paging control register
% Continue execution with new page tables active
```

This simple two-instruction sequence is what changes the entire memory mapping for the process!

---

**End of MMU Context Switching Documentation**

*For more information, see:*
- `KERNEL/00-SINTRAN-ARCHITECTURE-OVERVIEW.md` - MMU architecture
- `KERNEL/01-BOOT-SEQUENCE.md` - PIT initialization
- `KERNEL/KERNEL-ACCESS-EMULATOR.md` - C# implementation details


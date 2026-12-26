# MON 104B (octal) - HOLD (SuspendProgram)

Suspend the calling program / yield the CPU at a chosen priority. Short name `HOLD`.

**Status:** **byte-verified** dispatch + worker body. The worker is in **`025-S3IRPIT`** (page table 10).
All addresses/values **octal**.

> **CORRECTION: the worker was read in the wrong image.** HOLD runs on level 1 in page table 10
> (`SINTRAN/OS/35-MON-CALL-LEVEL-AND-PAGE-TABLE.md`, row 104: "level 1, 10 RPIT"), and page table 10
> is `025-S3IRPIT`, not `026-S3IMPIT`. The reading of the right image is in the section
> [HOLD in 025-S3IRPIT](#hold-in-025-s3irpit) below. The older reading of `026-S3IMPIT` (a
> five-entry ladder of `LDA`/`JMP` ending in `EXIT`) is kept further down, marked **wrong image**.
> [`104B-SuspendProgram.ASM`](104B-SuspendProgram.ASM) and
> [`104B-SuspendProgram.pseudo.c`](104B-SuspendProgram.pseudo.c) are from that wrong image too.

> **OVERLAY RESOLVED 2026-07-13.** An intermediate pass flagged this worker as "a data table,
> not code". That was an overlay error: at `040645B` the `003-S3CP` overlay holds a powers-of-ten
> CONSTANT table (`100000000, 10^7 .. 10^0`), used by the neighbouring clock/decimal code. The
> real HOLD worker is in the **monitor-PIT overlay `026-S3IMPIT`** (identical in `017-S3SMPIT`) -
> the view the monitor level actually runs in, since `CALLP` dispatches there. See
> `SINTRAN/CARVING-HANDOFF.md` section 3a and the overlay trap in the `sintran-carving` skill.

- **Full disassembly:** [`104B-SuspendProgram.ASM`](104B-SuspendProgram.ASM).
- **Emulator model:** [`104B-SuspendProgram.pseudo.c`](104B-SuspendProgram.pseudo.c).

---

## Dispatch path

```mermaid
flowchart LR
    A["User program<br/>MON 104B"] --> B["ENT14 level-14<br/>026-S3IMPIT :072167B"]
    B --> C["GOTAB[104B] = MFELL<br/>:071543B"]
    C --> D["MFELL level switch<br/>:072114B -> CALLP 032201B"]
    D --> E["MCTAB[104B] = HOLD<br/>044-S3IDPIT :005724B = 040645B"]
    E --> F["HOLD worker<br/>025-S3IRPIT :040645B"]
    class A blue
    class B,C,D,E teal
    class F green
    classDef blue fill:#E3F2FD,stroke:#0D47A1,color:#0D47A1
    classDef teal fill:#E0F7FA,stroke:#00838F,color:#00838F
    classDef green fill:#E8F5E9,stroke:#2E7D32,color:#2E7D32
```

---

## Code location (dispatch path)

Byte offset = `(addr - loadbase)` in octal words x 2 (decimal); reproduced with `dd`.

| Role | Segment | Addr (octal) | Byte offset | Symbol | Verdict |
|------|---------|--------------|-------------|--------|---------|
| MCTAB[104B] slot | [044-S3IDPIT.asm](../../segments-ref/044-S3IDPIT/044-S3IDPIT.asm) | `005724B` = `040645B` | 1960 | -> `HOLD` | **VERIFIED** |
| HOLD worker body | `025-S3IRPIT` | `040645B-040712B` | 6986 | `HOLD` | **VERIFIED** (bytes and page table) |
| (wrong image) | [026-S3IMPIT.asm](../../segments-ref/026-S3IMPIT/026-S3IMPIT.asm) | `040645B-040663B` | 6986 | - | **WRONG IMAGE**, kept below |

**Verify by hand** (from `...\versions\L-VSX-500\segments\`):
```
dd if=044-S3IDPIT.bin bs=1 skip=1960 count=2 | od -An -tx1   ->  41 a5   (= 040645B = HOLD)
dd if=025-S3IRPIT.bin bs=1 skip=6986 count=2 | od -An -tx1   ->  ba 1e   (= 135036B, JPL I 36 -> GET2)
dd if=026-S3IMPIT.bin bs=1 skip=6986 count=2 | od -An -tx1   ->  48 11   (= 044021B, the wrong image)
```

---

## HOLD in 025-S3IRPIT

Base `032000`. Words read from `025-S3IRPIT.bin`; names and values from SYMBOL-1-LIST L07
(`SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`). Every pointer word below matches the symbol value.

| Address | Word | What it does |
|---|---|---|
| 040645 | 135036 `JPL I 36` | through 040703 = 000370 **GET2**: fetch the two parameters |
| 040646-040651 | 044421 `LDA ,B 21`, 050420 `LDT ,B 20`, 142006 skip if T = 0, 124020 `JMP 20` | A, T := the two words; T = 0 goes to 040671 |
| 040652 | 135032 `JPL I 32` | through 040704 = 041235 **CLCON** (the count in basic time units) |
| 040653-040657 | 025032 `LDD I 32` (040705 = 004136 **ATIME**), add, `LDX I 30`, 022004 `STD ,X 4` | wake time = now + count, into RT description words 4-5 |
| 040660 | 135027 `JPL I 27` | through 040707 = 011144 **FTIMQ** (take it out of the time queue) |
| 040661-040663 | 046001 `LDA ,X 1`, 174135 `BSET ZRO 130 DA`, 006001 `STA ,X 1` | status bit 11 cleared |
| 040664-040667 | 175165 `BSKP ZRO 160 DA`; 135022 `JPL I 22` (040710 = 011100 **TTIMQ**); 125022 `JMP I 22` (040711 = 010323 **RETRT**) | into the time queue, then the normal return to the program |
| 040671-040702 | the T = 0 path: word 0 of the block not 0 -> FTIMQ; status bits 11, 12 and 14 cleared; 125010 `JMP I 10` (040712 = 010341 **RET**) | |

There is **no write of the saved P** in HOLD: the program goes into the time queue and leaves through
RETRT with its P where the monitor call left it, the word after the MON.

---

## Instruction walkthrough (WRONG IMAGE: 026-S3IMPIT, kept for the record)

Full listing: [`104B-SuspendProgram.ASM`](104B-SuspendProgram.ASM).

The worker is a **5-way priority-ladder** (`040645B-040655B`): five entry points, each loading a
different priority level into `A` (`21B / 20B / 17B / 16B / 15B`), all jumping to a common tail at
`040656B`. The tail (`040656B-040663B`) sets `B` and `L` from a saved value (`LDT -115 / RADD CLD
ST DB / RADD CLD ST DL`), enables interrupts (`ION`), and `EXIT`s - i.e. it returns control to the
scheduler at the chosen priority. This is the classic shape of a suspend/yield primitive.

---

## Parameter / register contract (WRONG IMAGE, see above)

| Reg / field | Dir | Meaning | Verdict |
|-------------|-----|---------|---------|
| entry point | in | selects the priority level (`21B..15B`) at which to suspend | VERIFIED (bytes) |
| `A` | internal | holds the selected priority, staged for the tail | VERIFIED (bytes) |
| `T` (`,B -115`) | internal | saved base/link value restored into `B` and `L` | VERIFIED (bytes) |
| return | out | via `ION` + `EXIT` (to the scheduler) | VERIFIED (bytes) |

The mapping from the caller's MON-104B arguments to the specific priority entry point is **inferred**
(it is set by the level switch / caller wrapper, not visible in this body).

---

## Pseudo-code (for an emulator) (WRONG IMAGE)

See **[`104B-SuspendProgram.pseudo.c`](104B-SuspendProgram.pseudo.c)** - the priority-ladder and the
`ION`/`EXIT` tail are byte-verified; the argument-to-priority mapping is inferred.

---

## Honest caveats

**What is byte-proven:** `MCTAB[104B] = 040645B = HOLD`; the worker at `040645B` in `025-S3IRPIT`, the
image of page table 10 that HOLD runs in, is the code in [HOLD in 025-S3IRPIT](#hold-in-025-s3irpit).

**Wrong image (the old text, kept):** the worker at `040645B` in `026-S3IMPIT`
is a coherent 5-entry priority ladder ending in `ION`/`EXIT`.

**What is NOT proven (025-S3IRPIT):** the words of HOLD are read and the pointer words match the
symbol list, but the routines it calls (GET2, CLCON, FTIMQ, TTIMQ, RETRT, RET) were not read here. So
what the status bits 11, 12 and 14 mean, what word 0 of the block holds on the T = 0 path, what the
`BSKP` at 040664 tests, and how CLCON turns the time unit into basic units are not shown by this folder.

**Wrong image (the old text, kept):** that `026-S3IMPIT` (as opposed to `017-S3SMPIT`, its byte-identical swap
twin) is the exact overlay the monitor maps for this call - the two are indistinguishable by bytes.
The overlay choice rests on "coherent code + the monitor-PIT architecture (CALLP dispatches on this
level)", not a followed pointer. The `003-S3CP` reading (a powers-of-ten table) is definitively the
WRONG overlay and is retired.

Method: [../../../../../EXTRACTING-RESIDENT-CODE.md](../../../../../EXTRACTING-RESIDENT-CODE.md) ·
master map: [../../MON-CALL-INDEX.md](../../MON-CALL-INDEX.md).

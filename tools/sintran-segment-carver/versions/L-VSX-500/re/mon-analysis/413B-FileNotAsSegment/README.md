# MON 413B (octal) - FileNotAsSegment (FSCDNT)

Disconnects a file that was connected as a segment by `FileAsSegment` (MON 412B).
The file is **not closed** (a file is also disconnected automatically by
`CloseFile`). This is an **ND-500 monitor call** (octal >= 0400), not an ND-100
native call.

**Status:** routing byte-proven (ND-500 call via the S3SM5 0x60 vector table,
**not** the ND-100 GOTAB); the worker body is real SINTRAN L bytes carved from
`030-S3SM5.bin` as one contiguous region bounded by the next handler entry. The
body semantics are largely **INFERRED** - see [Honest caveats](#honest-caveats).
ND-100 addresses are octal; ND-500 offsets are hex byte offsets (the code is
byte-addressed).

- **Full disassembly:** [`413B-FileNotAsSegment.ASM`](413B-FileNotAsSegment.ASM) - the actual ND-500 handler body (single carved region).
- **Bytes live once in** the canonical segment layer: [`../../segments-ref/`](../../segments-ref/).

---

> **SUPERSEDED 2026-12-25 (see [the aligned carve](#aligned-carve-2026-12-25) at the end).** The routing below
> is wrong: `030-S3SM5` is ND-100 code (word base `040000B`), and the vector table starts at word `040041B`, not at
> byte `0x60`. The slot this page calls 413B (`040473B` = `0xbb73` = `135563B`) is **MO432**'s. The real 413B worker
> is **MO413 = `133020B`**. The ND-500 decode, the region `0xbb73..0xbb9e` and the pseudo-code are of the wrong
> routine. Kept below unchanged as the record of what was believed.

## Dispatch path

```mermaid
flowchart TD
    A["ND-500 process<br/>MON 413B (FileNotAsSegment)"] --> B["MCHANDEL<br/>MCNO=413B (not 347B, not 500B-523B)"]
    B --> C["NORMMC<br/>forward to System Monitor"]
    C --> D["S3SM5: 0x60 vector table<br/>slot = 0x60 + 2*413B = 0x0276"]
    D --> E["handler @ file 0xbb73<br/>disconnect-file-segment body"]
    class A blue
    class B,C,D teal
    class E green
    classDef blue fill:#E3F2FD,stroke:#0D47A1,color:#0D47A1
    classDef teal fill:#E0F7FA,stroke:#00838F,color:#00838F
    classDef green fill:#E8F5E9,stroke:#2E7D32,color:#2E7D32
```

The 413B slot (`0x0276`) holds `0xbb73`, a **distinct** handler (unlike 412B, this
entry is not shared). The region is bounded above by the next handler entry
`0xbb9e` (the MON 414B vector target), giving a proven single contiguous slice.

---

## Code location (dispatch path)

Rows are in execution order. ND-500 rows in `030-S3SM5` are **byte-addressed**
(byte offset is the file offset directly, no x2).

| Role | Segment (full disasm) | Addr / file offset | Byte offset (dec) | Symbol | Verdict |
|------|------------------------|--------------------|-------------------|--------|---------|
| S3SM5 0x60 vector slot 413B | [030-S3SM5.asm](../../segments-ref/030-S3SM5/030-S3SM5.asm) · [.hex](../../segments-ref/030-S3SM5/030-S3SM5.hex) | file off `0x0276` | 630 | value `0xbb73` | **VERIFIED** (bytes) |
| Handler body (disconnect-file-segment) | [030-S3SM5.asm](../../segments-ref/030-S3SM5/030-S3SM5.asm) · [.hex](../../segments-ref/030-S3SM5/030-S3SM5.hex) | file off `0xbb73..0xbb9e` | 47987..48030 (43 bytes) | `FSCDNT` (L07 name only; not in carved window) | real SINTRAN L bytes; body semantics **inferred** |

**Verify by hand:** `grep '^47987 ' ../../segments-ref/030-S3SM5/030-S3SM5.hex` -> `47987  332`
(octal `332` = `0xda`); then
`dd if=../../../segments/030-S3SM5.bin bs=1 skip=47987 count=8 | od -An -tx1` ->
`da 29 94 c8 0d 61 8f c8` (matches the `.ASM` head `if <<= go $0x29` / `f1 neg` / `if > go`).
The vector slot:
`dd if=../../../segments/030-S3SM5.bin bs=1 skip=630 count=2 | od -An -tx1` -> `bb 73`.

---

## Instruction walkthrough

Full listing: [`413B-FileNotAsSegment.ASM`](413B-FileNotAsSegment.ASM). Key points, by file
offset into `030-S3SM5.bin` (the whole region was carved as one contiguous ND-500 slice):

```
0xBB73  DA 29        if <<= go $0x29    ; conditional guard at the entry
0xBB76  C8 0D        if > go $0xD       ; second short conditional guard
0xBB7C  BA 19 ...    entsn $0x19,...    ; ND-500 frame prologue (enter subroutine)
0xBB8A  BA 15 48     entsn $0x15,b.0x20 ; nested frame / inner routine
0xBB9C  BA 10 48     entsn $0x10,b.0x20 ; last op starting inside the 43-byte region
```

Readable structure: two short conditional guards at the entry, then one or more
`entsn` frame prologues and frame-field loads. That skeleton is *consistent* with
"validate that the file is connected, locate its segment descriptor, detach it from
the domain (leaving the file open), return" - i.e. FSCDNT behaviour. The trailing
`entsn` at `0xbb9c` is a 3-byte op whose last byte lands on the `0xbb9e` boundary
(the next handler entry); it is shown because it starts inside the region. This is
ND-500 code carved as one region bounded by the next handler entry.

---

## Parameter / register contract

This is an ND-500 call; argument transport is the ND-500 MON message block
(`CALLG` argument list), not ND-100 A/X/T registers. Parameter names/order are from
the manual (ND-860228.2 EN p.195); the mapping onto the handler's frame slots is
**inferred**, not byte-proven.

| Field | Dir | Meaning | Verdict |
|-------|-----|---------|---------|
| MON number | in | `413B` routes via MCHANDEL -> NORMMC -> S3SM5 0x60 vector slot `0x0276` = `0xbb73` | **VERIFIED** (bytes) |
| FileNumber | in | file number (see OpenFile). Candidate frame-field loads `r.0xE8` at 0xbb8d | inferred |
| LogSegmentNumber | in | segment number (OPTIONAL parameter) | inferred |
| status / error | out | no status field attributed with confidence | UNVERIFIED |

The user-visible message convention lives in the ND-500 MON caller wrapper and the
S3SM5 message frame, so the precise argument layout is **inferred**, not byte-proven here.

---

## Pseudo-code (for an emulator)

See **[`413B-FileNotAsSegment.pseudo.c`](413B-FileNotAsSegment.pseudo.c)** - a
pseudo-C model of the handler for emulator authors. Every modelled line gives the
**real ND-500 operation** taken from the instruction-semantics reference:
[`../../instruction-semantics/ND500-INSTRUCTION-SEMANTICS.md`](../../instruction-semantics/ND500-INSTRUCTION-SEMANTICS.md)
(register model, addressing modes, branch conditions; note `C=1` means **no-borrow**,
i.e. inverted). Only the routing is byte-verified.

**Misalignment warning:** the body does not decode as a correctly-aligned stream. The
very first op at the entry is a conditional branch (`if <<= go`) with **no preceding
compare** to set its flags, and the 43-byte region holds **three** `entsn` entry ops
(`0xbb7c`, `0xbb8a`, `0xbb9c`) plus a mid-body `init` (`0xbb83`). Per the reference an
`ENT*` is the single first instruction reached by a CALL (Section 8.2) and `init` runs
once at program start (Section 8.1), so multiple `ENT*` and a mid-body `init` cannot
belong to one aligned handler - the raw bytes are ground truth but the mnemonics are
unreliable (Section 9). Those lines are marked **UNVERIFIED (possible misalignment)**
in the pseudo-C and are NOT modelled as behaviour. The descriptor-detach semantics, the
argument-slot mapping, and the status/error contract are **UNVERIFIED**.

---

## Honest caveats

**What is byte-proven:** 413B is an ND-500 call, NOT an ND-100 native MON call. The
S3SM5 0x60 vector slot for 413B (`0x0276`) holds `0xbb73`, and the carved handler
bytes at `0xbb73` are real SINTRAN L bytes on disk. Unlike its sibling 412B, this
entry is **not** shared - `0xbb73` is unique to the 413B slot.

**What is NOT proven:** the body semantics. The `FSCDNT` symbol confirms the
*name/behaviour* only; it is not in the carved window and cannot anchor the entry
byte-exactly. The 43-byte region is bounded above by the next handler entry
(`0xbb9e`, the MON 414B vector target) - a structural bound, not a proven
control-flow `retd` exit inside the window. The argument-slot mapping and the
status/error contract are entirely **inferred / UNVERIFIED** (parameter names come
from the manual, not from proven byte semantics). Confirming this needs an S3SM5
symbol map or runtime tracing; treat the *routing* as reliable and the *exact body
semantics* as provisional.

Method: [../../../../../EXTRACTING-RESIDENT-CODE.md](../../../../../EXTRACTING-RESIDENT-CODE.md) · dispatch reality:
[../../TASK-05-mismatches.md](../../TASK-05-mismatches.md) · master map: [../../MON-CALL-INDEX.md](../../MON-CALL-INDEX.md).

---

## Aligned carve 2026-12-25

By MON lane high, 2026-12-25, for the lane-2 probe M2G4X (new-planc `tools/image/nd500-probes/M2G4X.PLNC`) and the
ND-500 LINKAGE-LOADER H.02 stop in sintranx (413B with one word, the file number, given as both parameters).
READ = read in the bytes here; INFERRED = my reading, not proven.

### The table and the worker (READ)

- `030-S3SM5.bin` byte-swapped, `nd100-dis -a -o -b 040000` (ND-100 code, word-addressed, base `040000B`).
- N500-SYMBOLS (L07) has the labels `MO400`..`MO440`. Each sits in the table word `040041B + N`:
  `MO400 131327` in `040441B`, `MO427 135341` in `040470B`, `MO432 135563` in `040473B`, `MO440 137717` in `040501B`.
  So the ND-500 MON table is indexed `040041B + MON number`, and `MO413` is the 413B worker.
- Word `040454B` (= `040041B + 413B`, file byte 600) holds `b6 10` = `133020B` = `MO413`
  (`dd if=030-S3SM5.bin bs=1 skip=600 count=2 | od -An -tx1`). Its first words, file byte 60448:
  `49 cf b2 03 48 40 aa 40` = `044717 131003 044100 125100`, the listing below.
- Word `040060B` (the old page's table base) holds `0`.

### How the two parameters are taken (READ, the register roles INFERRED)

```
133024  LDX ,B -67        X := the argument area                      (INFERRED: as in MO432 and MO412)
133025  LDD ,X 100        A,D := parameter 1, 32 bits (file number)
133026  SKP IF DA EQL 0 / JMP I 75 -> error   the high half must be 0
133030  COPY SD DA ; STA ,B -176               B-176 := file number
133032  LDA ,B -35 ; SAT 1 ; SKP IF DA EQL ST  one parameter given?  (B-35 = parameter count: INFERRED)
133036    yes: A := 0 -> 133074                 no segment named: "whichever segment"
133040  SAT 2 ; SKP IF DA EQL ST / JMP I 33     other than 1 or 2 parameters -> error
133043  LDD ,X 102        A,D := parameter 2, 32 bits (segment)
133045  A = 177777 and D = 177777 (-1)  -> A := 0 -> 133074   -1: "whichever segment"
133054  A = 0 and D <= 37B              -> A := D -> 133074   segment 0..37B: that segment
133062  A = 0 and D = B-176 (the file number) -> A := 0 -> 133074   THE FILE NUMBER AGAIN: "whichever segment"
133070  otherwise: A := 2 ; JMP I 34 -> error exit             (what the error code becomes: INFERRED)
133074  STA ,B -200       B-200 := the segment (0 = whichever), then the file-number range check at 133075 on
```

### The answer for M2G4X (INFERRED from the READ branches above; lane 2 decides)

- 413B with the file number as its second parameter is taken as if the segment were left out: the file is
  disconnected from whatever segment it is on. Cases 1 and 2 of M2G4X should give the normal return, and the
  next 412B should get the freed segment again.
- So the linker's `413B (105B, 105B)` is a legal call on SINTRAN L07, not an error.
- Also read here: a second parameter of -1 is the same as none; 0..37B names that segment; anything else is an error.
  What follows `133074` (the file range check against `MAXFI`-like constants at `133076`, the walk at `133103`) was not
  carved here.


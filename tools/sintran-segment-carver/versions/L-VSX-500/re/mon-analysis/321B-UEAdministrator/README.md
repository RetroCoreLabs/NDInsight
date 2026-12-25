# MON 321B (octal) - UEADM (UEAdministrator)

Handle User Environment (administrator) - manual section 2.14, short name `UEADM`. A companion
to MON 320B UELogin (`UELOG`) and MON 317B ExecuteCommand (`UECOM`), all in the same
User-Environment code cluster.

**Status:** **byte-verified** (dispatch + worker body). The worker is real carved code in
`003-S3CP`. All addresses/values are **octal**.

> **CORRECTED 2026-07-13.** The previous version of this folder said the worker was
> `not-carved / name-only`, "zero-filled", with `GOTAB[321B]=112376B` vectoring to a diagnostic
> region `DIA6`. **All of that was an artefact of the wrong dispatch model.** MON calls are not
> dispatched through that `GOTAB` (it is `MFELL` for 224 of 256 calls); they go through
> **`MCTAB @ 005620B`**. `MCTAB[321B] = 065453B = UEADM`, and that worker IS carved - in
> `003-S3CP`, the same segment as its siblings `UECOM`/`UELOG`/`SETOL`. The old analysis read
> `065453B` in `SINTRAN-DATA_commoncode` (zeros there - wrong overlay) and wrongly concluded
> "absent". See [`../317B-ExecuteCommand/README.md`](../317B-ExecuteCommand/README.md) and
> `SINTRAN/CARVING-HANDOFF.md` section 3a.

- **Full disassembly:** [`321B-UEAdministrator.ASM`](321B-UEAdministrator.ASM).
- **Emulator model:** [`321B-UEAdministrator.pseudo.c`](321B-UEAdministrator.pseudo.c).

---

## Dispatch path

```mermaid
flowchart LR
    A["User program<br/>MON 321B"] --> B["ENT14 level-14<br/>026-S3IMPIT :072167B"]
    B --> C["GOTAB[321B] = MFELL<br/>:071554B"]
    C --> D["MFELL level switch<br/>:072114B -> CALLP 032201B"]
    D --> E["MCTAB[321B] = UEADM<br/>044-S3IDPIT :006141B = 065453B"]
    E --> F["UEADM worker<br/>003-S3CP :065453B"]
    class A blue
    class B,C,D,E teal
    class F green
    classDef blue fill:#E3F2FD,stroke:#0D47A1,color:#0D47A1
    classDef teal fill:#E0F7FA,stroke:#00838F,color:#00838F
    classDef green fill:#E8F5E9,stroke:#2E7D32,color:#2E7D32
```

---

## Code location (dispatch path)

Byte offset = `(addr - loadbase)` in octal words x 2 (decimal). Offsets reproduced with `dd`.

| Role | Segment | Addr (octal) | Byte offset | Symbol | Verdict |
|------|---------|--------------|-------------|--------|---------|
| MCTAB[321B] slot | [044-S3IDPIT.asm](../../segments-ref/044-S3IDPIT/044-S3IDPIT.asm) | `006141B` = `065453B` | 2242 | -> `UEADM` | **VERIFIED** |
| UEADM worker body | [003-S3CP.asm](../../segments-ref/003-S3CP/003-S3CP.asm) | `065453B-065642B` | 30294 | `UEADM` | **VERIFIED** |

**Verify by hand** (from `tools/sintran-segment-carver/versions/L-VSX-500/segments/`):
```
dd if=044-S3IDPIT.bin bs=1 skip=2242  count=2 | od -An -tx1   ->  6b 2b   (= 065453B = UEADM)
dd if=003-S3CP.bin    bs=1 skip=30294 count=2 | od -An -tx1   ->  cc 5f   (= 146137B, UEADM entry)
```

---

## Instruction walkthrough

Full listing: [`321B-UEAdministrator.ASM`](321B-UEAdministrator.ASM).

**Prologue (`065453B-065460B`).** Saves the parameter/frame base (`X := B`, stored at `,B -166`)
and the return link (`L`, stored at `,B -167`).

**Sub-function decode (`065461B-065474B`).** Loads a selector from `param[12]` (`LDA ,X 12`) and
range-checks it against `[1..8]` (`SAT 1 / SKP IF DA GRE ST` ... `SAT 10 / SKP IF DT LST SA`).
Out of range -> stores error code `124B` into `param[12]` and takes the error/return path.

**User-table access (`065475B-065534B`).** Stages the in-range operands, calls a helper via
`JPL I 111` (pointer `@065620B`), then computes an index (`MPY 74 / ADD I 74`) and does a
**physical** read of a user-table entry (`LDT I 73 / LDATX`).

**Bit-field extraction (`065515B-065524B`).** Pulls two fields out of `param[17]`
(`SHA ZIN SHR 7 / AND 103` and `SHA ZIN SHR 13 / AND 77`) into frame slots.

**Selector jump table (`065600B-065612B`).** `RADD SA DP` computes `P := P + selector`, i.e. a
computed dispatch into a small vector of `JMP`/`JMP I` per sub-function, using the pointer table
at `065615B-065640B`. The common tail reloads the saved registers at `065641B` and returns.

The exact semantics of each of the 8 sub-functions are **inferred** from structure; only the
control flow and the physical user-table read are byte-proven.

---

## Parameter / register contract

| Reg / field | Dir | Meaning | Verdict |
|-------------|-----|---------|---------|
| `B` / param base | in | frame/parameter block base (saved `X := B`, `STX ,B -166`) | VERIFIED (bytes) |
| `param[12]` | in/out | sub-function selector, range-checked `[1..8]`; on error set to `124B` | VERIFIED (bytes) |
| `param[17]` | in | packed bit-fields extracted at `065515B-065524B` | VERIFIED (bytes); field meaning inferred |
| `param[10]`,`param[32]`,`param[44]` | in | staged operands for the selected sub-function | VERIFIED (bytes); meaning inferred |
| return | out | via saved link `,B -167`; common tail at `065641B` | VERIFIED (bytes) |
| caller class | in | system programs (manual: administer per-user User Environment) | inferred (manual) |

---

## Pseudo-code (for an emulator)

See **[`321B-UEAdministrator.pseudo.c`](321B-UEAdministrator.pseudo.c)** - the prologue, the
selector range-check, the physical user-table read and the computed jump table are byte-verified;
the per-sub-function semantics are inferred.

---

## Functions 1 and 2, read 2026-12-01 (nd-lang probe MONQH)

Read with `nd100-dis -a -o -b 030000` on the byte-swapped `003-S3CP.bin`; names from
SYMBOL-1-LIST L07. **Corrects two lines above:**

- `,X 10` / `,X 11` / `,X 12` are the caller's saved **X**, **T** and **A** (`ZXREG=10`,
  `ZTREG=11`, `ZAREG=12`), not anonymous "param" words. The function is the caller's A.
- The error code is **201B ILLEGAL FUNCTION CODE**, not 124B: `065470B LDA 124` is P-relative and
  loads the word at `065614B`, which is `000201B`. [V, bytes]

| Step | Addr | What it does | Status |
|---|---|---|---|
| user | `065550B-065561B` | saved T: 0 is made 1; 1 goes straight to the function; other values go through `LOGPH 010376B` | [V] bytes |
| function 1 | arm `065603B` -> `066455B` | T 1: `CPYTU 006512B` copies 30B words of `UEDAT 145463B` to the caller's X | [V] bytes + lane 2 |
| function 2 | `066332B` | T 1: 30B words from the caller's X into `UEDAT` (after a TAD check, `BSCPC`) | [V] bytes + lane 2 |
| other user | `066470B-066544B` | `GET1L 015013B` word by word, `UESCR 145513B`; not read further | [OPEN] |

`UEMAX=27` matches the loop bound and the 30B-word copy. Words 4 and 5 are the completion code
by the NPL names `CBC01`/`CBC02` (`RP-P2-TAD.NPL`, `BSCPC`; another revision) [I].

Measured on SINTRAN III VSX/500 L (nd100x, lane 2), probe `tools/image/nd100-probes/MONQH.MAC`
in nd-lang: functions 1 and 2 skip and leave A D T X as they were; exactly 30B words move; all 0
after boot and log in; a write is read back by the next program; the end of a program leaves
them; T 1 reads the same as T 0. After BRF-LINKER-C01 had run, words 4 and 5 were 75B 0 (with
FMAC-1408D before it, 75B 7770B).

## Honest caveats

**What is byte-proven:** `MCTAB[321B] = 065453B = UEADM`; the `UEADM` entry bytes at `065453B` in
`003-S3CP` match the disassembly; the routine is a real ~100-word handler that decodes an 8-way
sub-function selector from `param[12]`, reads a per-user table by physical address (`LDATX`), and
dispatches through a computed jump table.

**What is NOT proven:** the meaning of each of the 8 sub-functions, the exact layout of the user
table it reads, and the manual's claim that `321B` is "no longer supported" (section 2.16) - the
carved bytes show a live, complete handler, which does not obviously match a retired call. That
tension is noted, not resolved.

Method: [../../../../../EXTRACTING-RESIDENT-CODE.md](../../../../../EXTRACTING-RESIDENT-CODE.md) ·
master map: [../../MON-CALL-INDEX.md](../../MON-CALL-INDEX.md).

## Function 7 (065747, read 2026-12-25)

- [V] The dispatch at 065601 (`RADD SA DP` on the function number) sends function 7 to 065611, `JMP 136`, which is **065747**.
- [V] 065747: the user selector B-172 must be 1, the own terminal (from step "user" above). Anything else goes to 066111, not read.
- [V] It builds an answer list (pointer B-171):
  1. **Word 0** is B-74, the last error code. ERLIS in S3ERRP writes B-74 too, see 65B.
  2. **Word 1** is a kind, taken from a flag word through the pointer at 066103 (`LDA I 122`), checking bit 10, then 7, then 9, then 8. These give kind 7, 4, 6 or 5, and the bit is cleared. With none set: kind 0 if B-74 = 0. Otherwise, if the word through `LDA I 66` is 1, seven more words from a table go out (066042-066061). Otherwise the kind is 2 or 3, by the sign of B-74 AND the mask at 066105.
  3. **Then B-73.**
- [V] It copies the list to the caller (the routine through the pointer at 066107, X = the caller's X, T = the length). It then clears B-74, B-73 and the word through the pointer at 066072, and bits 10, 9, 8 and 7 of the flag word (066070-066100).
- [V] **No test for a network terminal (MTAD) is in 065747-066100.** The common prelude for functions other than 10B jumps to 066552 (065513-065514), and that was not read. Whether it treats an MTAD line differently is [OPEN].

### Correction: 066552 is function 10B, and the real common part (2026-12-25)

- [V] **Correction:** at 065513 `SKP IF DA UEQ ST` skips the `JMP I` (to 066552) when the function is **not** 10B. So 066552 is the body of **function 10B** only, not a prelude for every function. Function 10B:
  - copies 45B words of the caller's registers;
  - gives A = 25B when the saved T is not 0 or 1, and 174B when B-103 = 2;
  - closes the caller's input file (word 26B of the B-146 block) and its output file (word 12B, then word 23B) with MON 43;
  - closes each pair in the list at B-52 with MON 43;
  - then takes the skip return.
  
  It does not test for a network terminal.
- [V] **The part every other function runs** (065515-065545):
  1. B-173 := word 17B of the caller's frame, bits 7-12 (`SHR 7`, AND the mask at 065623); B-172 := the same word shifted right 13 (AND 77B).
  2. B-177 := B-200, which is word 44B of the caller's frame.
  3. It reads word 3 of entry B-200 of a table (entry size and base through 065625-065626) with LDATX. If that word = **200B** and B-173 is not B-172, bit 15 of B-177 is set.
  4. After that comes the user-selector step and the function dispatch.
- [OPEN] What the table, word 44B and the 200B value are. That this is a terminal-kind test (MTAD or not) is NOT VALIDATED; nothing in 321B reads the MTAD bit that 263B gets from CHMTA. Function 7 itself reads none of B-177.

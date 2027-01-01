# MON 60B from both ends: the ND-500 Monitor that calls it, and the worker N500M that answers

Two separate readings of MON 60B put side by side:

- **The worker** (this folder, `60B-N500M/`): the SINTRAN resident handler `N500M @ 030416B`
  (5PIT), the `5IFUNC` dispatch table, every handler body, the `5NOPAR` common path, and the error
  handlers. Read in the L07 bytes and the NPL worker source `5P-P2-MON60.NPL`.
- **The caller**: the ND-500 Monitor J04 program
  (`nd-500-mon-j04.prog`, runs on the ND-100), 159 call sites -> 123 thunks -> 1 gateway -> 1 MON 60,
  101 subfunctions. Read in the disassembled program. That disassembly is not in this repository.

**Both used `5P-P2-MON60.NPL` for the code->handler map, and they agree exactly.** The two halves fit together: caller = "command -> code ->
thunk -> MON 60"; worker = "code -> handler -> common path -> ND-500 system monitor".

---

## 1. The complete MON 60B path (both halves joined)

```
N500: <operator command>                                    [caller]
  -> handler routine sets X := b.-176 (param block), fills params
  -> JPL I <disp> -> bank1[P+disp] = thunk addr
  -> thunk (3 words):  SAA <subfn> ; JMP I 1 ; .word 146244  (loads subfunction code into A)
  -> gateway 146244: build param block; MON 60 at 146256
       (on error ECSLOAD=002032B -> auto-load control store + retry)
  ------------------------------------------- MON 60 -------------------------------------------
  -> ENT14 -> GOTAB[60B]=MFELL -> CALLP -> MCTAB[60B]=N500M=030416B   [worker, byte-verified]
  -> N500M dispatcher: range-check 177B ; A := 5IFUNC[code] ; A =: P
  -> 5IFUNC handler (param marshalling, or 5NOPAR)
  -> 5NOPAR common path: package moncall info onto ND-500 data segment
  -> FPT2ENTRY = ENTER ND-500 SYSTEM MONITOR   [../../ND500-SYSTEM-MONITOR/README.md]
```

The join point is exact: the caller's `SAA <subfn>` code is the same code that indexes the worker's
`5IFUNC` table.

---

## 2. Facts found from both sides

| Fact | Caller (bytes) | Worker (bytes + NPL) |
|------|---------------------|--------------------------|
| `5IFUNC` code->handler map | table from `5P-P2-MON60.NPL` | table from same NPL - **identical** |
| `117B` ABORT + `122B` LOGOUT share one routine | caller routine `110333B` (sites `110346`/`110355`) | one shared worker body `IPRABORT`/`ILOGOFF` -> `60B-117B-IPRABORT/` |
| `024B`/`157B` both WRITE CONTROL STORE | duplicate handler `IWCNT` | NPL "equal for func=157"; `60B-024B-IWCNTS/` |
| `034B`->`035B` = STOP-ND-500 (micro-stop -> master-clear) | caller routine `122507B` | both `5NOPAR` (MSTOP/MSTCL) |
| worker overlay = 5PIT | (n/a) | `050-S3I5PIT`, confirmed via release-doc PIT map |
| priority codes `037/007/054/041/103/133` | PROVEN call sites | matching `5IFUNC` handlers |

---

## 3. What each side adds

### 3.1 The codes above 142B

The worker gives the handler of each (bodies and pseudo-C are in `60B-N500M/`):
`143B IMO5RT`, `144B ICHACPU`, `145B ISSTDOM`, `150B ILI5TQU`, `154B IDBUGSW`, `157B IWCNT`,
`160B IN5SEGLOAD`, `161B INDFSYDOM`, `173B ICPUSTAT`.

### 3.2 What the `5NOPAR` codes do

About 70 codes go to `5NOPAR` (no preparation of parameters). The purpose of many of them is in the
`FUNCTION=` comments of the NPL source:

| code | purpose (NPL FUNCTION= comment) |
|------|------|
| `002/003` | logical program / data memory READ |
| `023` | READ CONTROL STORE (equal for func=157) |
| `026/030` | data / program memory examine (4 bytes) |
| `032` | physical data memory read (ABSMR) |
| `041` | **READ ND-500 INTERFACE STATUS** (STATUS command) |
| `051` | READ INTERFACE (COMMUNICATION), IODATUT REGISTER |
| `057` | READ MICRO PROGRAM VERSION |
| `060` | LIST MEMORY CONFIGURATION |
| `070/072` | read process / phys-segment table entry from the sys.mon |
| `073` | READ FROM A PHYSICAL SEGMENT |
| `105` | SET PRIORITY |
| `116` | LOG OFF OWN PROCESS |
| `121` | READ FROM SWAPPER'S DATA MEMORY (logical addrs) |
| `141` | SET BLOCK SIZE OF A FILE |
| `142` | REDEFINE DEFAULT INFANT FILE (DEFINF) |
| `156` | READ SYSTEM INFO |
| `166` | DUMP-TRACE-MEMORY |
| `170` | READ ND-500 CPU-TYPE AND MIC.VERSION |
| `172` | READ HW SCRATCH REGISTER FILE |

These are still `5NOPAR` in the worker; the work happens in the ND-500 system
monitor reached via `FPT2ENTRY`.

### 3.3 Any MON 60 can load the control store

The gateway (`146244`) on error `ECSLOAD` (`002032B` @ `146304`) or
`004017B` (@ `146305`) **loads the control store and tries again - so ANY MON 60 can trigger a
control-store load if the ND-500 microcode is not resident.** Even `VERSION` can end up in "Loading Control
Store". See `../../ND500-SYSTEM-MONITOR/ND500-CONTROL-STORE-GATE.md`.

---

## 4. Names and special cases

1. **`130B` = START STANDARD DOMAIN (`ISFSYDOM`), NOT "PLACE-DOMAIN".** The NPL purpose
   is START STANDARD DOMAIN (family `127B` define / `130B` start / `131B` delete). The short
   name `PLADOM` and the operator keyword PLACE-DOMAIN have been put on this code, but that the keyword reaches it
   was not confirmed - PLACE-DOMAIN likely brackets
   `055B` START-PLACE + `006B` LOAD-ONE-SEGMENT + `056B` END-PLACE instead.
2. **`147B`**: `5IFUNC[147]=ILLFUNC`, yet a `FUNCTION=147` comment ("ESCAPE TYPED WHILE RUNNING STD
   DOMAIN") exists - reached by a path OTHER than the `5IFUNC` index. Not resolved.
   (`60B-ERRORS/` marks 146/147 as ILLFUNC.)
3. **`ISTOHIAT` vs `ISTOHIST` (064B)**: the NPL `5IFUNC` array spells it `ISTOHIAT` (line 1326); the
   handler label is `ISTOHIST` (line 1464). Same routine, a typing error in the NPL.
4. **`5NOPAR` is not a no-op**: it is the common forward path to the ND-500
   system monitor. A code can be fully functional and still be `5NOPAR` (e.g. `041` READ STATUS).

---

## 5. What is not known

- Where the `5IFUNC` table lies in the L07 images (it is in bank 2), so the handler bodies are read from the NPL source, not from L07 bytes.
- 22 thunks in the caller that are reached through the frame at run time, and which operator command reaches
  `130B`.

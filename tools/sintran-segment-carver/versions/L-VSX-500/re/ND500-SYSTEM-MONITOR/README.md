# The ND-500 system monitor in SINTRAN L07 (segment S3SM5)

This is the code the MON 60B / N500M worker hands off to via the `5NOPAR` common path
(`FPT2ENTRY`). It is the ND-100-resident **ND-500 system monitor**: it takes the packaged monitor call,
builds the 5MPM message, and drives the ND-500. This folder holds its entry and load base, dispatch table, IOX
driver and register map, control-store gate, 5MPM message and activation, level-12 return path, and the ~60 FUNCS
operation bodies. The worker side is [`../mon-analysis/60B-N500M/`](../mon-analysis/60B-N500M/README.md).

## Location + entry chain (byte-verified)
- Segment **`030-S3SM5`** ("ND-500 System Monitor"), load base **`040000B`** (16384 dec), 48 pages
  (`040000B`-`177777B`). Bytes: `../../segments/030-S3SM5.bin`.
- `MON 60B N500M 5NOPAR` -> **`FPT2ENTRY = FP2ENT = FPT2E = 040003B`** (a `125001 JMP I 1` trampoline)
  -> **`5FP2E = 142231B`** (the system-monitor entry body).
- The `FPT2` name = "enter page-table-2 (PIT2)" context - the system monitor runs in PT2 per the
  architecture doc (`SINTRAN\ND500\MON\...` / `60B_N500M_Functions.md`).

## Why this is the right segment for these addresses

1. `030-S3SM5`'s own symbol file is **N500-SYMBOLS**, and it **contains both** `FP2ENT=040003B` and
   `5FP2E=142231B` (self-consistent - the meta symbol_file matches the actual symbols here).
2. The code at `142231B` is **coherent** (frame build + `SAT 15/16` function dispatch via `JPL I`).
3. The known 5xx level-12 handlers sit in the same `142xxx` region (`A5XMS=142253B`, `SWMC=142153B`,
   `5MTRA=143445B`, ...) - so this region is genuinely the ND-500 system monitor + its handlers.
4. Release-doc PIT layout maps "ND-500 system monitor" at 5PIT page 20 = `40000B` (the S3SM5 base).

See [`ND500-SYSMON-ENTRY.ASM`](ND500-SYSMON-ENTRY.ASM) for the trampoline + entry disassembly.

## THE FUNCS dispatch table (the ND-500 operations) - see [`FUNCS-dispatch-table.md`](FUNCS-dispatch-table.md)
`FUNCS = 142031B` (128 entries, indexed by subfunction code) is the server-side twin of the worker's
`5IFUNC`: `5IFUNC[N]` marshals params, **`FUNCS[N]` performs the ND-500 operation**. Every entry lands
on a named N500-SYMBOLS routine (`REGRE`, `PMWRI`, `CSLOA`, `RSTAT`, ...). This maps the ENTIRE MON 60B
path end to end with named routines at every hop. Byte-verified from `030-S3SM5.bin`.

## Entry body structure (5FP2E @ 142231B - from bytes)
Loads a set of fields into its frame (`LDA 111; STA ,B -57; ...`), reads the moncall descriptor
(indexed loads `LDX ,X 22; LDA ,X 7`), computes an index (`AND 65; ADD 65`), then dispatches on a
function selector via `SAT 15 / SAT 16 / SAT -3` compares and `JPL I` calls. This is the system
monitor's own function dispatch on the moncall that N500M packaged onto the ND-500 data segment.

## THE 3022 IOX BUS INTERFACE - see [`ND500-3022-IOX-INTERFACE.md`](ND500-3022-IOX-INTERFACE.md)
The low-level ND-100 <-> ND-500 hardware access lives at `051023B`-`052070B` in this segment: routines
`WADR`/`WRDAT`/`RDATL`/`REDAT`/`WRTAG`/`GETMA` that hit the **3022 interface device via `IOXT`**
(`LDX ,B -56; LDT ,X -3; AAT <off>; IOXT`). So the IOX is done in resident SINTRAN,
not in the calling program. `RSTAT`'s status read is `IOXT dev+2`, the word the control-store gate tests. The
register-offset map is VERIFIED; for what each register means see
`SINTRAN\ND500\ND500-BUS-INTERFACE-REFERENCE.md`.

## The documents in this folder

Byte-verified against `030-S3SM5` unless noted:
- [`FUNCS-dispatch-table.md`](FUNCS-dispatch-table.md) - the 128-entry ND-500 operation table (twin of `5IFUNC`).
- [`ND500-3022-IOX-INTERFACE.md`](ND500-3022-IOX-INTERFACE.md) - the 3022 IOX driver + register map, checked against the hardware manual.
- [`ND500-CONTROL-STORE-GATE.md`](ND500-CONTROL-STORE-GATE.md) - RSTA5 bit 9 5CLOST: how SINTRAN sees that the control store is loaded.
- [`ND500-5MPM-MESSAGE-AND-ACTIVATION.md`](ND500-5MPM-MESSAGE-AND-ACTIVATION.md) - how the monitor writes
  `MCNO`/`STOPR`/`NUMPA`/params into the message block and signals the ND-500 (ACT50 activation).
- [`ND500-SYSMON-ENTRY.ASM`](ND500-SYSMON-ENTRY.ASM), [`ND500-3022-IOX-DRIVER.ASM`](ND500-3022-IOX-DRIVER.ASM) - disassemblies; the first has `5FP2E`'s dispatch targets.
- [`FUNCS-BODIES/`](FUNCS-BODIES/README.md) - ~60 FUNCS operation routine bodies (incl. the symbol-pinned `A5XMS` region), grouped into
  7 annotated `.ASM` files (register/memory, control-store/micro, segload primitives, file/process,
  memconfig/reserve, name-segment/process, domain/trace/CPU).
- [`ND500-LEVEL12-RETURN-PATH.ASM`](ND500-LEVEL12-RETURN-PATH.ASM) - the ISR chain
  `5STDR=135010 -> CHN5S=135205 -> DECOM=135361 -> MCHAN=137206`, in **`026-S3IMPIT`** (the RESIDENT
  interrupt PIT, base `32000B` - NOT `030-S3SM5`; overlay verified by code coherence). `DECOM` reads
  the message via `LDATX` and dispatches on the MICFU code (`SAT 24`=`3MONC` monitor-call,
  `SAT 25`=`3TRAC` trace) - byte-verified.
- [`STANDARD-DOMAIN-127B-131B.md`](STANDARD-DOMAIN-127B-131B.md) - the ND-100 side of MON 60B functions 127B and 131B (from the NPL source).

## The interface in both directions

1. command path: caller thunk -> gateway -> MON 60 -> N500M `5IFUNC` (param prep) -> `5NOPAR` ->
   `FPT2ENTRY` -> `5FP2E` -> `FUNCS[code]` -> ND-500 operation;
2. hardware: the 3022 IOX register map;
3. the control-store gate (`RSTA5` bit 9 `5CLOST`);
4. activation: mailbox message + `ACT50` (MAR + CONTROL);
5. answer path: level-12 ISR `5STDR -> CHN5S -> DECOM -> MCHAN`, dispatch on MICFU.

Not listed here: the full per-instruction bodies of the ISR chain.

A straight-line disassembly of all of `030-S3SM5` gives ~53% opcode 0 and no clear routines. Start from the symbol
entry points (`5FP2E` and the N500-SYMBOLS addresses); from there the code is coherent.
(`5FP2E` and the N500-SYMBOLS addresses) gives coherent code, as shown.

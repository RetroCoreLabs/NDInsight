# The 3022 interface as the code of SINTRAN L07 uses it

What the code of the ND-500 system monitor and of the level-12 driver shows about the 3022/5015 interface: which registers are used and where, the meaning of status bit 9, the activation, the message, the answer, and how the address in MAR maps to ND-100 memory. It completes and confirms
[ND500-BUS-INTERFACE-REFERENCE.md](ND500-BUS-INTERFACE-REFERENCE.md); "section N" below means a section of that page.

Numbers are octal unless `0x` or said otherwise. `[V]` = read in the code or the NPL source, `[I]` = inferred, `[?]` = not known.

**Where it comes from.** Two segments of SINTRAN L07: `030-S3SM5`, the ND-500 system monitor (load address 040000B), and `026-S3IMPIT`, the resident interrupt code (load address 032000B).

| Page | What |
|---|---|
| [ND500-3022-IOX-INTERFACE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-3022-IOX-INTERFACE.md), [ND500-3022-IOX-DRIVER.ASM](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-3022-IOX-DRIVER.ASM) | the register accesses in `030-S3SM5` |
| [ND500-CONTROL-STORE-GATE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-CONTROL-STORE-GATE.md) | status bit 9 and `ECSLOAD` |
| [ND500-5MPM-MESSAGE-AND-ACTIVATION.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-5MPM-MESSAGE-AND-ACTIVATION.md) | message and activation |
| [ND500-LEVEL12-RETURN-PATH.ASM](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/ND500-LEVEL12-RETURN-PATH.ASM) | the interrupt code |
| [FUNCS-dispatch-table.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/FUNCS-dispatch-table.md) | the functions of MON 60B |
| [FUNCS-memconfig-reserve.ASM](../../tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/FUNCS-BODIES/FUNCS-memconfig-reserve.ASM) | memory configuration |
| [nd-500-mon-j04.prog.md](nd-500-mon/nd-500-mon-j04.prog.md), [SUBFUNCTION-TABLE.md](nd-500-mon/mon60-callers/SUBFUNCTION-TABLE.md) | the monitor program that calls MON 60B |
| [swapper-k01-deep-analysis.md](swapper/swapper-k01-deep-analysis.md) | the swapper |
| [MP-P2-N500.md](MP-P2-N500.md), [XC-P2-N500.md](XC-P2-N500.md) | the NPL source |

---

## 1. Registers (section 3) `[V]`

**How they are reached.** The system monitor does `LDX ,B -56` (descriptor of the interface), `LDT ,X -3` (device number), `AAT <offset>`, `IOXT`. The level-12 driver takes the same device number from its datafield (`HDEV`, displacement 177775).

**The register offsets** in the table of section 3.2 agree with the `AAT` before each `IOXT`: +0/1 RMAR5/LMAR5, +2 RSTA5, +5 LCON5, +6 MCLR5, +10 RTAG5/RUPP5, +11 LTAG5, +13 LLOW5/WDAT, +14 SLOC5, +15 CLKD5, +16 UNLC5, +17 RETG5.

**The four modes.** `REDAT` (051052) writes TAG (+11) and the clock (+15) and then reads a data word at +6. This is the test mode of section 3.2, where offset 6 is the DATA register.

**The system monitor uses four registers that the driver never touches:**

| Register | Where in `030-S3SM5` |
|---|---|
| MCLR5 (+6) | 051103-051105: `LDT ,X -3; AAT 6; IOXT` in `REDAT`; also `5MCLE`, function 035 |
| LTAG5 (+11) | 051121-051124 in `WRTAG`; 051060-051063 in `REDAT` |
| LLOW5 / WDAT (+13) | 051036-051040 in `WRDAT` |
| CLKD5 (+15) | 051070-051072 in `REDAT` |

They serve the functions that look into the ND-500: `REGRE`, `REGWR`, `PMREA`, `PMWRI`, `AMEMR`, `AMEMW`, `CSLOA`, `CSREA`. The bodies are `WADR`, `WRDAT`, `RDATL`, `REDAT` and `WRTAG`. `WRTAG` writes a real hardware register and not a message code.

**CONTROL.** `REDAT` writes 44 (activate, and TAG decoding off), then 50, then 40.

## 2. Status bit 9: is the microcode loaded? (section 4.2) `[V]`

Bit 9 (`5CLOST`, 001000) is **set** when the micro clock is stopped, which is so when no control store is loaded. MON 60B then returns `ECSLOAD` (2032B), and the ND-500 monitor loads the control store. Bit 5 (`5ILOCK`, 000040) is the lock. `XC-P2-N500` line 219 and `MP-P2-N500` lines 436 and 2495.

The control store is loaded by `CSLOA`, function 037 at 153441B in `030-S3SM5`, which is resident SINTRAN code. Beside it are `CSREA` 023, `CSWRI` 024, `MPSTA` 025, `MPSTO` 034 and `5MCLE` 035. How the loader works: [CARVE-S3SM5-CSLOAD-VERIFY-LOOP-2026-07-21.md](CARVE-S3SM5-CSLOAD-VERIFY-LOOP-2026-07-21.md).

## 3. Activation and message (sections 5 and 6) `[V]`

- `ACT50`: `5MBBANK` -> LMAR5 (high half), address of the message -> LMAR5 (low half), 5 -> LCON5. Before that: read RSTA5, give up when 5CLOST is set, terminate first when 5ILOCK is set.
- The header of the message: -1 `5MSFL`, 0/1 `LINK`, 2 `N5STA`, 3 `SENDE`, 4 `X5CPU`, 5 `X5ACT`, 6 `MICFU`, 7 `N500A`, 11 `N100A` / `STOPR` / `ACPRO`, 13 `NRBYT` or `MCNO`, 37 `SMCNO` (saved monitor call number). Word 13 is the byte count in one direction and the monitor call number in the other.
- SINTRAN reads and writes the message with `LDATX`, `STATX`, `LDDTX`, `STDTX`, with T = `5MBBANK`.

**The address in MAR** is an ND-100 word address: bank in the high half, word in the low half. `ACT50` gives the microcode the same pair (`5MBBANK`, address) with which SINTRAN itself reaches the message by `LDATX` (`MP-P2-N500.md:817-819`, [ND500-MONITOR-CALL-PARAMETER-PASSING.md](ND500-MONITOR-CALL-PARAMETER-PASSING.md)),
so both mean the same word. `5MBBANK` is computed once: `5FPMAILBOX=:D:=0; AD SH 12; A=:5MBBANK` (`RP-P2-N500.NPL:737`).

**Example of a memory configuration**, from `MEM-CONF` of the ND-500 monitor (*emulator*): ND-500 address 0 at ND-100 page 004100B = word `0x210000` (in the "ND-100 WORD" column `00010200000B`) = byte `0x420000`; the register block at page 004212B; the physical segment table at 004252B.

## 4. The interrupt and the answer (section 7) `[V]`

In `026-S3IMPIT`: `5STDRIV` 135010 -> `CHN5STATUS` 135205 -> `DECOMESS` 135361 -> `MCHANDLE` 137206.

- `5STDRIV` follows the queue from `MAILINK` (135047-135071): `LDX ,B 22`, end test `SAT -1`, next by `LDDTX`, back to 135050. The link is a double word in words 0 and 1. The first message, `DUMMESS`, is always skipped.
- `CHN5STATUS` tests `N5STA` for 3, answer (135213), and 4, error answer (135241).
- `DECOMESS` tests `MICFU` for 24 (`3MONCO`) and 25 (`3TRACO`).

`[?]` How a free message block is chosen, and how the buffers of each process (`MESSBUFF`) belong to the queue. The setting up is in `XMSINIT` (`RP-P2-N500.NPL:725-859`).

## 5. MON 60B (section 11) `[V]`

- **Skip return is success, direct return is an error.** In the monitor program the call is at 146256; 146257 is the error way, where A is compared with `ECSLOAD`, and 146260 the good way. On the SINTRAN side `5OKRET` (`5P-P2-MON60.NPL` @035744) does `MIN ZPREG`.
- The monitor tries again for two statuses: `ECSLOAD` = 2032B = `0x041A` (constant at 146304), and 004017B = `0x080F` (constant at 146305). `[?]` What the second one is. It is not `PFECSLOAD`, which is 2063B = `0x0433`, and no status of MON 60B has this value.
- `DEFMC`, function 040 at 155742B, sets the memory configuration. It reads the parameters at `,X 60` and `,X 10`.

## 6. The swapper (section 12) `[V]`

Process 0 on the ND-500. It is a client: it reads its message from ND-100 memory (`RIOM`, three places), branches in a table of its own with 29 entries, and asks SINTRAN for work with MON 377B (`N5SWAP`) and a function code as the first argument, mostly 2 with 7 parameters. A fatal error is `SWPFA` 2047B. The ND-100
functions that belong to it are 007, 054, 076 and 121 of MON 60B.

---

## 7. For an emulator of the 3022

In the order in which SINTRAN needs them:

| What | What the interface must do |
|---|---|
| CPU there? | reading `RSTA5` gives no IOX error; SINTRAN then marks the CPU as present, type `OLD500` = 1 |
| Ready | `RSTA5` with bits 9, 5, 2, 4, 6, 7, 8 and 10-14 all 0. Bit 0 may be set (interrupt enabled) `[I]` for the whole word |
| Memory | the ND-100 must have memory where the ND-500 memory lies; in the example above up to page 004252B (word `0x22A400`) |
| Control store | bit 9 clear after it is loaded; MCLR5 starts the microcode at address 0 |
| Test mode | MCLR5, LTAG5, DATA (+6, +7), DATAX (+13) and CLKD5, as in section 3.2 |
| MAR and DMA | MAR high half first. The microcode's reads and writes of ND-100 memory (TAG-OUT codes 6 and 7) go to the same physical word as `LDATX` with the same pair |
| Start | `LCON5 := 5`: lock (bit 5), read the message at MAR, do `MICFU` (word 6), write `N5STA` and `STOPR`. Let go of the lock, or answer `TERM5`, in a limited time |
| Interrupt | level 12, only when CONTROL bit 0 is set; ident 16 for thumbwheel 0 |

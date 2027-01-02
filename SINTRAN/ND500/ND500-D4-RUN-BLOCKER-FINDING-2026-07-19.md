# Starting the swapper and running a domain over the 3022 interface (SINTRAN III L07)

What happens on the bus interface 3022 and in the shared memory from `PLACE-DOMAIN` to the running swapper, and what an ND-500 must supply for it: the
message sequence, where SINTRAN puts the swapper, how its segments are mapped, its first `RIOM`, and what `RUN` tests.

**Where it comes from.** The ND-500 monitor J04 (`nd-500-mon-j04.prog.asm`, bank 2 in `nd-500-mon-j04-bank2.bin`), the system monitor `030-S3SM5`, NPL source, the listing
`swapper/swapper-k01-pseg.asm`, and runs of SINTRAN III L on the RetroCore emulator with a functional ND-500 CPU behind the 3022. The system disc of those runs had the control store of an ND-5800 (`CONTROL-STORE.DATA`, 262144 bytes = 16384 words of 128 bits;
`VERSION` prints micro program 11930). What was seen only in the runs is marked *emulator*. `[V]` = read in code, `[I]` = inferred.

---

## 1. `RUN` and "NO WELL DEFINED PROGRAM IN MEMORY"

ND-60.136 on this error: "A RUN, CONTINUE or GO command was specified before any PLACE, DEBUG-PLACE or RECOVER-DOMAIN command was executed." The monitor tests this itself. When the placing has not been completed, `RUN` prints the message and sends nothing to
the ND-500; the only traffic is then the version poll `3RMICV` (*emulator*).

In the monitor program `[V]`:

- The messages are in a table at bank 2 word `022500`, three words each (text address, 0, length). This one is number 14 (`016B`) at `022552`, text at `023445`, length `041B` = 33 characters.
- `RUN`, `GO` and `CONTINUE` all use MON 60B subfunction **`12B`** (`RUNN`, "start program"). Their command names are in bank 2 at `012473`, `012456` and `012466`, the thunk is at `146346`, the call at `030624`-`030636`, and its error exit at `030521`.
- The double word `042150`/`042151`, which `RUN` writes at `030622`/`030623`, is a shared work cell and not the "program is placed" mark. Which cell holds that mark, and the branch that tests it, are not known. The place to look is `030624`.
- The placing is a row of MON 60B calls in the handler at `043011`-`045462`: `130B` START-STANDARD-DOMAIN (thunk `146712`), `140B` SRESPL, `55B` SPLAC, `6B` PLACE for each segment (thunk `146335`), `56B` EPLAC. Any error leaves the routine; the program counts as placed only when all of them succeed.
- Before that the control store must be loaded (`ECSLOAD` `2032B`, constant at `146304`; text `$CONTROL STORE NOT SUCCESSFULLY LOADED`), the swapper started, and the ND-500 not set unavailable (`SET-ND-500-UNAVAILABLE`).

---

## 2. Which steps start the swapper

`> Loading Control Store` and `> Loading Swapper` are steps 0 and 3 of one routine, `500IN` at `075150`. Each has its own "done" bit (all done = `217B`), and bit 0 is tested before bit 3. The swapper step `LDSWA` (`143551`-`143621`) has no test of the CPU type; its only test is
`143564 BSKP ZRO 30 DA`, "swapper already loaded". The test for an ND-5000, `(CPUAVAILABLE & 7) == 3`, is used more than 20 times in this segment but not in these two steps.

| Operation | What it is |
|---|---|
| `LOAD-SWAPPER` | MON 60B `7B` -> `LDSWA`: `14B` writes, `12B`, then `21B` with the registers |
| `START-SWAPPER` | MON 60B `54B` `STSWP` -> `RUNSW` (`163621`) -> `MSWSTART` (`133661`): message with MICFU `3START` = **`23B`** |
| MICFU `22B` (`P0START`, `134500`) | puts a watchdog message in the queue. It does not start the swapper |
| start of a domain | also a message with MICFU `3START`; its registers, with P and the start address, are reached through `RTDLGADDR` |

On the ND-5000 microcode B30, MICFU `21B` is an illegal function (`MSG_ILLEG`). The driver is `5STDRIV` (`MP-P2-N500.NPL`, heading at `134607`).

**The sequence seen on the 3022** (classic ND-500, *emulator*), when every message is answered:

```
control store load  (ends with RETG5 := 0, which clears 5CLOST)
44 x 14B  write memory
     12B  clear cache
     21B  write registers
3 x  17B  deposit register (3DEPR)
2 x  23B  start
```

If the `17B` is answered with error status 4, SINTRAN repeats the whole sequence without end. It needs status `ANSWER` (3) and no data back; `16B` (examine register) is its twin. See [ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md) section 7c.

### 2.1 Micro clock and status bits

- After the load the driver reads the status (`RSTA5`, `MP-P2-N500.NPL` at `145571`) and goes on when `5CLOST` (bit 9, `0x0200`) and `5ILOCK` are clear and `MAILINK.X5CPU` is `MPACTIVE`.
- **Only `RETG5 := 0` starts the micro clock** (MON 60B `25B`, MICRO-START, `MPSTA` at `153006B`). No bit in `LCON5` does, and `LSTA5` cannot change `5CLOST`.
- `LCON5` bit 5 (`0x20`) is "disable TAG-IN decoding when locked" (`CC-P2-N500.NPL:215`), bit 2 (`0x04`) is activate and lock. `0x24` is written at every TAG strobe of a control-store load, so it must not clear `5CLOST`.

---

## 3. Where SINTRAN puts the swapper

*Emulator* for the addresses; the contents are the same bytes as `swapper/SWAPPER-K01.PSEG` and `SWAPPER-K01.DSEG`. Byte addresses in the shared memory:

| Address | What |
|---|---|
| `0x06F800` | **program segment**, 19 pages, 38161 bytes: `00 00 00 00 DC 08 02 42 54 CF 00 00 00 24 CE 1F / 44 1A 1A 45 4A 47 2E C4 08 01 28 18 CF 52 45 56 ...` |
| `0x024800` | **data segment**, 107 pages (`0x35800`). Found by its tables: `+0x2408C` at `0x04888C` = `00 00 00 08 00 00 00 0B 00 00 00 08`; `+0x26198` at `0x04A998` = `08 00 83 D8 08 00 83 F7 08 00 84 74` |
| `0x6E000` | data page table: `0049 004A 004B 004C ...`, page `0x49 << 11` = `0x24800` |
| `0x6E800` | program page table: `00DF 00E0 00E1 00E2 ...` to `00F1`, page `0xDF << 11` = `0x06F800` |
| `0x6F000` | a descriptor (`02 C0` at +3), not decoded |

The 44 messages `14B` go to `0x24800` and `0x5A000`-`0x6F7FF`. 40 of those pages are zero, and no `14B` message names the program segment: it comes by the normal disc transfer of `> Loading Swapper` (MON 131B). The swapper is ordinary ND-500 machine code; the control store holds only microcode.

---

## 4. Registers and segments at the start

- **Registers.** The `21B` message of the swapper has P = `0x04`, CAD = CED = 0 and word 18 (PS) = `0x48480003`, or `0x00034848` if the half words come in the other order, which is not settled here. The order of the block:
  `0=P 1=L 2=B 3=R 4..7=I1..I4 8..11=A1..A4 12..15=E1..E4 16=ST1 17=ST2 18=PS 19=TOS 20=LL 21=HL 22=THA 23=CED 24=CAD 25..28=mic1..4 29..36=OTE/CTE/MTE/TEMM`. There is no `PSTP` in it.
  More: [MICROCODE-ANSWER-21B-REGISTER-ORDER-2026-07-20.md](MICROCODE-ANSWER-21B-REGISTER-ORDER-2026-07-20.md).
- **The swapper is linked for segment 1** `[V]`. Its own operands show it:

  | Instruction | Operand |
  |---|---|
  | `1000000004: init $1000441124,$44,$17504` | `0x08024254`, bottom of the stack (`0x24254`-`0x26197`, 8004 bytes) |
  | `1000000122: call $1000100645` | `0x080081A5` |
  | `1000000026: comp2 $1000224030,...` | `0x08012818`, compared with the text `REV.` / `-K01`; if it is not the same, the swapper leaves with MON 0B |

  Program and data use the same segment number and are kept apart by the program and data capabilities. P = `0x04` is only the offset; how segment 1 gets to the CPU is not known from this message.
- **The swapper uses more than segment 1:** data segment 13 (`0x68000044`, at P = `0x08000753`) was seen too (*emulator*). The two page tables above do not cover it: all capabilities come from tables in memory (process control block and physical segment table). The whole set, as SINTRAN gives it on an ND-5000, is in
  [OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) section 4.
- **The microcode does not build those tables.** In B30, `PSTP` and `PUWP` are written only at CPU start, with constants (`014572`/`014573`, `017731`/`017732`); each process start changes only domain and segment. Who keeps the tables:
  [CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md](CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md).

**Table entries** (ND-05.009.4 section 4.3, figures 13 and 14): the low 30 bits are the page number, as the page tables above show. In an entry of the physical segment table bits 31-30 give the access method (0 direct, 1 single indexed, 2 double indexed); in the last index page bit 31 is write protection. An entry of 0 in the physical segment table means that nothing is mapped.

---

## 5. The first message of the swapper

The swapper asks for work with MON 377B. The call and SINTRAN's answer (*emulator*):

```
MON 377B argc=4 ret=0x08008255
  [0] @0x08012A28=0x00000001  [1] @0x080240B0=0x00000000
  [2] @0x080240B4=0x00000000  [3] @0x0802428C=0x00000000
  answer written back:  @0x080240B0 := 0x00000005   @0x080240B4 := 0x00210718
```

`0x00210718` is an ND-100 **word** address; times two it is `0x420E30`, the message buffer named in the link field of the 3022 message header. Both cells are zero in the file of the data segment: they are filled only by this answer. In the source, `5SWRT` (`RP-P2-N500.NPL:12-58`) makes the address:
`A:=SWMSG+"SWPINFO"=:D:=5MBBANK; AD=:DSWMSG`.

The swapper then fetches the message:

```
1000101356: h riom $1000440264,$1000440274,$1000440074+     ; cells 0x240B4, 0x240BC, 0x2403C
```

- operand 1, `0x240B4`: the cell holds the source address. It must be read as a 32-bit word: the ND-100 physical address has up to 24 bits;
- operand 2, `0x240BC`: the buffer itself. The **address** of the operand is the destination, not its contents. The swapper never stores in `0x240BC` but loads the message from it in the next instruction;
- operand 3: the number of half words, from a table of 32-bit words at `0x2403C` (`0o440074`), one for each of the 29 functions. Function 5 gives 70.

Whether the buffer that the address points at is private ND-100 memory or shared memory is not shown by any source found.

If the message has not been fetched, the swapper stops with its own fatal error 201B: see [OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) section 6.

---

## 6. The tables behind `RUN`, `LIST-ACTIVE-SEGMENTS` and `LIST-PROCESS-TABLE-ENTRY`

These are ND-100 tables of the system monitor in `030-S3SM5` (ND-100 code), not the tables of the swapper in ND-500 memory. Values from N500-SYMBOLS L07 `[V]`:

| Symbol | Value | | Symbol | Value |
|---|---|---|---|---|
| `S500S` process descriptors | `115542B` | | `SUSPSTAT` | 11 |
| `PSTAT` state word | offset 4 | | `SLICE` | bit 13 |
| `5RUNS` mask | 7 | | `XADPR` pointer to the descriptor | offset 144 |
| `5ACTIVE` can run | 1 | | `RTDLGADDR` pointer to the register block | offset 25 |
| `5INMCALL` | 2 | | `SWPFU` | offset 101 |
| `5INCOMM` | 4 | | `SWACTIVE` | 0 |

Routines: `SPLAC 164137`, `STPLA 164246`, `EPLAC` `164407`, `ENDPL` `164415`, `GPRTE 165771` (get a process entry by field `+40B`), `SSGTE 166110`, `FSEGT 166145`, `GSGTE 166352`. `ENDPL` tests bit 10 of segment field `-10B`. The fields of the segment table (routines `166006`-`167651B`) are not worked out.

**The swapper's own tables**, in ND-500 memory ([swapper/swapper-k01-handlers.md](swapper/swapper-k01-handlers.md)): A, the slot table at `0x08038000`, 144B words for each entry (`[0x128A4]` = number of valid slots); B in segment 4, 400B apart; C in segment 6, the page map; D in segment 5; and the 29 functions at data offset `0x26198`. Function 24 makes a segment
descriptor: slot `id*144B`, a copy of 144B words from `[0x437274]`. Pages are moved with `RPHS`, `PCTSB` and `DCTSB`, the disc is read with MON 377B.

---

## 7. What an ND-500 emulator must supply here

- Answers to `12B`, `14B`, `16B`, `17B`, `21B` and `23B`; all registers of the `21B` block applied at the start, and register reads (`20B`) from the running CPU.
- `5CLOST` cleared by `RETG5 := 0` only.
- Address translation through tables in memory: the swapper cannot run with a fixed set of mapped segments.
- `RIOM` with a source address of more than 16 bits and with the effective address of operand 2 as destination.
- The right access type and address in the trap record: SINTRAN prints them as they are given.
- Version and CPU parameter taken from the loaded control store.

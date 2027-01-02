# The memory management of the ND-5000 when a process starts

What the microcode and the swapper do, and do not do, with the memory management unit (MMU) when the swapper or another process is started: where the registers come from, what PSTP and PS hold, whether address translation is on, and who makes the tables.

**Where it comes from.** The B30 microcode (ND-5800), listing `microcode/MICRO-5800-B30.md` in the repository nd5000uc, and the program segment of `SWAPPER-K01`. Microword addresses are octal. In detail:

- [MICROCODE-ANSWER-C1-PCB-PST-BUILDER-2026-07-20.md](MICROCODE-ANSWER-C1-PCB-PST-BUILDER-2026-07-20.md) - who makes the tables
- [MICROCODE-ANSWER-PSTP-AND-SEGMENT-2026-07-20.md](MICROCODE-ANSWER-PSTP-AND-SEGMENT-2026-07-20.md) - PSTP and the segment
- [MICROCODE-ANSWER-21B-REGISTER-ORDER-2026-07-20.md](MICROCODE-ANSWER-21B-REGISTER-ORDER-2026-07-20.md) - the register block
- [MICROCODE-ANSWER-MMU-WALK-AND-ENABLE-2026-07-20.md](MICROCODE-ANSWER-MMU-WALK-AND-ENABLE-2026-07-20.md) - the walk, and translation on or off
- [CARVE-SWAPPER-ENTRY-STARTUP-2026-07-20.md](CARVE-SWAPPER-ENTRY-STARTUP-2026-07-20.md) - the first instructions of the swapper

---

## 1. What is known

### 1.1 Registers do not come in a message

On B30 the functions 16B, 17B, 20B and 21B (examine and deposit one register, read and write the register block) all go to `MSG_ILLEG` (listing lines 6832-6835). The microcode never reads a register block and never puts two ND-100 words together to a 32-bit register. The order of the two halves is therefore no question on
this machine; on a classic ND-500 it is, because there 21B is carried out.

### 1.2 They come from a context block

`MSG_23` and `MSG_25` (lines 6837, 6839) go to `MSG_START` -> `NEWCNTXT` (014660) -> `CNTXTLOAD` (014742). This reads a block that is already in memory and loads P, L, X, A, E, PS, DOM and ADOM. `MSG_22` goes to `MSG_STARTP0`, the start of process 0, and loads no registers. The layout of the block:
[R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md](R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md) section 2.

### 1.3 PSTP is set once, when the CPU is initialised

`INIT_SAM_3` (014573) does `MM,PSTP := SC13`, where SC13 is the constant `PSTBASE` in microword 000021. It is 2 in the microprogram file; SINTRAN puts the real value there before the microprogram starts ([CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md](CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md)). `CNTXTLOAD` never
touches PSTP: it is one value for the whole machine, and no message holds it.

### 1.4 The segment is not in P

P holds only the offset, 4 at the start. The process segment is in a register of its own, PS, loaded from the context block (`NEW_PS_1`, 015043). The cold start sets `MM,PS := 1` (017733), `IAC,P := 4` (000037) and DOM and ADOM := 1. For the swapper the first address is `0x08000004`: segment 1, offset 4.

The file `5800-30.TEXT` (lines 147-148) says that B30 repairs an older fault, where a change of PS "was not done in hardware".

### 1.5 Translation is on when the swapper starts

There are two MMUs, IMM for instructions and DMM for data, each with its own PSTP, PS, DOM and ADOM. The first code of the swapper has no PMON or PMOF, so it runs translated in segment 1. It turns data translation off for a short time with DMOF, and on again with DMON (66 pairs), to reach physical pages.

### 1.6 Neither the microcode nor the start of the swapper makes the tables

`MSG_START` only loads the context block and executes. The first code of the swapper writes no physical segment table and no capabilities. The tables are in ND-500 memory before the first instruction; a search of 8 MB of shared memory found no entry of the physical segment table (*emulator*). Later the swapper keeps the
entries of the physical segment table, see [CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md](CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md).

## 2. The walk through the tables is hardware

`PS -> PST[PS] -> PCB -> capability -> physical segment number -> PST -> page table -> page table entry` is done by IMM and DMM, not by the microcode, so the microcode does not show the format of the entries. Its masks `MMS_SIX0` (the top two bits, `0xC0000000`) and `PF_NORM` are for the status word after a fault, not
for an entry in memory.

- **Domain information table** (the PCB): 256 bytes for each domain, 32 program capabilities at 0 and 32 data capabilities at 64. Manual ND-05.009.4 table 6, and the same in the NDIX kernel. See [DOMAIN-INFORMATION-TABLE-SYNTHESIS-2026-07-23.md](DOMAIN-INFORMATION-TABLE-SYNTHESIS-2026-07-23.md).
- **Table entries**: 32 bits, the low 30 bits are the page number, bits 31-30 the access method or protection (ND-05.009.4 section 4.3, figures 13 and 14). See [ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md). An older description with the page number in bits 31-2 does not fit the
  page tables that were read.

## 3. What is not known

Which software makes the context block and the first tables, and where. The values P = 4 and PS = 1 fit both ways: SINTRAN with message 23B, and the cold start of the ACCP (`MACRO_STARTL`, 000033).

## 4. For an emulator of an ND-5800

- PSTP gets its value when the CPU is initialised, not from a message.
- PS is a register of its own; do not take a segment from the 32-bit P.
- Translation is on for program and data when the swapper starts.
- Functions 16B, 17B, 20B and 21B are illegal.

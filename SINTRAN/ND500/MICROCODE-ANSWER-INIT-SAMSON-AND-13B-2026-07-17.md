# ND-5000 microcode: what the start-up writes, and the memory read and write messages 13B and 14B

What the B30 microcode (ND-5800) does between its first word and its idle loop, and how it carries out the messages 13B (read ND-500 memory) and 14B (write ND-500 memory).

**Where it comes from.** The listing of the B30 control store in the repository nd5000uc; addresses are octal microword addresses. Offsets in a message are octal 16-bit words. `[V]` = read in the microwords, `[I]` = inferred.

---

## 1. Start-up: `SAMSON` -> `INIT_SAMSON` -> idle `[V]`

From microword 0 (`SAMSON`) through `INIT_SAMSON` at `014517`, in this order:

- **SRF** (the register file in the CPU): all 4096 cells := 0 (loop `INIT_SRF`).
- **Trap and status registers** cleared (`INIT_CLRSTS`): `MIC,TE`, `IDU,TE`, `MIC,STS`, `IDU,STS`, `MIC,MISTS := BM10-1`, `MM,CTRP`, `SPEC,TRPCLR`, `SPEC,TRPARM`.
- **Constants in the register file** (`INIT_REG`/`MATH_CONST`): SRF 0-7, among them `14631463146B`, `14000000000B`, `BM26-1`, sign masks, `02104210420B`.
- **Caches and TSBs** cleared (`CLR_DC`, `CLR_IC`, `CLR_DTSB`, `CLR_ITSB`, `FILL_CC` through `SPEC,MIB` and `SPEC,CC`).
- **System parameters** read from the ACCP (`SYS_READ` at `017111`): three half words to SRF `2006B`-`2010B`.
- **CPU parameter** made from the CPU model number (`CPU_READ` at `017130`, table `CPU_MODEL00`-`17`: 000101, 001240, 001041, 001001, 001000, 000001, ...) to SRF `2015B`.
- **MMU pointers** `MM,PUWP` and `MM,PSTP` from constants in the microprogram (`PSTBASE` = 2, `WIP_PGU` = 3, microwords `000021` and `000022`). Only the pointers are set; the tables are not written.
- **Queue pointers** `#CPUDF`, `EXQUE` and `FIFOB` from `START_MESS` and the CPU number. `SYS_DATAF` (`025630`) **reads** the words at START_MESS + `0x0A` and + `0x0C` in memory, so the ND-100 must have written them before.
- `SRF11 := -1`, `CPUAVA := 0`, traps on, then the idle loop.

The constants are in the microprogram itself, words `000020`-`000037`: `VERSION` = 027232B, `PSTBASE` = 2, `WIP_PGU` = 3, `WIP_PGU_SIZE` = 200B, `OFFSET` = 4000B, `START_MESS` = 20000B, `SAMSON_CPU` = 0, `NKMB_POINT` = 0.

**The start-up writes nothing in the memory of the ND-500.** What SINTRAN finds at ND-500 address 0 was put there by the ND-100.

## 2. Messages 13B and 14B `[V]`

`MSG_RESIRD` at `015516` (MICFU 13B) and `MSG_RESIWR` at `015534` (MICFU 14B) only copy a block. They check nothing and do not look at word 16B.

| Word in the message | 13B, read | 14B, write |
|---|---|---|
| 7-10B (32 bits) | from: ND-500 address | to: ND-500 address |
| 11B-12B (32 bits) | to: physical address | from: physical address |
| 13B | number of bytes | number of bytes |
| 2 (`N5STA`) | 2 when the message is taken, 3 in the answer | the same |

- The number of bytes is rounded up to whole words: `SC4 := count+3`, `Q := SC4>>2`. Both addresses are lowered by 4 and then raised before each word.
- Memory is read with `RD,POF` and written with `WR,POF`.
- After the copy the microcode does two things: `N5STA := 3` and the interrupt to the ND-100 (`MSG_RESIRDE` -> `SC10 := 3` -> `MSG_END`). It writes no interface register.

SINTRAN's message "Error in memory configuration" comes from SINTRAN's own check of what it got back.

**For an emulator** `[I]`: the ND-500 memory and the shared memory of the ND-100 are the same memory. A 13B message must return the bytes that the ND-100 wrote through its own window. 14B must be carried out too, or later reads give wrong contents.

See also [ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md) section 7c.

## 3. Not known

- What SINTRAN expects at the addresses it reads with 13B right after the start. That is decided on the ND-100 side.

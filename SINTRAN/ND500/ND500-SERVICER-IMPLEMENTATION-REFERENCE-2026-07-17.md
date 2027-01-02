# What the ND-500 side must do with each message from SINTRAN

The life of a message between SINTRAN and an ND-500 or ND-5000, as the microcode handles it: how it is found, which are answered at once and which when the process stops, what the answer holds for a monitor call and for a trap, and how the two machines differ. It is written for anyone who makes an emulated
ND-500 that stands in for the microcode.

**Where it comes from.** The listing of the B30 microcode (ND-5800) in the repository nd5000uc, in particular `microcode/MAILBOX-MICROCODE-PSEUDOCODE.md` (sections 3.1, 3.8, 3.9, 3.10), and the NPL source of SINTRAN III L. `[V]` = read there, `[I]` = inferred, `[?]` = not known. Words of a message are octal
16-bit words. All fields and codes: [ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md).

---

## 1. The two machines

| | ND-500 (3022/5015) | ND-5000 (octobus) |
|---|---|---|
| SINTRAN gives work | `LMAR5` twice (high half first), then `LCON5` bit 2 | `X5ACT := 0`, seen by the idle loop; a kick only interrupts a running process |
| Where the message is | `MAR` = its **word** address | the queue `X5BEX`, word 0 of the block of the CPU |
| The answer | `N5STA := 3`, "finished" in the status register, level 12 | `N5STA := 3`, and under the semaphore `X5SEM` an entry in the ring `X5FIF`, then an interrupt over the octobus (`GIVEINT`) |
| 20B `3RREG`, 21B `3WREG` | carried out | illegal, answer 4 `[V]` |
| 05 `3SWMESS`, 27B `3FITRNSF` | carried out | illegal, answer 4 `[V]` |
| Where a process gets its registers | message 21B | context block in memory, see [R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md](R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md) section 2 |

The interrupt word of the ND-5000 is `((word 1 of LSYSPAR & 037400) >> 3) | 100001`, so it depends on the OMD number that SINTRAN gave in `CMSYSPAR`; with an OMD number below 10B it does not reach station 1.

## 2. From message to answer `[V]`

1. SINTRAN writes the message with `N5STA` = 1 and gives work.
2. The microcode takes it and writes `N5STA` := 2, always.
3. It follows `LINK` (words 0-1) to the next message; -1 is the end. In the microcode the link is read after the message is done.
4. **Messages that the microcode carries out itself** (`3RMICV`, 13B, 14B, 20B, 21B and so on) are answered at once: `N5STA` := 3, or 4 for an error.
5. **Messages that start a process** (23B `3START`, 25B `3TRACO`, 24B `3MONCO`, 26B `3WMONCO`) stay at 2. The answer comes in the same message when the process stops: `STOPR` = 1 for a monitor call, 2 for a trap.
6. The power-fail bits of `N5STA` (160000B) are kept.

At a stop `MICFU` is not changed, except that a restart (24B, 26B) has made it 23B. SINTRAN's `DECOMESS` takes stops with `3START`, `3TRACO`, `3MONCO` and `3WMONCO` and goes on by `STOPR`.

On the 3022 a started process means: no "finished", and the interface stays busy and locked until the stop; then "finished" and level 12.

## 3. A stop for a monitor call `[V]`

A call to segment 31 is a monitor call; the low half of the address is its number. The process stops with P at the return address.

| Field | Word | Value |
|---|---|---|
| P | 7-10B, high half first | the return address |
| `STOPR` | 11B | 1 |
| `NUMPA` | 12B | number of parameters, at most 16 |
| `MCNO` | 13B | number of the monitor call |
| parameter addresses | 40B + 2k | 32 bits each |
| parameter values | 100B + 2k | 32 bits each, high half first |

The addresses and the values are two separate rows, not pairs.

## 4. Going on after a monitor call: 24B `[V]`

| Word | What the microcode does |
|---|---|
| 13B-14B `FUNCV` | the value goes to I1 |
| 11B `KFLIP` | not 0: the K flag is set |
| 12B `NUMPA` | a mask: for each bit k that is set, the value at 100B + 2k is written to the address at 40B + 2k in the process |

`MSG_CONMC_33`, `_4`, `_5` at 015734-015751. The process then goes on, and this message takes the next stop. `5ACTSWAPPER` uses it with `NUMPA` = 6: values 1 and 2 are `SWPST` (102B-103B) and `HSWPI` (104B).

26B is the same with a copy of a data block first; see [R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md](R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md) section 1. The values of `NUMPA` are written before the block, so the block wins where they overlap.

## 5. A stop for a trap

First the process's own trap handler is tried, from the domain information table `[V]`. Only when there is none the trap goes to SINTRAN, with `STOPR` = 2 and `TRAPN` in word 16B. The number is that of the bit in the trap status: page fault = bit 38 = 46B, protect violation = bit 36 = 44B. `TRAPDECODER` takes
numbers 0-53B. The other words: [ND500-STATUS-AND-INDEX.md](ND500-STATUS-AND-INDEX.md) section 6.3.

SINTRAN's level 12 looks only at `TRAPN`; the words with address and status are for the swapper and the monitor.

With no process running there is no message to answer.

## 6. Two processors and one memory

- The semaphore `X5SEM` must be taken and given back in a way that the ND-100's `TSET` respects: both are read-and-write in one step on the same memory.
- The ND-500 memory and the shared memory of the ND-100 are one memory.
- The protocol works with flags in memory, not with delays, so the speed of the ND-500 does not matter.

## 7. Not known

- `[?]` How the `CALL` microcode of the classic ND-500 knows a call to segment 31: by the "indirect" bit in the program capability, or by the number 37B itself.
- `[?]` The meaning of every word of the register block in message 21B after the first, which is P.

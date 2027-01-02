# The ND-5000 kicks and the mailbox cells behind them

The ND-100 wakes an ND-5000 CPU over the octobus with a short message called a kick. This page tells which kicks SINTRAN III sends, what the
ND-5000 microcode does for each of the 64 kick numbers, and which mailbox cells SINTRAN then looks at. An emulated ND-5000 must give the
same result in those cells, or SINTRAN ends in a timeout or in `ERRFATAL`.

**Where it comes from**

- SINTRAN: the NPL source `SINTRAN/NPL-SOURCE/NPL/MP-P2-N500.NPL`.
- Microcode: the ND-5800 control store `MICRO-5800-B30` and its label list. The parts marked *executed* were run on the RetroCore
  ND-5000 microcode CPU with that control store, and the memory writes were recorded. They were not measured on a real ND-5000.

Numbers written `0o...` and control-store addresses are octal. The companion page for the shutdown is
[STOP-SYSTEM-ANALYSIS-AND-CLRKICK-GAP-2026-07-30.md](STOP-SYSTEM-ANALYSIS-AND-CLRKICK-GAP-2026-07-30.md).

---

## 1. The kick table

The microcode takes a kick word through `OCB_DECODE` and `OCB_MES_K`, and `OCB_DEC_K` (016430) jumps through a table with 64 entries, indexed with `word AND 0o77`.

| Kick | SINTRAN sender | Microcode handler | What an emulated ND-5000 must do |
|---|---|---|---|
| 0 | - | `NOTREC` | nothing; worth a message in a log |
| 1 `N100KICK` | `ACT52` @145520 | `ACTIVATE` | look at the message queue (preempt) |
| 2 | none found in NPL | `ACTIVATE` (the same as 1) | as kick 1 |
| 3 `CLRKICK` | `ST0PSYS` @147467, `LMPCLR` @136732 | `OCB_KICK03` 025522 | `X5CCL := 1`, `X5PRO := -1`, then `X5CLR := 0` (section 3) |
| 4, 5 | none found in NPL | `OCB_KICK05` 025553 | `X5PRO := -1`; `X5CLR` and `X5CCL` are left alone |
| 6 `IDLEKICK` | `TER51` @145230 | `OCB_KICK06` 025561 | `X5PRO := -1` (section 4) |
| 7-63 | - | `OCB_KICK64`: `UNLOCK_QUE` and `NOTREC 204` | the kick is reported as not recognised |

**Kick 1 is not sent in a normal start.** The normal activation is that SINTRAN writes 0 to `X5ACT` (`ACT51`). The kick is only for
preempting. In a measured start and stop of SINTRAN L on an emulator, `CLRKICK` at stop-system was the only kick.

### The form of a kick word

A kick word in the AOB register is framed: `0o1005nn`, where `nn` is the kick number. So kick 3 is 0x8143, kick 6 is 0x8146. `OCB_MES_K` has a quick test for exactly `0o100501`
(0x8141, kick 1). On the octobus the same kick 3 leaves the ND-100 as frame 0xB843: C=1, K=1, M=0, station 56 (70B), information 3; it is delivered as
0x8143, with the station field changed to the source.

A bare `0x0003` is not decoded as a kick.

### When the microprogram is stopped

Kicks go to the microprogram, through AOB, ATRAP and OMESS. When the microprogram is stopped, they have no effect.

SINTRAN sends the emergency message 244B (TERMINATE ACCP) in every normal start, after three ACCP commands that have all been answered, and then starts the
microprogram again. It is not a sign of a timeout. An emulator that marks the ACCP as stopped at 244B must take the mark away at STARTMIC, CONTMIC and RESTMIC,
or it will drop every kick afterwards.

---

## 2. The mailbox cells

In the extension block of each CPU; word numbers from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT`:

| Cell | Word | Byte | Meaning |
|---|---|---|---|
| `X5CPU` | 4 | +0x08 | CPU active; `MPACT` = 1 |
| `X5ACT` | 5 | +0x0A | activation flag; SINTRAN writes 0 to activate, the microcode writes 1 back when it goes through its queue |
| `X5PRO` | 6 | +0x0C | current process; -1 = idle |
| `X5CLR` | 0o10 | +0x10 | mask of clear functions; 0 = finished |
| `X5CCL` | 0o11 | +0x12 | cache-clear counter, read and compared by SINTRAN |

---

## 3. Kick 3, `CLRKICK`: clear cache and forget the process

Executed from `OCB_KICK03` with `X5CLR = 0o77`. The writes, in order:

```
W: CS 025627: [ext+0x12] w2 := 00000001      X5CCL := 1      (cache-clear counter)
W: CS 014702..014736: [0x800..0x870] w4 := 0 (a block of 24 word writes - the PCB/context region)
W: CS 025536: [ext+0x10] w2 := 00000000      X5CLR := 0      <-- THE ACKNOWLEDGE
W: CS 025421: [ext+0x0C] w2 := 0000FFFF      X5PRO := -1     (ND-500 IDLE = "forget process")
```

The acknowledge is a plain write of zero to `X5CLR`, not only the clearing of bit 15.

The microwords and the cross references agree:

```
OCB_KICK03   025522*  <- referenced from 016433 (the OCB_DEC_K kick table)
MSG_CLEAR_1  016132*  <- referenced from 025527   (cache clear by mask)
OCB_WAITSEX  025543*  <- referenced from 025547   (the bit-15 spin)
OCB_KICK031  025550*  OCB_KICK032 025552*  OCB_KICK06 025561*

025525  lo=...2B564210  MARG 0x10 = X5CLR                    (the read)
025535  lo=...2B5E4210  MARG 0x10 = X5CLR                    (the write-back)
025543  lo=...2B644228  MARG 0x28 = GLOBAL header word 0o24  (the OCB_WAITSEX spin)
```

| Cell | Value after | Why it matters |
|---|---|---|
| `X5CLR` | **0** | the wait loop in `ST0PSYS` ends only on zero, otherwise `ERRFATAL` |
| `X5CCL` | **1** | the counter SINTRAN reads and compares |
| `X5PRO` | **-1** | idle: the "forget process" part of the mask |

**For an emulator**

- Read the mask from `X5CLR`. It is not always `0o77`: `LMPCLR` (`MP-P2-N500.NPL` line 1222, "Clear-function; ND5000 only") takes it from the swapper's message,
  `SWMSG + 5DP2`.
- Write `X5CLR := 0` last if the ND-100 runs at the same time, because it is the signal that the ND-100 waits for.
- `ST0PSYS` waits at most 1000 turns. A missing acknowledge gives `ERRFATAL`, never an endless wait.
- `LMPCLR` does not wait for `X5CLR`. It writes, kicks, and answers OK (`OKMONICO`/`XACTRDY`). A missing acknowledge is seen only at stop-system.

### Bit 15 of the mask: `OCB_WAITSEX`

If bit 15 is set in `X5CLR`, the microcode also waits in `OCB_WAITSEX` (025543) until word `0o24` (byte 0x28) of the **global** mailbox header is zero. Executed, with bit 15 and the
header word varied:

```
mask    header word  reached OCB_WAITSEX  X5CLR after  header word after
003F    zero               no             0000         00000000
803F    zero               yes            0000         00000000
003F    nonzero            no             0000         00000001
803F    nonzero            yes            0000         00000001
```

`X5CLR` is acknowledged in all four cases. The microcode does not clear the header word itself, so somebody else must do it. No known SINTRAN path sets bit 15; `ST0PSYS` writes `0o77`.

---

## 4. Kick 6, `IDLEKICK`: terminate

`TER51` (`MP-P2-N500.NPL` @145230) ends a process in the ND-500/5000:

```npl
TER51:  FOR LOOPCOUNTER DO
            IDLEKICK; CALL XKICK500
            CALL GETC5PROC
            IF A=-1 GO OKRET            % X5PRO idle -> terminated cleanly
        OD
TER52:  ESPTIMOUT                       % never went idle -> timeout error
```

SINTRAN kicks again and again until `X5PRO` is -1. If it never is, the error is `ESPTIMOUT`.

The handler `OCB_KICK06` (025561) saves the context if a process is loaded (`CNTXTSAVE`), then does `SET_IDLE`, `OCB_CLNUP`, `UNLOCK_QUE`, `PRNOWR(SC14)` and `IDLE`.

Kicks 3 to 6 executed, with `X5PRO` set to 5 and the mask `0o77` in `X5CLR` before each:

```
kick  X5ACT  X5PRO  X5CLR  X5CCL  hdrLock
   3   FFFF   FFFF   0000   0001  00000000   OCB_KICK03
   4   FFFF   FFFF   003F   0000  00000000   OCB_KICK05
   5   FFFF   FFFF   003F   0000  00000000   OCB_KICK05
   6   FFFF   FFFF   003F   0000  00000000   OCB_KICK06
```

Kicks 4, 5 and 6 set `X5PRO := -1` and touch neither `X5CLR` nor `X5CCL`. The queue-lock word in the header ends 0 in all cases.

`OCB_KICK05` (kicks 4 and 5; there is no `OCB_KICK04`) does `SET_IDLE`, `LOCK_QUE`, `OCB_CLNUP`, `UNLOCK_QUE`, `PRNOWR(0)`, `NOTREC 204`.

**The queue lock is shared with SINTRAN.** An emulated ND-5000 that never takes the lock must not release it either: it could release a lock that SINTRAN holds.

---

## 5. `OCB_CLNUP`: what happens to the message in work

`OCB_CLNUP` (025570-025604) is called by kicks 4, 5 and 6. Read from the listing, its body takes back the message that is being worked on: `DPA := ADR_MESS`, a check that `5CPUN` (message - 6) is this CPU, clear
`MSGME` (register file `0o2021`), `MSG_CCMOVE`, and then `N5STA := 1` (`MSGN500`), so that the message is in the queue again, not answered.

**In B30 the body is not reached from these kicks.** When executed, only the first four words run, and `N5STA` stays as it was. The reason is in the microwords:

```
CS 25570 : 0000000000017006000000001EDC0000     call ADR_MESS (17334)
CS 25571 : 50080000000180180000000000150000     EXUC set, ABS_ADDR 0o25
CS 25572 : 40000001180E8000000000002B7B0000     DPA := RF1
CS 25573 : 400000006C0150218120000000440000     COND,MZRO on SC13: zero -> 0o104 (return)
```

`025571` has no destination itself, but its EXUC bit makes the word at `0o25` run as a sneak cycle. That word writes the constant 0 to `SC13`. `025573` then tests `SC13` for zero and
returns. The exit does not depend on the mailbox, the ACCP or the kick.

The word at `0o25` is one of a pool of constants at low control-store addresses. In B30, 345 words have EXUC set; 51 of them run such a constant word (21 of these write zero), 9 different
constant words are used, and the one at `0o25` is used 18 times.

What is not known: if the body is used from another entry, or is dead code in this version. The result also depends on the emulator's rule for sneak cycles being
right; that has not been checked on real hardware.

---

## 6. The ACCP status bits that the microcode scans

`SCAN_ACCP` (016554) reads AFLAG into `SC13` and tests four bits:

| Bit | Mask | Meaning |
|---|---|---|
| 11 | `BM13` | power-fail warning (`TRAP_PWF`) |
| 12 | `BM14` | octobus kick or message pending (`TRAP_OCBAK` / `TRAP_OMESS`) |
| 5 | `BM05` | async trap word pending (`TRAP_OCBA` / `TRAP_ATRP`) |
| 6 | `BM06` | other trap (`TRAP_OTRP`, NOTREC 210) |

Bit 9 is "AOB has data" and bit 10 "AIB busy". An emulator whose AFLAG has only bits 9 and 10 never lets this scan find anything. `OCB_WAITSEX` also calls `SCAN_ACCP` in each
turn. More in [ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md](ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md).

The entries of the trap code were executed with a framed kick 3 in AOB, ATRAP set and AFLAG bit 12 set:

```
entry                reached OCB_KICK03  X5CLR  X5CCL  X5PRO
TRAP_OMESS 016412           yes          0000   0001   FFFF
OCB_DECODE 016417           yes          0000   0001   FFFF
OCB_MES_K  016424           yes          0000   0001   FFFF
TRAP_OCBA  016550           no           003F   0000   0000
```

---

## 7. Sources

- `SINTRAN/NPL-SOURCE/NPL/MP-P2-N500.NPL` - `ST0PSYS` line 3759, `LMPCLR` line 1222, `TER51` line 2950 (145230), `ACT51`/`ACT52` lines 3012/3032, `XKICK500` line 3278
- `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT` - `X5CPU=4 X5ACT=5 X5PRO=6 X5CLR=0o10 X5CCL=0o11`, `MPACT=1`, `5ALIV=0o15`
- [ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md](ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md) - `OCB_DEC_K` table, kick handlers, `OCB_CLNUP`
- `MICRO-5800-B30.DATA` and `MICRO-5800-B30.LABE` - the ND-5800 control store and its labels (in the ND-5000 microcode project, not in this repository)

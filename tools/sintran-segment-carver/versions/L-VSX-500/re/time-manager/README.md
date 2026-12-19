# The time manager - SINTRAN III L07 (carved 2026-12-19)

How SINTRAN III keeps time: the clock interrupt on level 13, the catch-up on the monitor level, the
calendar, the time queue and the monitor calls that read, set and wait for time. Written for the
sintranx question "can host time replace the level-13 tick" (nd-lang
`docs/time-manager-host-time-2026-12-19.md`, which uses this folder).

Tags: **[V]** read in the carved bytes of this version (`listings/`), **[S]** NPL source (a different
revision; names and logic only), **[OPEN]** not read. Symbols: L07 `SYMBOL-1-LIST` / `SYMBOL-2-LIST`.
Listings: `nd100-dis -a -o` on the byte-swapped carve, base given in each file's first line.

| Listing | Routine | Image (load) |
|---|---|---|
| `listings/ENT13-level13.lst` | `ENT13` 071153B | `026-S3IMPIT` (032000B) |
| `listings/ICLK-monitor-level.lst` | `ICLK` 033073B | `026-S3IMPIT` |
| `listings/KALDR-MONTH-calendar.lst` | `KALNX` 027335B, `KALDR` 027345B, `MONTH` 027307B, `MNTH1` 027310B | **`061-S3IECOM`** (026000B), the same bytes in `060-S3SECOM` |
| `listings/time-calls-RPIT.lst` | `INTV` 040444B, `SET` 040470B, `ABSET` 040527B, `HOLD` 040645B, `TMOUT` 040713B, `TIME` 040747B, `CLOCK` 040756B, `CLADJ` 041037B, `UPDAT` 041147B, `CLCON` 041235B, `TUSED` 041303B; also DUMMY's code at 040441B | `025-S3IRPIT` (032000B) |
| `listings/TTIMQ-FTIMQ-time-queue.lst` | `TTIMQ` 011100B, `FTIMQ` 011144B | resident `SINTRAN-DATA_commoncode` (0) |
| `listings/RTENT.lst` | `RTENT` 011647B (start of it) | resident |
| `listings/RTACT.lst` | `RTACT`/`XRTAC` 013552B | resident |

Workers found through `MCTAB` (005620B, `044-S3IDPIT`): 11B TIME, 101B SET, 102B ABSET, 103B INTV,
104B HOLD, 111B UPDAT, 112B CLADJ, 113B CLOCK, 114B TUSED, 267B TMOUT; page table byte 10 (RPIT) for
all of them [V].

## Cells [V]

`ATIME` 004136B-004137B (ticks since start, level 13), `MTIME` 004140B-004141B (the monitor level's
count), `9CLO0`..`9CLO6` 004127B-004135B (basic units, seconds, minutes, hours, day, month, year),
`BTIMQ` 004012B (time queue head), `MQUEU` 004011B (monitor queue). RT description words used: 0
`TLINK` (time queue link), 1 status, 4-5 `DTIME` (due time), 6-7 the interval (INTV).

## The routines, pseudo-code

**ENT13** [V; S `MP-P2-2.NPL` 070773]: re-arm the clock (`IOX 13`, 062001B); `ATIME += 1`; if level 1
or 4 was interrupted, `CPUTI += 1` in the slicer record of `CURPROG` (and accounting when on); `RTACT`
(queue the clock datafield for the monitor level); histogram sample.

**ICLK** [V]: `KALDR`; with interrupts off `500HI` and `CLXMS`; then, while `BTIMQ` is not -1 and
`MTIME - DTIME >= 0`: if status bit 12 is clear take the program off the queue; `RTENT` it.

**KALDR** [V, 061-S3IECOM 027345B]: save L; loop: if `ATIM2 - MTIM2 <= 0` return; `MTIME += 1`;
`9CLO0 += 1` and carry up through the limits table (seconds, minutes, hours; days by `MONTH`; months);
back to the loop. **One pass per missed tick.** `KALNX` (027335B, from CLADJ) adds A units of the unit
X to the calendar and carries the same way.

**MNTH1** [V, 027310B]: days of month A (year D) as a negative number in T; February -35B, one less when
`year and 3 = 0`. (ndmonlib `mon_clock.c` says L07's MNTH1 reads 0 in the carve and uses K05's: it
was read in the resident image; the code is in ECOM.)

**TIME (11B)** [V]: A,D := `ATIME`.

**CLOCK (113B)** [V]: copies the seven words `9CLO0`..`9CLO6` into the caller's array (loop `LDA I ,X`
with X -7..-1 on the pool word 004136B; the copy to the user's page is the `JPL` at 041024B, [OPEN]).

**TUSED (114B)** [V]: A,D := `CPUTI` of `CURPROG` (record `GTSLT` + 5 x number, bank `GLTMB`).

**SET (101B)** [V]: ticks := `CLCON`(count, unit); `DTIME := ATIME + ticks`; status bit 11 := 0;
`TTIMQ`. **ABSET (102B)** [V outline]: checks hour, minute, second; ticks from now to that clock time
from the calendar words and `MTIME`, a day on if it has passed; status bit 11 := 1; `TTIMQ`.
**INTV (103B)** [V]: words 6-7 := the interval in ticks; status bit 12 := 1 (periodic).
**HOLD (104B), TMOUT (267B)** [V outline]: ticks := `CLCON`; `DTIME := ATIME + ticks`; `TTIMQ`; status
bits; the program leaves the execution queue.

**TTIMQ** [V]: if the program is already in the time queue, `FTIMQ` first; walk from `BTIMQ` while the
waiting program's `DTIME` is not later (32-bit compare), insert. The queue is in due-time order. Tie
order between equal `DTIME`s: [OPEN] (the compare at 011125B-011130B not decoded to the bit).

**CLADJ (112B)** [V outline]: ticks := `CLCON`; forward: `KALNX` steps the calendar; then every program
in the time queue with **status bit 11 set (an ABSET clock time)** gets `DTIME` moved by the same amount
and is put back with `TTIMQ`. Relative waits (SET, HOLD, TMOUT: bit 11 clear) are not moved.

**DUMMY** [V]: its start address 040441B is `WAIT ; JMP I *-1`: the idle program waits for an interrupt.

## Open

- Where an INTV program's next `DTIME` is set (ICLK leaves bit-12 programs in the queue; RTENT's tail
  011760B on not read).
- `500HI`, `CLXMS` (ND-500 and XMSG clock work).
- The exact tie order in `TTIMQ`.

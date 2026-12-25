# (GAMES)DUNGEON says "You shall not pass": what is read so far

The run: sintranx, user GAMES, terminal 36, 25 December 1996 06:36:55. It is logged in the
sintranx monitor-call log DUNGEON-20261225-063655-T36-1.LOG (the application lane's m8 run).
DUNGEON:PROG is the same file in both test roots (md5 b3a43e296f9227ec46fa7270db9504f2).

## What the log shows [V]

| # | Call | What it does |
|---|---|---|
| 1 | 50B | opens (GAMES)TIDER:DUN with T=2 and gets file 101B |
| 2-6 | 41B, 62B, 117B, 73B, 43B | reads the size (465B bytes = 309) and the whole file, then closes it |
| 7 | 113B, back to 117732B | gets the time |
| 8... | 2B | 565 bytes of the guard text, then the program stops |

The 113B call writes seven words: 61B 67B 44B 6 31B 14B 3714B. In order these are:
- basic time units 49;
- second 55, minute 36, hour 6;
- day 25, month 12, year 1996.

This matches the clock the screen shows (06.36.34 25 DECEMBER 1996 at the logout before).

TIDER:DUN, 309 bytes:
- two date lines `21111984` (OWNDAY-BEGIN, DDMMYYYY);
- four rows of 24 digits, all `0`, for WEEKDAYS, WEEKENDS, OWNDAYS and HOLIDAYS. The file's own
  help text says one digit per hour, 0=open, 1=closed.

So no hour of any kind of day is marked closed. The closed answer can therefore not come from an
hour digit of the file as written [I: this assumes the program reads the rows in the order of the
help text].

## The code after 113B [V bytes; the load offset is I]

Taking file word 126B as address 0, the word at 117731 is `MON 113`. This is the only call in
the log whose return address fits that offset; the others go through library routines, so they
do not check it.

| Address | What it does |
|---|---|
| 117723-117730 | the parameter is a pointer to a 7-word block at ,B -144 |
| 117732-117743 | copies ,B -136 ,B -137 ,B -140 (year, month, day) out and calls a formatter (120053) with `-` (55B) between them |
| 117750-117761 | does the same for ,B -141 ,B -142 ,B -143 (hour, minute, second) with `:` (72B) |

So the first use of the 113B answer turns it into text, "YYYY-MM-DD" and "HH:MM:SS" [I from
the separators]. Where that text goes, and the test that picks the guard text, were not read
[OPEN].

## Open

- The test that picks the guard text. Possible causes [all I, none checked]:
  - the date: 25.12. is a holiday, and 1996 is a Wednesday;
  - the OWNDAY-BEGIN dates;
  - a year check, since the 30-year rule gives 1996;
  - the file failing to parse.
- Whether real SINTRAN on lane 2 prints the guard text with the same file and date. That run
  would settle whether sintranx's 113B answer or the date itself drives the choice.

## Second read, 2026-12-25: the real caller and the test [V bytes unless marked]

**Correction.** The code read above is wrong: it used the wrong load offset. DUNGEON:PROG is a
two-bank file (header 036020 067121 000000 126217 000000 063702). Its program bank starts at file
word 400B and its data bank at file word 200400B (layout from nd100x src/ndlib/load_prog.c).

117731 is only the run-time CLOCK stub (`MON 113; EXIT`). The caller is 070037-070046,
returning through L=070047, which is the L in the log. Its frame is static, at B=054540:

| Cell | Address | Value | What it is |
|---|---|---|---|
| ,B -170 | 054350 | 054345 | base of the hours table |
| ,B -167 | 054351 | 054535 | base of the 113B block (IT(1) = 054536, the word 113B writes first) |
| ,B -166 | 054352 | 054544 | base of a days-before-month table, 0 31 59 ... 334 at 054545-054560 |
| ,B -165 .. -162 | 054353-054356 | 1, 2, 3, 4 | row numbers: weekday, weekend, own day, holiday |

What it does, in order:

1. **Day count.** Y = IT(7) - 1981 (the constant at 070156 is 3675B). The count is
   Y*365 + (IT(5) - 1) + table(IT(6)) + Y/4, plus 1 when Y mod 4 = 3 and the month is above 2.
   Day 0 is 1 January 1981.
2. **Row, weekday or weekend.** The row starts as 1 (weekday). If the day count mod 7 is 0 or 1,
   it becomes 2 (weekend) (070161-070167).
3. **Row, own day.** It becomes 3 if the day falls between the two OWNDAY-BEGIN dates
   (070170-070306). Both dates are 21111984, so this never holds for 1988 or 1996 [I].
4. **Row, holiday.** It becomes 4 if the routine at 070346 says the date is a holiday. That
   routine has an Easter calculation (divisions by 19, 30 and 7), then the fixed dates 1.1, 1.5,
   17.5, 24.12, 25.12 and 26.12.
5. **The test** (070327-070340): `digit = word(054345 + row*24 + IT(3))`. If digit = 0 it is open
   (,B -171 := 1); otherwise it is closed.

**The index uses IT(3), the THIRD word 113B writes.** With ndmonlib's order (basic units, second,
minute, hour, ...), that is the MINUTE, not the hour. The 24 cells of each row then cover minute
values 0-23 only. A minute of 24 or more runs into the next row; from row 4 it runs past the table
into the 113B block and the month table, which are not 0.

For the m8 run (25.12.1996, a holiday, so row 4, at minute 36): it reads 054345+96+36 = 054551,
the month-table cell for May = 132B, which is not 0, so it is closed. That is the guard text the
log shows.

Not read [OPEN]:
- that the parse stores the hour digits as numbers 0/1 and not as the characters '0'/'1'
  (the program's initial table holds 1s at 054406-054415);
- the exact skip rule of GRE (taken as "greater or equal").

## Prediction for boot 8a [I, from the reading above]

| Run | Row | Expected |
|---|---|---|
| 16 Dec 1988 | 2 by the mod-7 rule (count 2906, mod 7 = 1); not a holiday | open at any minute: the game starts |
| 25 Dec 1996 | 4 (holiday) | closed at minute 24 or more; open at minutes 0-23 |

- **If the 1988 run is closed too:** the digits are stored as characters, and the reading above
  is wrong.
- **If real SINTRAN gives the same:** the date is not the only thing that decides. It is the date
  plus the minute, through the program's own IT(3) index, and sintranx's 113B answer is not at
  fault.
- **Best check:** run the 1996 case at minute 10 and again at minute 40.

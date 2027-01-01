# Why (GAMES)DUNGEON says "You shall not pass"

The game DUNGEON has opening hours. It reads them from a file, asks SINTRAN for the time with MON 113B (GetCurrentTime), and
refuses to start when it finds itself closed. A slip in the program makes it use the minute where the hour was meant.

[V] read in the program's bytes or in a log of its monitor calls, [I] inferred, [OPEN] not read. The log is from the sintranx
emulator, 25 December 1996 06:36:55.

## The calls it makes [V]

| # | Call | What it does |
|---|---|---|
| 1 | 50B | opens (GAMES)TIDER:DUN with T=2 and gets file 101B |
| 2-6 | 41B, 62B, 117B, 73B, 43B | reads the size (465B bytes = 309) and the whole file, then closes it |
| 7 | 113B, back to 117732B | gets the time |
| 8... | 2B | 565 bytes of the guard text, then the program stops |

The 113B call writes seven words, here 61B 67B 44B 6 31B 14B 3714B. In order these are:
- basic time units 49;
- second 55, minute 36, hour 6;
- day 25, month 12, year 1996.

TIDER:DUN, 309 bytes:
- two date lines `21111984` (OWNDAY-BEGIN, DDMMYYYY);
- four rows of 24 digits, all `0`, for WEEKDAYS, WEEKENDS, OWNDAYS and HOLIDAYS. The file's own
  help text says one digit per hour, 0=open, 1=closed.

So no hour of any kind of day is marked closed in the file.

## The test [V bytes unless marked]

DUNGEON:PROG is a two-bank file (header 036020 067121 000000 126217 000000 063702). Its program bank starts at file
word 400B and its data bank at file word 200400B.

117731 is the run-time CLOCK stub (`MON 113; EXIT`). The caller is 070037-070046,
returning through L=070047. Its frame is static, at B=054540:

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

**The index uses IT(3), the THIRD word 113B writes: the MINUTE, not the hour.** The 24 cells of each row then cover minute
values 0-23 only. A minute of 24 or more runs into the next row; from row 4 it runs past the table
into the 113B block and the month table, which are not 0.

Example: 25.12.1996, a holiday, so row 4, at minute 36: it reads 054345+96+36 = 054551,
the month-table cell for May = 132B, which is not 0, so it is closed. That is the guard text in the log.

What this gives [I]:

| Date | Row | Expected |
|---|---|---|
| 16 Dec 1988 | 2 by the mod-7 rule (count 2906, mod 7 = 1); not a holiday | open at any minute: the game starts |
| 25 Dec 1996 | 4 (holiday) | closed at minute 24 or more; open at minutes 0-23 |

Not checked [OPEN]:
- that the file's digits are stored as numbers 0/1 and not as the characters '0'/'1'
  (the program's initial table holds 1s at 054406-054415);
- the exact skip rule of GRE (taken as "greater or equal");
- the same case on SINTRAN itself.

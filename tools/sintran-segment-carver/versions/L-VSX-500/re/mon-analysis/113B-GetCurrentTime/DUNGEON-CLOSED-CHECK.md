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

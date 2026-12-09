# Where ndmonlib and the sintranx shell differ from S3CP

Compared on 2026-12-09 against ndmonlib commit `d04f32e` (`src/support/mon_command_line.c`,
`src/support/mon_command.c`) and sintranx commit `9c31dab` (`src/shell/line_editor.c`,
`src/shell/command_lookup.c`). Line numbers are those commits'. Each row: our code, the real address,
the difference. "Derived" = from the bytes, not measured; "measured" = `TEST-VECTORS.md`.
Nothing here was changed in ndmonlib or sintranx.

## Reading the line

| # | Our code | Real | Difference |
|---|---|---|---|
| L1 | sintranx `line_editor.c:196` `sx_editor_key` (history `:74`-`:108`, arrows `:225`-`:247`, TAB completion `:140`-`:192`, `:209`) | EDIT `026060`, key table `026016` (`EDIT.md`) | A PC-style editor. The real one edits against the old line with 32 control keys; there is no history list, no cursor movement, no completion. |
| L2 | `line_editor.c:211`-`:212` BS and DEL delete one character | `026126` DEL is CTRL-A `026164`; 010 is CTRL-H `026237` (copy rest of old line) | BS (CTRL-H) does not delete. CTRL-A/DEL echo `^` on a non-display terminal (measured V2). |
| L3 | `line_editor.c:209` TAB completes | `026255` TAB = spaces to the next stop 8,14,30,40,50,60,70,80 | Real TAB never completes. |
| L4 | `line_editor.c:252` keys 040-176 stored, other control keys ignored | `026122` BELL for 007, 016, 033-037; others edit | No BELL; CTRL-Q, -D, -W, -R... missing (measured V3, V8). |
| L5 | none | `027257` index 150: line cut at 104 characters | No such limit found in the editor. |
| L6 | `mon_command_line.c:1742`, `mon_command.c:1318`-`:1338`, sintranx `command_lookup.c:70`: upper case only for the command word, the program name and some fields | TCI `027071`, ETCI `027170`: every character `a`-`}` becomes `A`-`]` as it is read, unless terminal bits (word 3 bit 5 and word -22 bit 7) are set | Parameters typed in lower case reach our commands in lower case; `{ | }` are not changed to `[ \ ]`. Derived. |
| L7 | (MODE reader not compared) | GCOM job path `035575`-`035641` | In a job: CR and spaces before `@` passed over, `@` required else `$ILLEGAL COMMAND` + `015772`, TAB is one space, no editing. Not compared: ndmonlib's MODE line reader was not read in this session. |

## Finding the command

| # | Our code | Real | Difference |
|---|---|---|---|
| F1 | `mon_command_line.c:1734` `while (*p == ' ') p++;` | SINCO `051617` B-145 := 0, then COMAB from position 0 | Real does not pass over leading spaces: the word then starts with a space and matches the empty-name record 255 (nothing runs). See V20-V23. |
| F2 | `mon_command_line.c:1722`-`:1741` (word ends at space or comma; a line starting with a comma is refused by `no()`), `mon_command.c:565` `line_name` | ABL1 `035457`, CLASS `035434`: the word ends at any character not `A-Z 0-9 * -` | `CC(X)`, `LIST-FILES.X` are commands for SINTRAN (measured V13 for `CC(X)`); for us the word is `CC(X)`. |
| F3 | none | 3COMT record 255 `054073`, empty name, routine `073527` (EXIT) | A line whose first character is not a word character runs nothing: `@CC`, `@`, `,X`, ` X` (measured V5, V6). We look up `@CC` as a word (then as a program). |
| F4 | none | SINCO `051620` first character `(`: call `070130` first | Not read; nothing in our code. |
| F5 | `mon_command.c:538` `mon_command_find`: one pass for an exact name over the whole list, then a pass for fits | COMAB `035344`: one walk in table order; the first exact returns at once; records with class bit 15 skipped | Same result only when the list holds each name once and none is flagged. 3COMT has `STOP-SYSTEM` (records 13, 14) and `COLD-START` (124, 125) twice: a shortening that fits both is ambiguous for COMAB unless one is flagged. Bit 15 values not read; derived. |
| F6 | `mon_command_line.c:1741` a word of 64 or more characters is NO SUCH | no length limit in ABL1 | Derived; only matters past 63 characters. |
| F7 | `mon_command.c:1318` `mon_command_program` -> `mon_file_find_program` | RECOVER `070134`: name read as a GPAR `S` string; reentrant subsystem table `044002` first (343 AMBIGUOUS SUBSYSTEM, 342), then one MON 50 OPEN with the run-time default type `145707` | Subsystem step not seen in `mon_command_program` (where ndmonlib handles reentrant subsystems was not looked for). |
| F8 | `mon_command.c:1347`-`:1352` prints `"NAME"` and the text only for NO SUCH FILE NAME and AMBIGUOUS FILE NAME, other answers stop by name | `070467`-`070503`: `"NAME"` and MON 64 of whatever OPEN returned | Real prints the same frame for every OPEN error. |
| F9 | `mon_command.c:1376` class by user name | SINCO `051646`-`051651`: record class against B-141 (from B-140, `050466`) | Who sets B-140 is not known; no difference proven. |

## The parameters

| # | Our code | Real | Difference |
|---|---|---|---|
| P1 | `mon_command_line.c:128` `cut()`: "spaces, or one comma with spaces around it, are one separator" | CLPAR `045125`-`045204`; GPAR `035727`-`035750`, `036157`-`036166` | In both real readers the parameter is ended by **one** space or comma; a comma after spaces starts the next parameter, which is then empty. `CQ5 ,0` is CQ5, empty, 0 (empty number = 0, so `CREATE-FILE CQ5 ,0` looks the same either way). Measured: V31 (`CREATE-FILE PRB2 ,5` made a 0-page file). |
| P2 | `mon_command_line.c:1671` `last_empty_asks`, `:1718` `name_comma_empty`, `:1770` `name_comma` | the reader decides: CLPAR `046026` (empty in a job, else asks) / GPAR `035741` (asks, reads a new line with GCOM) / AGPAR-SAGPA `035751` (CR or comma = empty, no question) | Per-command flags where the real code has per-reader rules: which entry (GPAR, SGPAR, AGPAR, SAGPA, XGPAR, CLPAR) a command body calls decides what `NAME,` does. Derived. |
| P3 | `mon_command_line.c:1633` `mon_mode_running() && row->job != JOB_ASKS`, `JOB_NOT_MEASURED` | CLPAR `046026` (job: empty, no question); GPAR `035741` (job: the question is printed and the next line is read with GCOM, which wants `@`) | Same point as P2 for jobs: CLPAR commands never ask in a job; GPAR commands always read the next line. Derived. |
| P4 | `mon_command_line.c:165` `clpar_cut`, `:172` FIELD_MAX 96 -> refused | CLPAR `045147`-`045204`: at most 81 characters kept, the 82nd thrown away (even a CR) | Limit 81 not 95; the dropped character is not modelled. Derived. |
| P5 | `mon_command_line.c:165` `clpar_cut` for `X`-type parameters | CLPAR `045125`, `045156`: type `X` keeps spaces and commas, reads to CR | Not modelled. |
| P6 | `mon_command_line.c:499` `decimal()`: 1-9 digits, `-` allowed, else ILLEGAL PARAMETER | CLPAR `I?` `045361`-`045656`: empty = 0, `-` alone = 0, suffix `B`/`D`, default radix by descriptor, 32 bits, errors 23/24; GPAR `I` `036012`: empty = 0, 16 bits, errors 337/174 | Empty and `-` give 0 in SINTRAN; octal/decimal suffix; error texts differ by reader. Derived; V31-V34 measure CLPAR's. |
| P7 | `mon_command_line.c:184` `check_name`: `_` and `"` -> 021; >16 or type >4 -> 044 | CLPAR `SF` `045220`-`045336`: `"` allowed, `_` -> 021; 044 when longer than the caller's buffer size T | `"` is allowed by `SF`. The 16/4 limits are the callers' (not read). Derived. |
| P8 | `mon_command_line.c:292` `run_cc` prints CR LF | CC `073527` EXIT; the CR LF is OPCOM's `050346` before every prompt | Same output only if our loop does not print its own CR LF too (the caller was not checked). |
| P9 | `mon_command_line.c:1644` `take()`: an empty answer is one empty field | CLPAR `046072` -> `045145` with CR: empty parameter | Same for CLPAR. For GPAR an empty answer is 0 / empty string (no difference proven). |

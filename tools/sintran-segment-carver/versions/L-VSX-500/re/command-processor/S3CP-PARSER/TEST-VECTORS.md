# Test vectors - typed lines and what SINTRAN III L07 does

**M** = measured on lane 2 on 2026-12-09: nd-lang `tools/image/lane2-commands.sh` on a private copy of
the lane-2 pack (SINTRAN III VSX/500 L on nd100x), user LANE2 (a fresh user with no files), terminal
1. Each typed line was followed by RETURN, so after a key that ends the line itself (CTRL-D) an
extra empty line follows. **D** = derived from the code at the address given, not measured.
`^X` = CTRL-X. Output is shown without the CR LF + `@` of the next prompt.

## Line editing (EDIT.md)

| # | Typed | Kind | Result |
|---|---|---|---|
| V1 | `CC FIRST LINE` | M | nothing printed |
| V2 | `XYZ^A^A^ACC` | M | echo `XYZ^^^CC`; CC runs (nothing printed). `026164`, non-display terminal |
| V3 | `GARBAGE^QCC` | M | echo `GARBAGE_`, CR LF, `CC`; CC runs. `026360`-`026400` |
| V4 | `cc lower case` | M | runs CC (echo stays lower case; the code sees upper case, ETCI `027170`) |
| V7 | `CC SECOND` then `^D` | M | `^D` echoes `CC SECOND` and runs it. `026205` |
| V8 | `XYZ ABC^W^WCC` | M | echo `XYZ ABC\\CC`; CC runs: each CTRL-W deleted a word (`026540`, non-display prints `\`) |
| V40 | `AB^ECD` after an old line `WXYZ` | D | insert mode: `>`/`<` printed, old position does not move (`026216`, `026144`) |
| V41 | TAB at position 0 | D | 7 spaces (first stop 010, `026255`, table `026003`) |
| V42 | `^Y` | D | rest of old line copied, CR LF, line restarts empty with this one as the old line (`026612`) |
| V43 | ESC as a character | D | BELL (`026051`); ESCAPE as break is the driver's |
| V44 | 105th character of a line | D | line cut at index 150, message, CR stored (`027257`) |

## Command word (LOOKUP.md)

| # | Typed | Kind | Result |
|---|---|---|---|
| V5 | `@CC` | M | nothing (empty-name record 255 `054073`) |
| V6 | `@` | M | nothing |
| V20 | `  LIST-FILES` | M | nothing (no FILE NAME: question). `051617` + record 255 |
| V21 | `  NOSUCHPROGX` | M | nothing (no NO SUCH FILE NAME) |
| V22 | `,LIST-FILES` | M | nothing |
| V23 | `.XYZ` | M | nothing |
| V11 | `LIST-FIL` | M | asks `FILE NAME: ` (shortening, then CLPAR missing parameter) |
| V12 | `L` | M | empty line, `AMBIGUOUS COMMAND`, empty line |
| V13 | `CC(X)` | M | CC runs: `(` ends the word (ABL1, CLASS `035434`) |
| V9 | `NOSUCHPROGX` | M | `"NOSUCHPROGX"` CR LF `NO SUCH FILE NAME` (RECOVER `070467`) |
| V18 | `XLIST-FILES` | M | `"XLIST-FILES"` CR LF `NO SUCH FILE NAME` |
| V45 | `LI*T-FILES` | D | LIST-FILES (`*` = one letter, ABL1) |
| V46 | `LIST-FILES-X` | D | no match (more parts than the name), then RECOVER |
| V47 | `-FILES` | D | not followed: a first `-` is a separator for ABL1 (`LOOKUP.md` 3) |
| V48 | `(USER)PROG` | D | `070130` is called first (not read) |

## Parameters (CLPAR.md, GPAR.md)

| # | Typed | Kind | Result |
|---|---|---|---|
| V10 | `LIST-FILES ` + 85 x `A` | M | empty line, `TOO LONG PARAMETER` (error 44) |
| V14 | `LIST-FILES ,,,` | M | lists the user's files (none here); the rest of the line is not read |
| V15 | `LIST-FIL` answered with `LI-FI ,,` | M | the answer line is read as the parameters: name `LI-FI`, output file empty; no files listed |
| V30 | `CREATE-FILE PRB1,5` | M | contiguous file of 5 pages |
| V31 | `CREATE-FILE PRB2 ,5` | M | **0-page (indexed) file**: the comma after the space starts an empty parameter (= 0); `5` is never read. CLPAR `045125`-`045204`, `045361` |
| V32 | `CREATE-FILE PRB3,5B` | M | contiguous, 5 pages (`B` suffix, `045367`) |
| V33 | `CREATE-FILE PRB4,9B` | M | empty line, `NOT OCTAL NUMBER` (24, `045550`-`045602`) |
| V34 | `CREATE-FILE PRB5,12X` | M | empty line, `NOT DECIMAL NUMBER` (23, `045513`-`045522`) |
| V35 | `CREATE-FILE PRB6,-3` | M | `CONTIGUOUS SPACE NOT AVAILABLE`: `-3` accepted as a number (`045476`, negated `045621`) |
| V36 | `FILE-STATISTICS PRB1,,` | M | the statistics; `,,` is file name then an empty output file = terminal |
| V50 | `CREATE-FILE X,` + CR in a MODE file | D | second parameter empty = 0, nothing asked (`046026`) |
| V51 | `CREATE-FILE X` + CR at the terminal, answered `5 7` | D | the answer holds the pages (5); `7` is never read |
| V52 | a file name with `_` | D | 21 ILLEGAL CHARACTER IN PARAMETER (`045324` path, `SF`) |
| V53 | a file name with `"` | D | allowed by `SF` (`045306`) |
| V54 | 81 characters then CR as a parameter | D | 81 kept, the CR thrown away (`045204`) - the read position passes the line end |
| V55 | `+5` as a CLPAR number | D | 23 or 24 (`+` is not a digit) |
| V56 | empty answer (RETURN) to a CLPAR question | D | empty parameter; a number is 0 (`046072`, `045361`) |
| V57 | MON-type command, number `12` without suffix | D | octal 12 = 10 when the prompt's second descriptor character is not `D` (`036012`, `036067`) |
| V58 | MON-type command, `19` | D | 337 NOT OCTAL NUMBER (`036240`) |
| V59 | MON-type command, `5X` | D | 174 ILLEGAL PARAMETER (`036157`-`036165`) |
| V60 | CC with any text | D | nothing read (`073527` EXIT) |

The probes were run with `lane2-commands.sh` command files (one line per row above, pattern `@`,
30 s); the transcripts were in a temporary folder and are not kept.

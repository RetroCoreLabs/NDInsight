# NOTIS-BG C04 terminal traffic, captured 2026-12-04

Raw bytes between NOTIS-BG C04 and a terminal, both directions, taken with RetroTerm's session log
(`LOGSTART format=hex`). `>>>` is terminal to machine, `<<<` is machine to terminal.

Machine: a test copy of the K-102 SINTRAN K image on RetroCore, with two fixes built in the same day
(terminal card 8-bit send/receive, and the telnet server passing bytes above 127). Terminal: RetroTerm as
TDV 2200, on SINTRAN terminal 8 (logical device 39), BG terminal type 100 (TDV 2200/9S 25 ND-NET).

| File | Line setting | What is in it |
|---|---|---|
| `bg-7bit-type100-start.hex.txt` | CNTREG 044005: 7 data bits + parity (the installed setting) | From answering the terminal type question (100) to the first menu. Screen was correct. |
| `bg-8bit-type100-session.hex.txt` | CNTREG 000005: 8 data bits, no parity | Login as SYSTEM, `@NOTIS-BG`, type 100, first menu, Archive, Fetch (drawer SINTRAN, folder NOTIS, document BG-EX01-EN-C04:CDBG, answered "No such file name"), then two tries of the EXIT key. |

Second run, later the same day (same machine set-up, logged in as user NOTIS, the path that works):

| File | Line setting | What is in it |
|---|---|---|
| `bg-7bit-type100-fetch-as-notis.hex.txt` | 7 bits + parity | Login NOTIS, `@NOTIS-BG`, type 100, Archive, Fetch of chart `BG-EX01-EN-C04:CDBG` and data `BG-EX02-EN-C04:DABG` (drawer SINTRAN, folder NOTIS), SHIFT+PRINT as `ESC [ 45 _` (answer: "This terminal has no graphic option"), END as `ESC [ 48 _` (BG exits), logout. |
| `bg-8bit-type100-chart-as-notis.hex.txt` | 8 bits, no parity | The same steps. SHIFT+PRINT sent as the single byte `A2` (answer: the same "no graphic option" message), END sent as the single byte `A3` (BG exits). The pauses after the later `A2` bytes and after `A3` are the debugger holding the machine, not BG. |

## Results of the second run

- **The 8-bit line does NOT make BG draw.** SHIFT+PRINT gives "This terminal has no graphic option. You may use
  PRINT but not SHIFT+PRINT" on the 8-bit line too. In the first run the message was never seen only because
  SHIFT+PRINT could not be pressed.
- **BG's own flags are all set on the 8-bit line.** Read from BG-UI0's data space with the machine stopped inside
  BG (word addresses from Ghidra, program `BG-UI0-EN-C04:PROG`): `c66b` = 1 (graphics allowed), `c66c` = 1
  (the 8-bit request, monitor call 336B function 12B, succeeded), `c66d` `c66e` `c66f` `c670` = 1 (the four table
  entries for this terminal are non-zero). On the 7-bit line `c66c` and `c66b` were 0 (measured earlier the same
  day). None of the five places in BG-UI0 that read `c66b` prints the message (`b30d` builds a status record,
  `be87` is the character input, `c46a` `cbde` `cbf2` `cc2e` re-apply the 8-bit setting). So the message is
  decided somewhere else, most likely in another of BG's eight program files. NOT found yet.
- **Function keys on the 8-bit line are ONE byte, the key code itself.** `A2` (162) is SHIFT+PRINT and `A3` (163)
  is END. These are the same numbers the screen library returns for `ESC [ 45 _` and `ESC [ 48 _` on a 7-bit line
  (see `Developer/Languages/Application/VTM-KEY-CODES.md`: 44 -> 161, 45 -> 162, 46 -> 191, 48 -> 163).
- **The field character:** the 7-bit line sends `1B 4E 38` (`ESC N 8`) per field position, more than 150 times on the Fetch
  screen; the 8-bit line sends `AA 38` in the same place. So `AA` is the 8-bit spelling of `ESC N`. RetroTerm's
  TDV 2200 draws `ESC N 8` correctly and `AA 38` as `ª8`.

## FOUND 2026-12-05: BG asks the terminal, and the terminal must answer

Read from the code of `BG-UI2-EN-C04:PROG` (loaded as segment `BGEN2C`, see BG's own load script
`BG-100-DUMP-C:MODE`), disassembled with `nd100-dis`. In these program files the code starts at file offset
0x200 (code word A is at 0x200 + 2A); in `BG-UI0` the data starts at file offset 0x1C200. Addresses below are
code word addresses in BG-UI2 unless a data address is named.

**How SHIFT+PRINT gets there.** In BG-UI0 the main loop jumps through a table at data address `3400`, indexed
by the action number. Action 14 (PRINT) goes to `03a8`, action 15 (SHIFT+PRINT) to `03ab`. Both are one call
through a link block that names another loaded program: PRINT = `BGEN2C` entry `36ee`, SHIFT+PRINT = `BGEN2C`
entry `2a54`.

**Where the message is chosen (`2da3`-`2dc7`).** Key code 162 (SHIFT+PRINT): BG loads the data word `d488`.
- `d488` = 1: message 14, "This terminal has no graphic option. You may use PRINT but not SHIFT+PRINT".
- `d488` = 2: message 15, "Unknown graphic terminal. You may continue but the result is unpredictable".
- anything else: it goes on to draw.

**Who sets `d488` (routine at `2571`).** It takes the terminal type number (data word `3dd4`):
- 78 (Tektronix 4105) and 106 (Nokia ND-Display Terminal 301): `d488` = 0 at once.
- 53, 80, 83, 90, 93, 100, 103 (the TDV 2200 family): `d488` = 1 first. Then BG writes a string to the
  terminal, flushes, and polls for input up to 20 times with a pause between polls. If ANY input arrives,
  `d488` = 0. Then it reads the answer (buffer of 7 or 8 characters) and looks at its second character: `O`
  (4F) stores 116 as the terminal type, `W` (57) stores 106. If nothing arrives `d488` stays 1.
- 110 and 113 (TDV 1200): a similar branch at `2655`; another path stores 2.

**What BG writes.** The string is in BG-UI0's data at `d517`: `1F 1B 22 31 37 68`, that is the byte US and then
`ESC " 17 h`. The data that follows it there is `1B 51` (`ESC Q`), `1B 5B 36 78` (`ESC [ 6 x`, a report
request) and `1B 0C 18 00`.

**The capture agrees.** Both start-up captures show `1F 1B 22 31 37 68`, then nothing for 1.93 seconds
(18:38:36.349 to 18:38:38.282 on the 7-bit line; the same gap on the 8-bit line), then `1B 0C 18 00`. That
gap is the 20 polls. RetroTerm sent nothing back. This probe runs at program start, on the 7-bit line and on
the 8-bit line alike, and its result is kept for the session.

**So the reason for "no graphic option" is: the terminal does not answer `US ESC " 17 h`.** The 7-bit line
(error 356) is a separate matter; it turns BG's 8-bit flags off but it is not what prints this message.

**The real answer, read from the graphic option's firmware (2026-12-05).** ROM dumps of the TDV 2200/9 S
graphic option, U61 `067141` at 0000-1FFF and U53 `067142` at 2000-3FFF, a Z80 program (public GitHub
repository Supermagnum/Tandberg; disassembled with `z80dasm`). Read in order from the command reader:
- `0284`: after ESC the next character is fetched; `"` (22) goes to `0357`.
- `0357`: the parameters are read (routine `04ff`, numbers into `F07F`, `F081`, ...; the final character into
  `F07E`). Final `h` (68) goes to `0421`.
- `0421`: the first parameter must be 1 to 18; routine `1BA6` then jumps through the table that follows the
  call, using the parameter itself as the index (it doubles it and adds it to the table start). The table is
  `0454 046B 0483 048E 0454 04A3 12F2 045B 0455 04AE 04B1 04BC 04C7 04D2 2749 04DD 04E8 04F3`, so
  parameter 17 is the last entry, `04F3`.
- `04F3`: `call 080B` (sets a flag at `F059`), `ld hl,0EFE`, `call 079B`, `jp 0764`.
  `0EFE` is the text `TD720 FW067 V1.4 (C) Copyright Digital Engineering, Inc. 1984` (61 characters, then a
  zero byte). `079B` sends it character by character with `0C6A`. `0764` then sends the character in `F0A7`
  and the one in `F0A8`, each only if it is not FF.
- `00A2`-`00A9` (reset): `F0A7` = 0D, `F0A8` = FF. The `l` final (`03EB`) stores its two parameters there, so
  `ESC " a ; b l` changes these two end characters.
- `0C6A` writes the byte to port 40 (after waiting for bit 5 of port 20) and then waits a delay taken from
  `F0AA`. The answer to `ESC ENQ` (`07BA`) is sent with the same routine, so this is the path to the host.

**So a TDV 2200/9 S with the graphic option answers `ESC " 17 h` with
`TD720 FW067 V1.4 (C) Copyright Digital Engineering, Inc. 1984` followed by CR (0D)**, as long as the host has
not changed the end characters. A terminal without the option has no such board and sends nothing.
BG tests character 1 of a SECOND read of up to 7 bytes for `O` and `W`. GUESS, not validated: the first read
takes `TD720 `, so the second starts `FW...` and gives `W` (type 106). Needs a run on the machine.

Still NOT done: nobody has sent this answer to BG on a machine yet, so "BG then draws" is not seen.


## Dead ends (kept short so nobody repeats them)

Before the answer above was found, the message was hunted in `BG-UI0-EN-C04:PROG`. None of these is the cause:
`40ea` = 14/15 are ACTION numbers (PRINT, SHIFT+PRINT), not message numbers; the guard at `198c` (word `3dda`) is
the user-profile check behind message 52 "You are not authorized"; none of the 14 places that load 14 picks a
message; the readers of `c66b` do not print it. BG keeps code and data in separate address spaces (read data with
`dspace:0x...` in the debugger).

## What the bytes show (first run)

- **Start-up is the same on both lines except for ONE command.** Read byte by byte from both files, after the
  echo of `100`: `ESC Q`, mode list `30;7;80` reset (`l`), mode list `62;62` set (`h`), four strings
  `ESC P L10 ESC \` ... `L40`, then **mode 78**, then cursor home, the byte `1F`, `ESC " 17 h`, and
  `ESC 0C 18 00`.
  - 7-bit line: `1B 5B 37 38 6C` = `ESC [ 78 l`, mode 78 **reset**.
  - 8-bit line: `1B 5B 37 38 68` = `ESC [ 78 h`, mode 78 **set**.
  So mode 78 is how BG switches the terminal into its 8-bit way of talking. What the TDV manual calls mode 78
  has NOT been looked up yet. RetroTerm has no handler for it (`UNHANDLED` on the 8-bit run: "mode 78 set x1",
  "mode 30 reset x1"; `UNHANDLED` was not read on the 7-bit run).
- **7-bit line, after start-up:** every screen command starts with ESC `[` (`1B 5B`, 33 of them, no `9B`), and
  the screen is cleared with `ESC [ 2 J`.
- **8-bit line, after start-up:** every screen command starts with the one byte `9B` (153 of them; the only
  `1B 5B` is the mode 78 command itself). Where the 7-bit run sent `ESC [ 2 J`, this run sent the single byte
  `19`. Single bytes `04` and `07` also appear between commands. RetroTerm's TDV 2200 acted on the `9B`
  commands; the menu was drawn correctly.
- **8-bit line, input fields:** each field position is sent as the two bytes `AA 38`. RetroTerm showed them
  as the text `ª8`. What a real TDV 2200 does with `AA 38` is NOT known; the same screen has not been captured
  on the 7-bit line yet, so there is nothing to compare with.
- **8-bit line, EXIT key:** RetroTerm sent `1B 5B 34 38 5F` (ESC `[48_`); BG did not take it as EXIT. The same
  key as `9B 34 38 5F` made BG ring the bell (`07`) three times. What a real TDV sends for a function key on an
  8-bit line is NOT known.
- **`ESC " 17 h`** is sent on both lines. It is the identify request (see "FOUND 2026-12-05" above).

## Line drop (TCP connection closed), measured in the same run

| Line | What was running on terminal 8 | After the drop |
|---|---|---|
| 7-bit | the `@` prompt, logged in as SYSTEM | logged out; the next connection got `ENTER` |
| 7-bit | SINTRAN-SERVICE at its `*` prompt | logged out |
| 7-bit | NOTIS-BG at its first menu | BG still running; the next connection landed in it |

With BG running, the terminal's live data field read FLAGB = 000000 and DFLAG = 020001 (octal): bit 0 echo and
bit 15 octal = inhibit escape (`5IESC`). FLAGB bit 0 (terminal line report, `5TLREP`) was NOT set. So BG blocks
escape; the exact path in SINTRAN from "carrier missing" to "stop the program" has not been traced.

## Not captured yet

- A chart being drawn. Needs a RetroTerm that answers the identify request first.
- The TPE terminal test programs.

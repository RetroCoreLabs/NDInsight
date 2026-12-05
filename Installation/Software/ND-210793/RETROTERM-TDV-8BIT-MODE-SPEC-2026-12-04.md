# NOTIS-BG on a TDV 2200: what RetroTerm must do (spec for the RetroTerm session)

Written 2026-12-04 from a capture of NOTIS-BG C04 on SINTRAN III K (RetroCore, K-102 image) and from the
terminal table file DDBTABLES-G06:VTM. Every statement carries one of three marks:

- **[WIRE]** read byte by byte from a capture in [captures/2026-12-04](captures/2026-12-04/README.md).
- **[TABLE]** read from DDBTABLES-G06 as decoded in the RetroTerm repository
  (`docs/spec/SINTRAN-TERMINAL-TYPES/terminal-types.json`, type 100, the `raw_hex` of blocks 0-3), by comparing
  the same position in a 7-bit block and an 8-bit block. The table's inner layout is NOT decoded there
  ("meaning of the contents not known"), so a [TABLE] statement is a reading by position, not a proof.
- **[OPEN]** not known. Nothing in this document may be implemented from an [OPEN] line.

Related RetroTerm items: BUGS.md B44 (modes 30 and 78), and section 12.2 of
`docs/TDV-MODES-AND-REPORTS-FROM-THE-MANUALS.md` (the start text is SINTRAN's own, from the table).

## 0. Start here (added 2026-12-05)

Two separate things stop NOTIS-BG from drawing on RetroTerm. Do them in this order.

1. **The terminal must answer BG's question.** At start-up BG sends `1F 1B 22 31 37 68` (US, `ESC " 17 h`) and
   waits about 2 seconds. A real TDV 2200/9 S with the graphic option answers with
   `TD720 FW067 V1.4 (C) Copyright Digital Engineering, Inc. 1984` and CR. RetroTerm sends nothing, so BG says
   "This terminal has no graphic option". This is the cause of that message, on a 7-bit and an 8-bit line alike.
   Section 8b has the details and the test data.
2. **The 8-bit way of talking (mode 78).** Only matters once the SINTRAN line is set to 8 bits: one-byte command
   start `9B`, field character `AA 38`, function keys as one byte. Sections 1 to 8.

Section 6 says what the 8-bit line does on the SINTRAN side. An earlier version of this file said the 8-bit line
made the message go away; that was wrong and is corrected there.

What has NOT been seen yet: BG drawing a chart. Nobody has run BG against a terminal that answers, so the
drawing commands BG sends are still not captured.

## 1. The short version

A SINTRAN terminal line is either 7-bit or 8-bit (control word of the line, bits 11-12; see section 6).
SINTRAN's screen library picks a different version of the terminal table for each:

| Line | Table block of type 100 | Last command of the start text | Commands after that |
|---|---|---|---|
| 7 bits | 0 or 1 | `ESC [ 78 l` (mode 78 reset) | `ESC [` ..., `ESC N x`, `ESC [ nn _` keys |
| 8 bits | 2 or 3 | `ESC [ 78 h` (mode 78 set) | `9B` ..., `AA x`, one-byte keys above 127 |

[WIRE] for the last-command and `9B` columns, [TABLE] for the block numbers and the key column.

RetroTerm today (1.10.26.11) acts on `9B` as CSI in TDV 2200 mode, but has no handler for mode 78, shows
`AA 38` as the two characters `ª8`, and sends function keys in the 7-bit form, which NOTIS-BG does not accept
on an 8-bit line.

**Answer to the open question in section 12.2 of the RetroTerm document** ("which of type 100's four blocks
SINTRAN uses for a given line"): it follows the line's character length. Same machine, same terminal type 100,
same program; only the line's control word changed between the two captures (044005 octal = 7 bits + parity,
000005 = 8 bits). [WIRE]

## 2. Start text, both lines, byte for byte [WIRE]

Sent by the machine right after the terminal type is known (here: after the answer `100` to BG's question).

| # | 7-bit line | 8-bit line | Reading |
|---|---|---|---|
| 1 | `1B 51` | `1B 51` | `ESC Q` |
| 2 | `1B 5B 33 30 3B 37 3B 38 30 6C` | `9B 33 30 3B 37 3B 38 30 6C` | CSI `30;7;80 l` |
| 3 | `1B 5B 36 32 3B 36 32 68` | `9B 36 32 3B 36 32 68` | CSI `62;62 h` |
| 4 | `1B 50 4C 31 30 1B 5C` | the same | `ESC P L10 ESC \` |
| 5 | `1B 50 4C 32 30 1B 5C` | the same | `ESC P L20 ESC \` |
| 6 | `1B 50 4C 33 30 1B 5C` | the same | `ESC P L30 ESC \` |
| 7 | `1B 50 4C 34 30 1B 5C` | the same | `ESC P L40 ESC \` |
| 8 | `1B 5B 37 38 6C` | `1B 5B 37 38 68` | `ESC [ 78 l` / `ESC [ 78 h`. Note: 7-bit form on BOTH lines |
| 9 | `1B 5B 31 3B 31 48` | `9B 3B 48` | cursor home |
| 10 | `1F` | `1F` | the byte US |
| 11 | `1B 22 31 37 68` | `1B 22 31 37 68` | `ESC " 17 h` (ND graphics: show the graphics plane) |
| 12 | `1B 0C 18 00` | `1B 0C 18 00` | about 2 seconds later. Meaning [OPEN] |

Rows 1-8 are the table's start text (53 bytes in the 7-bit block, 51 in the 8-bit block). [TABLE] agrees with
[WIRE] for both.

## 3. After the start text [WIRE]

| Thing | 7-bit line | 8-bit line |
|---|---|---|
| Command start | `1B 5B` (33 times in the capture, never `9B`) | `9B` (153 times; `1B 5B` only in row 8 above) |
| Clear screen at program start | `1B 5B 32 4A` then `1B 5B 31 3B 31 48` | the single byte `19`, then `9B 3B 48` |
| Empty parameter | written out: `1;1H`, `2;1H` | left out: `;H`, `2H` |
| Rendition | `1B 5B 32 3B 37 6D`, `1B 5B 30 6D` | `9B 32 3B 37 6D`, `9B 30 6D` |
| Erase in line | `1B 5B 30 4B`, `1B 5B 32 4B` | `9B 30 4B` |
| Input field position (Archive, Fetch screen) | not captured [OPEN] | `AA 38`, once per position |
| Single bytes between commands | - | `04`, `07` (bell), `19` |

RetroTerm drew the 8-bit menu screen correctly. It drew each `AA 38` as `ª8`.

## 4. The 8-bit spellings, read from the table [TABLE]

Blocks 0/1 (7-bit) and 2/3 (8-bit) of type 100 hold lists with the same shape. Position by position:

| 7-bit block | 8-bit block | Note |
|---|---|---|
| `1B 4E` (ESC N) | `AA` | so `AA 38` is the 8-bit spelling of `ESC N 8` |
| `1B 4F` (ESC O) | `AC` | |
| `1B 5B` (ESC [) | `9B` | agrees with [WIRE] |
| `1B 5B .. 4A`, `.. 4B`, `.. 69`, `.. 6D` | `9B .. 4A`, `.. 4B`, `.. 69`, `.. 6D` | |
| `1B 41`, `1B 42`, `1B 43`, `1B 44`, ... up to `1B 4C` in block 1 | `AE`, `AF`, `B0`, `B1`, ... up to `B9` | one byte for each `ESC letter` |
| key patterns `1B 5B <two digits> 5F` (`ESC [ nn _`) | single bytes in ranges, among them `F0`-`FE`, `84`, `86`-`88`, `8B`-`8C`, `92`, `95`, `98`, `9C`, `AB`, `C1`-`C2`, `C7`-`C8`, `CB`-`CC`, `CE`, `D5`-`D6`, `D9`-`DD`, `E9`-`EA`, `ED`-`EE` | a function key is ONE byte above 127 on an 8-bit line |
| type word `EC64` | type word `E864` | one flag bit differs between the 7-bit and 8-bit blocks |
| header word after the size: `007F` | `00FF` | reads like a character mask: 7 bits / 8 bits |

Not `ISO 2022`: there `ESC N` would be `8E` and `ESC O` `8F`. The table says `AA` and `AC`.

[OPEN] Which single byte is which key (EXIT, PRINT, SHIFT+PRINT, HELP, the arrows). The table has it, but its
key part is not decoded. Until it is, RetroTerm cannot send a correct function key on an 8-bit line.

## 4b. Proved on the machine after this was first written [WIRE]

- `AA 38` = `ESC N 8`: the 7-bit line sends `1B 4E 38` per field position on the Fetch screen (more than 150 times in
  `bg-7bit-type100-fetch-as-notis.hex.txt`), the 8-bit line sends `AA 38` in the same place. No longer a table
  reading.
- **A function key on the 8-bit line is the key code itself, as one byte.** Sent `A2`: BG treated it as
  SHIFT+PRINT. Sent `A3`: BG exited (END). 162 and 163 are the codes the screen library gives for `ESC [ 45 _`
  and `ESC [ 48 _` on a 7-bit line. The 7-bit table has a list indexed by the number `n` of `ESC [ n _` that
  holds exactly those codes (checked against 25 measured pairs, n = 30 to 58); so for RetroTerm the rule is:
  in the 8-bit state, a key that would send `ESC [ n _` sends the single byte `code(n)` from that list.
  Only `A2` and `A3` are proved on the wire; the rest follows from the list and should be spot-checked.
- The list, for n = 30 to 55, from block 0 of type 100 (hex): `D8 D1 8B 98 C2 92 CE 86 19 D6 09 CB 1F 9F A1 A2 BF
  A5 A3 A4 84 C1 8C C7 0E 95`. Note n = 42 (FUNK) reads `1F` here while 174 was measured for it on type 53;
  FUNK is a prefix key and is not settled.

## 5. What was tried with keys [WIRE]

On the 8-bit line, in NOTIS-BG's menu:

| Sent | BG's reaction |
|---|---|
| `1B 5B 34 38 5F` (RetroTerm's EXIT key, `ESC [ 48 _`) | not EXIT; the menu moved to "Services" |
| `9B 34 38 5F` | three bells (`07`), no EXIT |

On the 7-bit line the same `ESC [ 48 _` is EXIT (used many times the same day).

## 6. What decides 7-bit or 8-bit on the SINTRAN side (measured the same day)

- The line's start value of the terminal card's control word (data field word CNTREG, bits 11-12: `00` = 8
  data bits, `01` = 7; bit 14 = parity; ND-06.016.01). Set with SINTRAN-SERVICE,
  `*CHANGE-DATAFIELD <line>,I,N,Y,Y` then `CNTREG/`; it takes effect at the next start of SINTRAN.
- With 8 bits there, SINTRAN sets the flag `58BIT` (bit 5) in the line's TINFO word by itself at start-up
  (read back as 000040).
- NOTIS-BG asks for "8-bit unmodified input/output" (monitor call 336B, function 12B). On a 7-bit line that
  call fails with error 356. On an 8-bit line the call is accepted (BG's flag for it reads 1).
  **Correction:** BG says "This terminal has no graphic option" at SHIFT+PRINT on BOTH lines. The 8-bit line is
  needed (BG's flags only come on there) but it is not enough; what else BG wants is not found yet.
- A real "NOTIS terminal with graphic option" would therefore run with the 8-bit block, and its graphics
  (`ESC " ...` commands plus Tektronix-style vectors, as RetroTerm's `NorskDataGraphicsModule` assumes) arrive
  on an 8-bit line. No chart has been captured yet, so nothing is known about how the vector data is spelled
  on an 8-bit line. [OPEN]

## 7. What to build in RetroTerm, in order

1. **Mode 78 (plain form, `ESC [ 78 h` / `l`, also `9B 78 h` / `l`).** Name it by what the wire shows: "8-bit
   codes". No TDV manual held anywhere names it (B44), so the row's source is this capture and the table.
   - Set, proved on the wire: the machine then sends `AA 38` for a field position, and stops accepting
     `ESC [ nn _` as a function key.
   - Set, read from the table only: `AA x` stands for `ESC N x`, `AC x` for `ESC O x`, `AE`-`B9` for
     `ESC A`-`ESC L`. The table does not say which of these the terminal RECEIVES and which it SENDS (some may
     be key codes, some screen codes). Implement `AA x` on receive now (it is on the wire); hold the others
     until the table's layout is decoded or a manual is found.
   - Reset: back to the 7-bit spellings.
   - `9B` as CSI must keep working in both states (row 2 of section 2 arrives BEFORE mode 78 is set).
2. **The single byte `19` clears the screen** in the 8-bit state, where the 7-bit state got `ESC [ 2 J`.
   Whether `19` also homes the cursor is [OPEN]: BG sends `9B 3B 48` right after it.
3. **Function keys as single bytes** in the 8-bit state: blocked on the key table decode (section 4, [OPEN]).
4. **Mode 30** stays as it is (counted, does nothing): still no source.

## 8. Test data for RetroTerm unit tests

Use the bytes of the capture files directly; both are plain hex logs with a direction mark per line.

| Test | Feed (hex) | Expect |
|---|---|---|
| Start text, 7-bit | section 2, column 2, rows 1-11 | mode 78 reset; cursor at 1,1; graphics plane visible; nothing shown as text |
| Start text, 8-bit | section 2, column 3, rows 1-11 | mode 78 set; cursor at 1,1; graphics plane visible; nothing shown as text |
| Menu line, 8-bit | `19 9B 3B 48` + `BG: Create  Work-area  Archive  Services` + `9B 3B 34 31 48 9B 30 4B` | screen cleared, text on line 1 from column 1, cursor at line 1 column 41 |
| Rendition, 8-bit | `9B 32 3B 37 6D` + ` Create ` + `9B 30 6D` | ` Create ` shown with rendition 2;7, then rendition off |
| Field, 8-bit, mode 78 set | `AA 38` | ONE character cell: the character `ESC N 8` gives on this terminal. Not `ª8` |
| Field, 8-bit, mode 78 reset | `AA 38` | [OPEN] what a TDV shows; do not pin |

The whole 8-bit session (`bg-8bit-type100-session.hex.txt`) is a good smoke test: after feeding every `<<<`
line, `UNHANDLED` should list only mode 30.

## 8b. The graphics probe: the terminal must ANSWER `US ESC " 17 h` (found 2026-12-05)

This is the reason NOTIS-BG says "This terminal has no graphic option" on RetroTerm, on a 7-bit line and on an
8-bit line alike. Source: the code of `BG-UI2-EN-C04:PROG` and BG-UI0's data, plus the captures. Details and
addresses: [captures/2026-12-04/README.md](captures/2026-12-04/README.md), section "FOUND 2026-12-05".

- At program start, for terminal types 53, 80, 83, 90, 93, 100 and 103, BG writes `1F 1B 22 31 37 68`
  (the byte US, then `ESC " 17 h`) and then polls for input up to 20 times. In both captures that is 1.93 to
  1.98 seconds of silence before BG goes on with `1B 0C 18 00`. [WIRE] for the bytes and the gap, code for
  the loop.
- If ANY input arrives in that time BG treats the terminal as a graphic terminal. It then reads the answer
  (a buffer of 7 or 8 characters) and tests its SECOND character: `O` (4F) makes BG use terminal type 116,
  `W` (57) makes it use type 106 (Nokia ND-Display Terminal 301). Any other answer keeps the type. Code only;
  not tried on a machine.
- If nothing arrives BG stores "no graphic option" for the whole session and SHIFT+PRINT only prints the
  message.
- Types 78 (Tektronix 4105) and 106 are taken as graphic terminals without any question.

For RetroTerm:
- Today `ESC " 17 h` is handled as "show the graphics plane" and nothing is sent back
  (`NorskDataGraphicsModule`, mode 17). For BG the same sequence is also the question "do you have the
  graphic option".
- **What the real graphic option sends back (read from its firmware, U61/U53, Z80, the ROM set of RetroTerm
  BUGS.md B58):** `ESC " 17 h` sends the text
  `TD720 FW067 V1.4 (C) Copyright Digital Engineering, Inc. 1984` (61 characters) and then the first end
  character, which is CR (0D) after reset; the second end character is off (FF) after reset. `ESC " a ; b l`
  sets the two end characters (FF = send none). The step-by-step reading with addresses is in
  [captures/2026-12-04/README.md](captures/2026-12-04/README.md).
- So in that firmware `ESC " 17 h` is "send your identification", NOT "show the graphics plane" as
  `NorskDataGraphicsModule` has it today. The firmware's `h` table has 18 entries (parameter 1 to 17 plus
  an unused first one); each should be read from the ROM before RetroTerm's mode list is trusted.
- A setting "ND graphic option: off / on" belongs with it, because a TDV 2200 without the option has no such
  board and stays silent.
- Not seen yet: BG drawing after it got this answer.

Test data: feed `1F 1B 22 31 37 68`; expect on the send side, within 2 seconds, the 61 characters of the
text above and then `0D`. After `ESC " 10 ; 255 l` and the same request: the text, then `0A`, nothing more.

## 9. Still to do on the NDInsight side

- Capture the Fetch screen on the 7-bit line, to see the 7-bit spelling of the field character and confirm
  `ESC N 8`.
- Decode the key part of the table (or find the 8-bit key codes in a TDV manual) so that EXIT and SHIFT+PRINT
  can be sent as raw bytes and a chart captured.
- Capture a chart, and the TPE terminal test programs.

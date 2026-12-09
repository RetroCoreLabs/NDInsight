# EDIT `026060` (and MONED `026056`) - the terminal line editor (S3IMED)

Marks and conventions: `FRAMES.md`. All numbers octal; bit numbers decimal. Labels from
`041-S3IMED.symbols.txt` [label]. Disassembly: `re/segments-ref/041-S3IMED/041-S3IMED.asm`.

**This is the routine that reads a command line at the terminal.** GCOM calls it when B-103 = 0
(`GCOM.md`). It edits the new line (base B-143 = 144744, position B-145) against the **old line**
(base B-142 = 145116, position B-144), which is the previous line.

## 1. Start [byte]

```
026056 MONED: SAT 1 ; JMP 2          026060 EDIT: SAT 0
026061  3ENTE
026063  B-175 := T                    ; 1 = MONED, 0 = EDIT
026064  B-177 := 026124               ; the loop address (pool 026152); every key handler ends JMP I ,B -177
026066  B-142 := 145116 (pool 026153) ; old line
026070  B-143 := 144744 (pool 026154) ; new line
026072  if B-175 != 0 and A != 0 :     ; MONED with an address in A
            L := A ; A := 1 ; MON 4 ; MON 3 ; JUMP to ETCI 027127 (pool 026155)  ; [effect not read further]
026103  B-32 := 0                     ; insert mode off
026104  A := 1 ; MON 4 (BRKM) ; MON 3 (ECHOM)   ; the A given to MON 3 is what MON 4 left [not known]
026107  B-145 := 0 ; B-144 := 0
026111  repeat c := CREAD() ; OWRIT(c) until c == 015   ; the last new line becomes the old line
026117  B-145 := 0 ; B-144 := 0 ; JMP I ,B -177          ; -> the loop
```

## 2. The loop `026124` [byte]

```
026124  c := ETCI() ; B-200 := c           ; ETCI.md: upper case, CR prints CR LF
026126  if c == 177 (DEL) : c := 1          ; DEL is CTRL-A
026132  if c < 040 :
            X := M[026016 + c]   (read with the PTM bit cleared; pool 026161 = 026016)
            if X != 0 : JUMP X             ; every entry is non-zero
026143  CWRIT(c)                           ; any other character is stored at B-145++
026144  if B-32 == 0 : GETOL()             ; overwrite mode: the old-line position moves on by one
026147  goto 026124
026150  end of line: B-41 := 0 ; 3LEAV
```

The table is read through the other page table (`BSET ZRO SSPTM` at `026135`), so it can differ at run
time from the carve [inferred]; the carve's words are below.

## 3. The control keys - table `026016`-`026055` [byte for every row]

Helpers: CREAD `027222` new[B-145++]; OREAD `027227` old[B-144++]; CWRIT `027245` new[B-145++] := c;
OWRIT `027252`; BACK `027314` B-145 -= 1 if not 0; GETOL `026677` OREAD but stays on the CR;
SRCHO `026711` search the old line from B-144 for B-200 (not found, or past index 150: BELL);
VDUTT `026655` A := 1 when bits 13 and 14 of terminal word -17 are both set (a display terminal
[inferred]); VDUBS `026667` prints BS SP BS; TCO `026777` prints A; CRLF `026750`; BELL `026122`
prints 007 and goes back to the loop.

| Key | Code | Entry | What it does |
|---|---|---|---|
| NUL | 000 | `026124` | ignored |
| CTRL-A, DEL | 001, 177 | `026164` | nothing typed: BELL. Else BACK one; display: BS SP BS, else print `^` (136). The old-line position does not move back |
| CTRL-B | 002 | `026434` | c := GETOL; c = CR: BELL; else print `%` (045): one old character skipped |
| CTRL-C | 003 | `026176` | c := GETOL; c = CR: BELL; else store and print c: one old character copied |
| CTRL-D | 004 | `026205` | copy and print the rest of the old line; at its CR store CR, print CR LF, **end the line** |
| CTRL-E | 005 | `026216` | insert mode on (print `<`) / off (print `>`), B-32 |
| CTRL-F | 006 | `026230` | copy the rest of the old line with its CR, **nothing printed**, end the line |
| CTRL-G | 007 | `026122` | BELL |
| CTRL-H | 010 | `026237` | old position on its CR: BELL. Else copy and print the rest of the old line, not its CR; the line goes on |
| TAB | 011 | `026255` | to the next tab stop: table at `026003` (read with PTM cleared) = 10, 16, 36, 50, 62, 74, 106, 120, 0. First stop with stop-1 > B-145; none: BELL. For each column: GETOL, store and print a space |
| LF | 012 | `026124` | ignored |
| CTRL-K | 013 | `026360` | same as CTRL-Q |
| CTRL-L | 014 | `026303` | store 014, print CR LF, store CR, end the line |
| CR | 015 | `026306` | store CR, end the line (the CR LF echo is ETCI's) |
| CTRL-N | 016 | `026122` | BELL |
| CTRL-O | 017 | `026311` | read a character x; not in the rest of the old line: BELL; else copy and print the old line up to, **not including**, x |
| CTRL-P | 020 | `026342` | read x; not found: BELL; else skip the old line up to, not including, x, printing `%` per character |
| CTRL-Q | 021 | `026360` | delete the whole new line: B-144 := 0; nothing typed: BELL. Display: BS SP BS per character. Else print `_` (137) and CR LF |
| CTRL-R | 022 | `026402` | print LF, the rest of the old line (from B-144 to its CR), CR LF, then the new line so far |
| CTRL-S | 023 | `026434` | same as CTRL-B |
| CTRL-T | 024 | `026443` | print CR LF, B-145 spaces, then as CTRL-R from the old line on (`026404`) |
| CTRL-U | 025 | `026456` | copy and print the old line up to the next tab stop (stops as TAB); old CR first: BELL |
| CTRL-V | 026 | `026522` | read x and store it as it is; x < 040 is printed `&` and x+100, else printed |
| CTRL-W | 027 | `026540` | nothing typed: BELL. Delete back over spaces, then over the word to the space before it (the space stays). Display: BS SP BS each; else one `\` (134) at the end |
| CTRL-X | 030 | `026576` | read x; not found: BELL; skip the old line up to and **including** x, `%` per character |
| CTRL-Y | 031 | `026612` | copy the rest of the old line with its CR, print CR LF, insert mode off, then start again (`026107`): this line becomes the old line, the new line is empty |
| CTRL-Z | 032 | `026623` | read x; not found: BELL; copy and print the old line up to and **including** x |
| ESC, 034-037 | 033-037 | `026122` | BELL |

ESCAPE as the break key is not handled here: it is the terminal driver's (MON 4 break setting)
[inferred: EDIT has no other code for 033].

## 4. Line length [byte, from ITEM1]

CREAD and CWRIT (`027257`-`027313`) check the index against 150 (104 decimal): at 150 a message is
printed through B-35 and a CR is stored. So a terminal line holds at most 104 characters including
the CR. Which message [not read].

## 5. Inputs and outputs

- In: B-143/B-145 new line (last line still in it), B-142 old buffer, B-146 terminal.
- Out: the new line in 144744 ending with CR (or 014 CR for CTRL-L); the old line in 145116; B-145
  and B-144 are left as they are (GCOM sets B-145 := 0 after the call, `035642`).

## 6. Pseudo-C of the loop

```c
static const uint16_t keytab[32] = { /* 026016 */ };
void edit(int moned) {
    old = 0145116; new = 0144744; insert = 0;
    brkm(1); echom(/* A after brkm */);
    newpos = oldpos = 0;
    do { c = cread(); owrit(c); } while (c != 015);
    newpos = oldpos = 0;
    for (;;) {
        c = etci();
        if (c == 0177) c = 1;
        if (c < 040) { if (key_handler(c) == END) return; continue; }
        cwrit(c);
        if (!insert) getol();
    }
}
```

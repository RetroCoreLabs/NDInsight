# MON 205B DEBUG (SINTRAN III VSX/500 L07) - partial carve

Worker `DEBUG` 105075B in 025-S3IRPIT (MON-CALL-INDEX.md: MCTAB slot 006025B). Bytes:
`205B-Debug.ASM` in this folder, copied unchanged from `segments-ref/025-S3IRPIT/025-S3IRPIT.asm`.
Labels from `segments-ref/*/*.symbols.txt` (SYMBOL-1-LIST / SYMBOL-2-LIST); addresses are byte-read,
labels are not proven.

## Who calls it, with which function

`(SYSTEM)DEBUGGER:PROG` (root archive copy of 2026-12-09): the program image starts at file byte 1000B.
Words 0-6: `JMP 4` ... `4: SAA 0`, `5: MON 205`, `6: JMP 36`. The function code is the caller's T, not A
(measured, below); DEBUGGER's T at P=5 was 0 on lane 2, so the call asks for **function 0**. Other calls in the same file use `SAA 6` before `MON 205` (words 11B, 21B).
F32-MAC-1628C:BPUN: see the section on it below (it does not make the call).

## Dispatcher 105075B

| Address | Word | Step |
|---|---|---|
| 105075 | JPL I (105125) | calls 374B (`GET0` in SYMBOL-1-LIST); what it does: not read |
| 105076-105077 | SAA 4, 150307 | not decoded |
| 105100 | LDA ,B 11 | A = word 11 off B = the caller's saved T, the function code (measured, below) |
| 105101-105103 | SAT 17; SKP IF DT MGRE SA; JMP I (105126) | function above 17B goes to 106407B |
| 105104 | RADD SA DP | jump to 105105B + function |

Jump table 105105B-105124B through the cells 105127B-105144B:

| Function | Body | Function | Body |
|---|---|---|---|
| 0 | 106151 | 10 | 105665 |
| 1 | 106267 | 11 | 105655 |
| 2 | 105340 | 12 | 105534 |
| 3 | 105150 | 13 | 106407 (exit) |
| 4 | 105150 | 14 | 106407 (exit) |
| 5 | 106257 | 15 | 104514 |
| 6 | 105506 | 16 | 104512 |
| 7 | 105330 | 17 | 105754 |

## Function 0 body 106151B (read word by word; pointer cells resolved by P + displacement)

1. Search `DBGPR` (114064B, indexed 1..`MXSDB` = word at 5114B) for the entry equal to `RTREF` (word at
   4007B, the running RT program). Found: go to step 3.
2. Not found: search again for an entry equal to 0; store `RTREF` there. Table full: exit 106407B.
3. With SSPTM cleared: `CUIDX` (104355B) = X.
4. T = 1062B + X (the constant 1062B is the word in 106244B; `SSSEG`/`SGNUM` in SYMBOL-2-LIST);
   call `MTOMA` 4735B with it (not read).
5. With SSPTM cleared: word 104366B+X = T, word 104426B+X = 0.
6. X = T * 10B + `SEGST` (word at 4321B); A = physical word 3 of (T = word at 4320B `SEGTB`, X)
   (`LDATX 3`); T = 400B if A = 200B, else 200B.
7. A = word 21B of the RT description at `RTREF`; with SSPTM cleared: 104356B+`CUIDX` = A,
   104416B+`CUIDX` = T.
8. `MIN ,B 7` (the saved P raised by one: the return is P+2, measured below),
   then 144400B (not decoded), then exit through 106407B -> word 106414B = 5003B.

## Measured on lane 2 (round 28, 2026-12-13)

SINTRAN III VSX/500 L on nd100x (the nd-lang lane-2 pack ND5000.IMG, a private copy), DEBUGGER:PROG of the
root archive put on user SYSTEM, started at @ as SYSTEM. DAP breakpoints, condition `PIL == 1` (and
`(PCR & 074000) == 040000` at 105075B). Done by an AI session; no real ND hardware.

| Stop | What was read |
|---|---|
| 105075B (entry) | A 0, T 0, D 124B, L 1027B, X 066302B, B 0; PCR 041606B, PVL 2 |
| 105100B (after GET0) | B 066302B (the X of the entry). Words at B: 053622 023337 066302 0 0 0 0 **6** 24 **0** 0 124 1027 44 201 |
| 106407B (exit) | the same words, except B+7 now **7**; A 0, T 400B, X 1 |
| console | `ERROR 14 AT 7; OUTSIDE SEGMENT BOUNDS`, `PAGE NO.: 100`; error device `BAK01.7B`, page number 100B |

So, read from the run:

- **B points at the caller's saved registers**: B+7 = P (6, the word after the MON at 5), B+10 = X (24B),
  B+11 = T, B+12 = A, B+13 = D (124B), B+14 = L (1027B), as the symbols `ZPREG` 7, `ZXREG` 10, `ZTREG` 11,
  `ZAREG` 12, `ZBREG` 16 (SYMBOL-1-LIST) say. B+1 = 023337B = the word `RTREF` (4007B) held at that stop.
- **The function code is the caller's T** (`LDA ,B 11` = ZTREG), not A. DEBUGGER sets only A (`SAA 0`); its
  T was 0 when it reached the call. This also fits the older probes (nd-lang
  `moncall-331b-205b-nd100-2026-12-10.md` section 2): T 0 faulted at the MON + 2, T 3 at the MON + 1, T 374B
  (above 17B) came back at P+1 with no fault.
- **Function 0 returns at P+2**: `MIN ,B 7` raised the saved P from 6 to 7. No other saved register changed.
- **ERROR 14 comes after the call, at the return address.** At a stop on P = 7 (level 1, PCR 004204B) the
  instruction page table gave no word for addresses 0-37B (the debugger's read failed), and SINTRAN then
  printed ERROR 14 AT 7 with page 100B: page table 1, page 0 (100B = page table * 100B + page). The program
  had run its words 0-5 from that page before the call. That the call itself changed what the program's
  segments cover is what the probes above say (no fault when the function is out of range); HOW it does that
  (the words 104356B-104426B + CUIDX it writes, step 5-7) was not followed. The page table and the
  segment table entry before the call were not read (the DAP connection could not be opened a second time).

## F32-MAC-1628C:BPUN does not make this call

Its preamble is the same paper-tape bootstrap as MAC-1415C's (`164316/146101 ... 125001 000000 164316`, read
with the parity bit taken off), so S3CP's LOAD-BINARY starts it at 0 (nd-lang `bpun-start-s98-2026-12-13.md`
section 3), while its block lies at 145000B-177777B. The word 153205B (MON 205) is at no byte offset of the
file. The MON 205B reported at P=5 for it (sintranx round 7, and ERROR 14 AT 7 on lane 2) is therefore the
code that was in the terminal's memory at 0, which DEBUGGER's words 4-5 (`SAA 0`, `MON 205`) match; that it
was DEBUGGER's image in those two runs was NOT checked.

## Open (not read, not measured)

- 4735B (`MTOMA` / `M1MEX` in SYMBOL-1-LIST) is IOF, store T A D at 4732B-4734B and X at 4731B, X = (4007B)
  RTREF, swap A with word 14B of the RT description, then IRW 20 DP with 32034B, set PID bit 2, restore, ION,
  EXIT; what that hands over was not followed. 5003B (`MXRET`) not read past its first words.
- How function 0 takes page 0 out of the program's reach (see above), and the words 150307B, 144400B.
- Functions 1-17B.

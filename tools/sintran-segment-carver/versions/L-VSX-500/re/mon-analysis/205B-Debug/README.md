# MON 205B DEBUG (SINTRAN III VSX/500 L07) - partial carve

Worker `DEBUG` 105075B in 025-S3IRPIT (MON-CALL-INDEX.md: MCTAB slot 006025B). Bytes:
`205B-Debug.ASM` in this folder, copied unchanged from `segments-ref/025-S3IRPIT/025-S3IRPIT.asm`.
Labels from `segments-ref/*/*.symbols.txt` (SYMBOL-1-LIST / SYMBOL-2-LIST); addresses are byte-read,
labels are not proven.

## Who calls it, with which function

`(SYSTEM)DEBUGGER:PROG` (root archive copy of 2026-12-09): the program image starts at file byte 1000B.
Words 0-6: `JMP 4` ... `4: SAA 0`, `5: MON 205`, `6: JMP 36`. So the call at P=5 asks for
**function 0 (A = 0)**. Other calls in the same file use `SAA 6` before `MON 205` (words 11B, 21B).
F32-MAC-1628C:BPUN: not read (the 153205B word was not found at either byte alignment of the BPUN file;
its block format was not decoded).

## Dispatcher 105075B

| Address | Word | Step |
|---|---|---|
| 105075 | JPL I (105125) | calls 374B (`GET0` in SYMBOL-1-LIST); what it does: not read |
| 105076-105077 | SAA 4, 150307 | not decoded |
| 105100 | LDA ,B 11 | A = word 11 off B (the function code; which record B points at: not proven) |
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
8. `MIN ,B 7` (one word off B raised by one: if B+7 is the saved P, the return is P+2 - NOT PROVEN),
   then 144400B (not decoded), then exit through 106407B -> word 106414B = 5003B.

## Open (not read, not measured)

- 374B `GET0`, 4735B `MTOMA`, 5003B, and the words 150307B, 144400B.
- What record B points at (words 7 and 11).
- Where lane 2's `ERROR 14 AT 7; OUTSIDE SEGMENT BOUNDS, PAGE NO. 100` comes from. Step 4 touches the
  segment table, so the fault may follow from the segment the call sets up - NOT VALIDATED.
  Next step: a lane-2 run of DEBUGGER with a breakpoint at 105075B, registers and the segment table
  entry read before and after.
- Functions 1-17B.

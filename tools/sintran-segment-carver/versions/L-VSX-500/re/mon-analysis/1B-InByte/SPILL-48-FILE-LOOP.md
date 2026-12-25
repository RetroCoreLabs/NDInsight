# SPILL-48: the 1B loop at "Du må vente mens jeg åpner filene..." is a file read, not a terminal read

The case: on sintranx m8, SPILL-48 (user GAMES) sits at "Du må vente mens jeg åpner filene..."
and calls MON 1B about 78000 times. ndmonlib answers every one with error 3B. The log is WSL
`~/app-keep/sys-spill2-m8/SPILL-48-20261225-061757-T36-1.LOG`.

[V] = read in the log, the program or the code. [I] = read from the code, not measured.
[OPEN] = not known.

## What the log shows [V]

| Call | What |
|---|---|
| #115 | 50B opens `SPILL-BRUKSANV:DATA`, which is open file 101B |
| #116 | 50B opens `SPILL-HANGMAN:DATA`, which is open file 102B |
| #117 to about #22440 | MON 1B with **T=101B**: bytes of SPILL-BRUKSANV:DATA, each with the skip return. 75B (GetStartByte) is called on 101B now and then |
| from #22441 (first at log line 89812) | P+1 with A=3B, every call, until ESCAPE |

So the device is open file 101B, not the terminal. The file is 22314 bytes
(`~/sintranx-test/root/GAMES/SPILL-BRUKSANV.DATA.xat`), and the 3B answers start at its end. The
terminal no-wait path of 1B plays no part here.

## The program's call site (SPILL-48:PROG, loaded with file word 0 at 062400B) [V bytes]

The 1B wrapper at 137514-137530:
```
137522 MON 1
137523 JMP 137526        error:  137526 STA ,B -172 (error number kept); BSET ONE 170 DA (sets bit 15 of A); EXIT
137524 STZ ,B -172       ok:     EXIT with A = the byte
```

The caller at 133731-133763 (returns to 133735, the L the log shows):
```
133735 AND (133771 = 177B)        keep the low 7 bits
133740 SAA 12 ... FSB             compare with 12B (LF)
133752 counter ,B-157 + 1 when it was a LF; the loop runs while the counter is below 31B (133725-133730)
```

So the loop reads bytes until it has seen a number of LF bytes. It never looks at the error
word at ,B -172 [I, from the code; the floating-point compare was not followed word by word].
On an error, A is 100003B, and AND 177B turns that into 3. That is not 12B, so the loop goes on
for ever once the file has ended before enough LF bytes were read.

## What 3B means, and what SINTRAN would answer

- 3B is "END OF FILE". For an open disc file, 1B runs MCTAB[1B] = YFGET (026576B, 006-S3FS;
  README.md of this folder).
- That YFGET answers 3B at the end of a file was not read word by word [OPEN].
- The lane-2 rows in ndmonlib BUGS.md M18 cover 1B on the scratch file and on a file that is not
  open (124B), not the end of an open file [V].
- If SINTRAN also answers 3B there (expected [I]), real SINTRAN loops in the same place in the
  same way. The difference must then come before the loop: where the program starts reading
  (74B/75B) or how many LF bytes it wants.

## What would make the program move on

The loop ends only when it has counted the LF bytes it wants before the end of the file [I]. So
either:
1. on lane 2 it starts reading further back. The 75B answers (byte pointer) or the place it
   seeks to may differ. #21772 gave `A=0 D=052213B` on sintranx;
2. or the file on lane 2 differs (more lines); the bytes here are from the pack copy, 22314
   bytes;
3. or SINTRAN's 1B at the end of the file answers something other than 3B.

## For MON lane low's SPILL-48 row in boot 8a

Predicted [I]: if lane 2 also stops at "Du må vente mens jeg åpner filene...", the loop is the
program's own and sintranx is right.

If lane 2 moves on, the answers that matter, in order:
1. the 75B answers on file 101B;
2. any 74B (SetStartByte) calls;
3. what 1B answers on 101B after its last byte.
With the debugger: a breakpoint at 137522 (the MON 1) with T=101B. Count the calls and record
A and the return of the first one after the end of the file.

## Correction, 2026-12-25: the loop builds a page index of the file

The application lane counted 308 LF bytes in the file, so "fewer than 25 LF in the file" was
wrong. Read again in SPILL-48:PROG [V bytes; the meaning is I]:

- **Outer loop** (133712-133763): for page i = 0, 1, ... while i is below the word at ,B -162
  (loaded through ,B -163 at 133705):
  - first it calls the 75B (GetStartByte) wrapper at 137446 and keeps the byte pointer in a table
    entry at ,B -160 = 2*i + base;
  - then it runs the inner loop.
- **Inner loop** (133723-133755): it reads bytes with 1B until it has counted 30B (24) LF bytes;
  the counter starts at 1 and stops at 31B.

So each pass records where one 24-line page starts and skips 24 lines.

The log has 13 75B calls [V, counted]. 308 LF bytes make 12 full pages of 24 lines plus 20
lines. The 13th inner loop (the 13th page) reaches the end of the file before its 24th LF, and from
then on it gets 3B for ever.

What the program would need to move on is one of these [OPEN]:
- the page count at ,B -162 being 13 or less: where that number comes from was not read;
- the call mechanism stepping in on the error. Calls go through a run-time routine (pointer
  133767 = 137650), and whether it tests the error word ,B -172 after a call and jumps to an
  end-of-file label was not read.

If neither holds, real SINTRAN loops in the same place.

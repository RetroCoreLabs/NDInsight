# Starting a reentrant subsystem from @ (S3CP RECOVER 070213B, resident 014164B) - L07

Carve 2026-12-09, with measurements on lane 2 (SINTRAN III VSX/500 L on nd100x). All numbers octal. Marks as
in `../ITEM1-MAIN-COMMAND-LOOP.md`: **[byte]** read in the carved words, **[measured]** seen on lane 2,
**[not read]** not carved. The look-up before this point (the reentrant table 044002B, ABLOO, AMBIGUOUS
SUBSYSTEM, the file path) is in `../ITEM6-PROGRAM-START-RECOVER.md`.

Files read: `../../003-S3CP.dis` (S3CP, base 030000B) and `../../../resident/SINTRAN-DATA_commoncode.dis`
(the resident part, base 0). A pointer word is written "cell -> value": the P-relative cell and the word in it.

## 1. S3CP 070213B-070275B: after the class check passed [byte]

```
070213  A := M[145462] ; clear bits 6 and 2 ; M[145462] := A        (cell 070324 -> 145462)
070217  A := M[145602] ; clear bit 0        ; M[145602] := A        (cell 070325 -> 145602)
070222  call 021140 (resident, LAMDI)                               (cell 070326 -> 021140)
070223  if B-174 == 3 : call 070372 (S3CP)                          (cell 070327 -> 070372)
070230  X := B-172 (the table record found by ABLOO)
070231  T A D := record words 1, 2, 3   (LDF, PTM bit cleared: read through the other page table)
070234  if word 1 == 177777B : B-115 := word 2 ; B-114 := word 3
070242  A D := record words 0, 1       (PTM bit cleared)
070245  if B-174 == 2 : 070251 (another caller, not followed)
070264  A := M[144167] ; T := M[004325] (resident GNSRE)            (cells 070330, 070331)
        if A != T : back to 070161, the table walk again
070270  A := word 1
        if A == 177777B : jump 070002                               (cell 070333 -> 070002)
        else            : call 014164 with A = word 1               (cell 070334 -> 014164)
070275  jump 070374 (the program-file path) after 014164 returns    [what makes 014164 return: not read]
```

Record word 1 is passed to 014164 as the segment number. LIST-REENTRANT prints START, RESTART and SEGMENT for each
record; which of words 1-3 holds which of the three is [not read] beyond word 1 being the segment number passed on
(the "ND-500 STANDARD DOMAIN:" lines are the records whose word 1 is 177777B: they go to 070002B, [not read]).

## 2. Resident 021140B (LAMDI) [byte]

```
021140  A := M[145620] OR M[145621]          (cells 021151 -> 145620, 021152 -> 145621)
        if A != 0 : T := 14 ; MON 342 (UE LAMU function)
021145  A := M[021153] (113531B) ; MON 315 (MLAMU) ; MON 64 (ERMSG, A as the MON left it)
021150  EXIT
```

The program-file path calls it too (070417B: cell 070513 -> 021140), before MON 117 reads the :PROG header. So it
is the same step for both starts. What the LAMU words at 145620B/145621B are: [not read].

## 3. Resident 014164B: the reentrant start [byte as far as written]

```
014164  K := 1 (entry from 070274B; entry 014166 has K := 0, called from 070261B for B-174 == 2)
014167  D := L ; call through B-37 (the S3CP routine entry used by RECOVER too)
014171  T := B-117 ; call 004735
014173  B-137 := A (the segment number)
014175  A := M[014247] (144047B) ; MON 167 (REENT, AttachSegment)
014177  K == 1 :
014201    A := B-137 * 10B + M[004321] ; X := A ; T := M[004320]
014206    A D := physical words 2 and 3 of that entry (LDDTX 2: the segment table, 8 words an entry)
014207    A := A + D ; if A <= 200B (unsigned) : A := 004214 else A := 004414 ; M[145557] := A
014217    M[144330] := B-115
014222    M[144336] bit 0 := (M[145557] == 004414)
014234    M[145462]: bit 4 := bit 5, then bit 5 := 0
014241    jump 014121
014121  A := 0 ; MON 4 (BRKM) ; MON 3 (ECHOM) ; ...                    [not read further]
```

Resident 004735B [byte]: with the interrupt system off, X := the current RT description (M[004007]), word 14 of it
(ACT1S, the first active segment) is swapped with T, and A, D come back as they were. So 014164B sets ACT1S to
B-117 before MON 167. 004762B is the same for word 15 (ACT2S); 014164B does not call it.

MON 167 is AttachSegment (REENT) in the manual (ND-860228.2): "Attaches a reentrant segment to your two current
segments ... When written to, a page loses its reentrancy. It is stored on one of your current overlapping
segments." A = 144047B is the address of its parameter list; that the list's word is B-137 (the segment number) is
[not read]: 144047B and B-137 are both outside the carved words.

What 014121B does after MON 3, and where the program's P is set: [not read]. The program-file path reaches its
loader through resident 013637B / 013641B (070461B, 070454B), not through 014164B.

## 4. The class table 045503B

Read with the PTM bit cleared (070175B-070200B), so not the S3CP words at 045503B [byte]; its contents are
[not read]. Measured instead (section 5): a subsystem made by DUMP-PROGRAM-REENTRANT starts for user RONNY.

## 5. Measured on lane 2 (nd-lang `tools/image/lane2-commands/RSR.cmds`, probe REGSA)

nd-lang `docs/measurements/reentrant-subsystem-start-2026-12-09.md` section 5 has the transcript. REGSA prints X T A
D L B as it was started. Its :PROG header gives start 0B, restart 0B.

- `DUMP-PROGRAM-REENTRANT REGSUB (SYSTEM)PREGSA REGSG` lists REGSUB with START 0B, RESTART **0B**, segment 132B:
  the start and restart come from the :PROG header (the products, header 0B 1B, list 0B 1B).
- The registers at the start are the same for the subsystem and for the file: what the program before left. After
  PREGSA ended with X 11 T 22 A 44 D 33 L 64 B 55, both `REGSUB` and `PREGSA` started with exactly those. The first
  `REGSUB` after the DUMP-PROGRAM-REENTRANT line got 001130 000001 000001 000000 001133 000560, the first after
  RONNY logged in 000042 000001 000000 026125 027034 144200. So the start sets no register of its own.
- As RONNY: `REGSUB` and `REGS` start the subsystem; `(SYSTEM)PREGSA` runs the file. The class word of a subsystem
  DUMP-PROGRAM-REENTRANT made lets a user who is not SYSTEM start it.
- Text after the name (`REGSUB ABC,DEF`) changes nothing at the start.

## 6. Open

- 014121B on, and the point where the subsystem's P and page tables are set.
- The parameter list at 144047B; what MON 167 stores in the RT description (RSEGM) for a subsystem.
- The class word of BACKUP-SYSTEM-I and of a subsystem made by other means than DUMP-PROGRAM-REENTRANT.
- 070002B (word 1 = 177777B, the ND-500 standard domains) and the B-174 = 2 and 3 callers.

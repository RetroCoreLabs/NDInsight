# 323B (SPLRE) - what makes a call wait and run again (L07)

Carve of the path lane-2 call n90 took (ndmonlib BUGS M129, plan item P2-2), 2026-12-25.
Code: segment 025-S3IRPIT (`re/segments-ref/025-S3IRPIT/025-S3IRPIT.asm`) and the resident common code.
The executed path and register values come from the lane-2 trace ring `ring.1` of the
PG-BATCH-2-K66 boot (silent-lane evidence folder `.m2`), entries 56954-57149.
The trace ring shows A only, so X, T, D and B values below are read from the code, not measured,
unless marked "ring".

## Path of call n90

| Address | Code | What it does |
|---|---|---|
| 071066-071076 | SPLRE entry | keeps the old DFLAG at 071042, sets 5IESC (escape off) |
| 071105-071136 | | normal set-up; 071115 exit not taken; `JPL I 45` to 071607 |
| 071607-071612 | STA I 6; COPY SL DA; STA -54; JMP -40 | keeps A and the return address, goes to 071552 |
| 071552-071553 | STX I 46; JPL I 46 | calls 071633 |
| 071633-071637 | | keeps L, B, X |
| 071640 | LDX I 123 | X := (RTREF 004007), the running program's RT description |
| 071641-071642 | LDA 123; COPY SA DB | B := 042373 (pool 071764), the resource record |
| 071643 | JPL I 122 | call BRESE 010563 (reserve) |
| 071644 | JAP 7 | A >= 0 (got it): go on at 071653 |
| 071645 | JPL I 121 | A = -1 (busy, ring: A=177777): call 071717 |
| 071646-071651 | LDA ,X 1; BSET ONE 170; BSET ONE 100; STA ,X 1 | word 1 of the record in X: bits 15 and 8 set (ring: 000007 -> 100407) |
| 071701-071705 | B := (071627); LDA ,B 7; AAA -1; STA ,B 7 | saved P of the program 000304 -> 000303 (ring), so MON 323 runs again |
| 071706 | JMP I 66 | to 010335 (M61RE), never back to the restore at 071043 |

## BRESE 010563 - the resource test (resident, read in the code)

```
010563 LDA ,B 0        word 0 of the resource
010564 JAF 10          not 0 -> already reserved, go to 010574
010565-010573          free: link it into the program's reservation chain (RT word 20),
                       word 1 := X (owner), A := 0, return
010574 LDT ,B 1        owner
010575 SKP IF DX EQL ST
010576 JMP 3           owner is someone else -> 010601
010577 A := 0          owner is this program -> return 0
010601 SAA -1          busy -> return -1
```

So the 323B call waits when resource record 042373 is reserved by another RT program.
In call n90 the ring shows word 0 = 014541 and word 1 (the owner) = 014541 (A after `LDA ,B 1` at
071753). So the holder is the RT description at 014541B. Its program name was NOT read.

## 071717 - called when the resource is busy

- Keeps A := (address in pool 071763) at 071707 (ring: 023337) and X at 071712.
- Loops X = 0..7 over the table pointed to by pool 071767 (`MASSN` 004441), each non-zero entry a
  logical unit number (ring: 001100). LOGPH 010376 turns it into its datafield (ring: 031550). Word 1 of
  that datafield (its owner, ring: 014541) is compared with the word kept at 071707. In n90 no entry matched.
- After the loop: B := 042373, X := the word kept at 071712, and if word 1 of the resource equals X it
  goes to 071775 (pool; not followed). In n90 it did not, and it returned to 071646.
- GUESS, NOT VALIDATED: this is a deadlock check (does the holder wait for a device the caller holds).

## Bits 170 and 100 in ",X 1"

`BSET ONE 170 DA` sets bit 15, `BSET ONE 100 DA` sets bit 8, in word 1 of the record X points at when
071646 runs. Which record that is (the caller's RT description, or the resource) is NOT VALIDATED: the
ring has no X. If it is the RT description, word 1 is its status word, and the two bits mark it as
waiting (GUESS, NOT VALIDATED; the RT description layout was not read for these bits).

## Why escape stays off afterwards

The call leaves through M61RE with the program's P moved back onto the MON 323. The restore at 071043 is
never reached, so DFLAG keeps 5IESC set. The new call keeps "already off" at 071042 and its restore
leaves it off. That is the measured "295 sets, 45 clears".

## What a lane-2 watch must show to confirm this

1. An instruction breakpoint at 010563 with B = 042373: read words 0 and 1 of 042373 and X at every
   hit; at call n90 word 1 must be a different RT description from X (expected 014541).
2. Read the RT description at 014541 (its name words) to say which program holds the resource.
3. A physical write watch on word 1 of 042373, from the program's start: who reserves it (the write at
   010571 from BRESE, with that program's X) and who frees it.
4. At 071646 read X, to say which record gets bits 15 and 8.
5. After the M61RE exit: the stop when the program next runs at 000303, and the time the holder frees
   042373 (expected: the re-run call succeeds only after that).

## Not resolved

- What resource 042373 is (no symbol in the L07 list), and which program 014541 is.
- 071775 (deadlock found?) and M61RE 010335 beyond its first lines.

## Who 014541B is (from the carve, no run)

014541B is the RT description of **NKNAME**:
- symbol `NKNAM=014541` in `SYMBOLS/L07/SYMBOL-2-LIST.SYMB.TXT` (see `re/domino-nucleus-io/NUCLEUS-SEGMENTS-RECON.md`);
- entry 106662B of the server table in the S3CP image, `014541 000000 NKNAME` (`re/command-processor/LIST-RT/README.md` section 4a);
- lane 2's LIST-RT-PROGRAMS printed `NKNAME 14541B 30 PASSIVE` (`re/domino-nucleus-io/PROMAN-AUTORUN-RECON.md`).

So in call n90 the resource 042373B was owned by NKNAME. What NKNAME does with 042373B, and why
it was running at that moment, was NOT read. The watch steps above (2 and 3) confirm or refute it.

## From the NPL source (RP-P2-SEGADM.NPL, IP-P2-SEGADM.NPL) - resolves the open points

The NPL listing carries the same addresses as the carve (`SINTRAN/NPL-SOURCE/NPL/RP-P2-SEGADM.NPL`
lines 1027-1076, 071627-071763), so the reading above can be checked line by line.

**042373B is CLFIE, the swapping semaphore** (`CLFIE=042373` in SYMBOL-2-LIST; `s3vs-4.symb`:
`CLFIE, 0;0;*-2;2 % SWAPPING SEMAPHORE`).

The 323B path is SRESER, "reserve all swapping resources":

```
071633 SRESER: A:=L=:"CLR":=B=:BRG; X=:XREGG
071640        X:=RTREF; "CLFIE"=:B
071643        CALL BRESERVE
071644        IF A<0 THEN
071645           CALL SRELES
071646           X.STATUS BONE 5WAIT BONE 5SWWAIT=:X.STATUS
071652           GO VENT
071653        FI
071653        ... reserve the disc datafield of every MASSNO(0..7) the same way ...
071701 VENT:  BRG=:B; ZPREG-1=:ZPREG; GO M61RET
```

Corrections to the reading above:
- **071717 is SRELES**, "release": it frees every swapping disc and CLFIE that the caller holds.
  It is NOT a deadlock check; that guess was wrong.
- **Bits 15 and 8 of ",X 1" are 5WAIT and 5SWWAIT in STATUS** (word 1 of the RT description), and X is
  RTREF, the calling program. The program is put in swap wait.
- The P step is `ZPREG-1=:ZPREG`: the saved P goes back one word so MON 323 runs again when the program
  is restarted.

## NKNAME and the swapping semaphore

- **What NKNAME is:** the NUCLEUS name server, segment 107 (107-S3INKNA), compiled PLANC, version
  "C02 September 22, 1988" (`re/domino-nucleus-io/NUCLEUS-SEGMENTS-RECON.md` section 3). Its RT
  description is 014541B (NKNAM).
- **NKNAME does not reserve CLFIE in its own code.** CLFIE is reserved for any program by the segment
  fetch routine SEGIN (IP-P2-SEGADM.NPL 036651-036662: `5CLOAD; X:=RTREF; CALL CALLMLEV(MLRESERVE)`)
  when that program needs a segment page brought in from the swap disc. It is freed at END1
  (037307-037311, `X:=SRTREF; 5CLOAD; CALL CALLMLEV(MLRELEASE) % RELEASE SWAPPING SEMAPHORE`) when the
  transfer is done, or at 041013 when the disc is busy, or at 040002 on the error path.
  (GUESS, NOT VALIDATED: `5CLOAD` puts the address of CLFIE in B. Its symbol value is 000501B (SYMBOL-1-LIST `5CLOA`), used as an inline instruction word; how that word reaches CLFIE was not decoded.)
- **So in call n90:** NKNAME was in the middle of a page or segment fetch from disc, and held the
  swapping semaphore for it. PG-BATCH-2-K66's 323B wanted the same semaphore, was put in swap wait, and
  was restarted on the MON 323 once the transfer had finished.
- **When it runs relative to 323B:** at any moment a page fault or segment load of another program
  is under way. That depends on paging activity of the whole machine, not on the 323B caller. Why
  NKNAME faulted then was NOT read.

## What "resources busy" (P2-2 option b) would have to model

From the code, a 323B (SPLREE) call goes into the wait-and-run-again path exactly when one of these is
held by another RT program at that moment:
1. CLFIE, the swapping semaphore, held while any program's segment transfer to or from the swap disc runs;
2. the datafield of any swap disc in MASSNO(0..7), held by whoever uses that disc.

The interface would have to say "a swap transfer is in progress for another program" at the moment of
the call. sintranx has no swapping and no swap disc, so nothing in it would ever set that state.
GUESS, NOT VALIDATED: the only faithful source for such a signal would be a model of SINTRAN swapping.

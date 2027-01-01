# MON 323B (SPLRE): what makes a call wait and run again (L07)

323B reserves SINTRAN's swapping resources. When another program holds one of them, the calling program is put in swap wait and its
saved P is moved back one word, so the MON 323 runs again later. Code: segment 025-S3IRPIT
(`re/segments-ref/025-S3IRPIT/025-S3IRPIT.asm`), the resident common code, and the NPL source
`SINTRAN/NPL-SOURCE/NPL/RP-P2-SEGADM.NPL` lines 1027-1076 (071627-071763), which carries the same addresses.

"Ring" below means a value taken from an instruction trace of one waiting call (program PG-BATCH-2-K66 on SINTRAN III L on the nd100x
emulator). The trace shows A only; X, T, D and B values are read from the code.

## The path of one waiting call

| Address | Code | What it does |
|---|---|---|
| 071066-071076 | SPLRE entry | keeps the old DFLAG at 071042, sets 5IESC (escape off) |
| 071105-071136 | | normal set-up; 071115 exit not taken; `JPL I 45` to 071607 |
| 071607-071612 | STA I 6; COPY SL DA; STA -54; JMP -40 | keeps A and the return address, goes to 071552 |
| 071552-071553 | STX I 46; JPL I 46 | calls 071633 (SRESER) |
| 071633-071637 | | keeps L, B, X |
| 071640 | LDX I 123 | X := (RTREF 004007), the running program's RT description |
| 071641-071642 | LDA 123; COPY SA DB | B := 042373 (pool 071764), CLFIE, the swapping semaphore |
| 071643 | JPL I 122 | call BRESE 010563 (reserve) |
| 071644 | JAP 7 | A >= 0 (got it): go on at 071653 |
| 071645 | JPL I 121 | A = -1 (busy, ring: A=177777): call 071717 (SRELES) |
| 071646-071651 | LDA ,X 1; BSET ONE 170; BSET ONE 100; STA ,X 1 | STATUS of the calling program: bits 5WAIT (15) and 5SWWAIT (8) set (ring: 000007 -> 100407) |
| 071701-071705 | B := (071627); LDA ,B 7; AAA -1; STA ,B 7 | saved P of the program 000304 -> 000303 (ring), so MON 323 runs again |
| 071706 | JMP I 66 | to 010335 (M61RE), never back to the restore at 071043 |

## SRESER, "reserve all swapping resources", in the NPL source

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

`CLFIE=042373` is in SYMBOL-2-LIST; `s3vs-4.symb` has `CLFIE, 0;0;*-2;2 % SWAPPING SEMAPHORE`.

## BRESE 010563: reserve one resource (resident, read in the code)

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

## SRELES 071717: release what the caller holds

It frees every swapping disc and CLFIE that the caller holds.

- Keeps A := (address in pool 071763) at 071707 (ring: 023337) and X at 071712.
- Loops X = 0..7 over the table pointed to by pool 071767 (`MASSN` 004441), each non-zero entry a
  logical unit number (ring: 001100). LOGPH 010376 turns it into its datafield (ring: 031550). Word 1 of
  that datafield (its owner, ring: 014541) is compared with the word kept at 071707. In this call no entry matched.
- After the loop: B := 042373, X := the word kept at 071712, and if word 1 of the resource equals X it
  goes to 071775 (pool). In this call it did not, and it returned to 071646.

## When the call waits

323B waits exactly when one of these is held by another RT program at that moment:
1. CLFIE, the swapping semaphore, held while any program's segment transfer to or from the swap disc runs;
2. the datafield of any swap disc in MASSNO(0..7), held by whoever uses that disc.

So it depends on the paging of the whole machine, not on the 323B caller.

CLFIE is reserved for any program by the segment
fetch routine SEGIN (IP-P2-SEGADM.NPL 036651-036662: `5CLOAD; X:=RTREF; CALL CALLMLEV(MLRESERVE)`)
when that program needs a segment page brought in from the swap disc. It is freed at END1
(037307-037311, `X:=SRTREF; 5CLOAD; CALL CALLMLEV(MLRELEASE) % RELEASE SWAPPING SEMAPHORE`) when the
transfer is done, or at 041013 when the disc is busy, or at 040002 on the error path.
(A guess, not validated: `5CLOAD` puts the address of CLFIE in B. Its symbol value is 000501B (SYMBOL-1-LIST `5CLOA`), used as an
inline instruction word; how that word reaches CLFIE was not decoded.)

## Who held it in this call

The ring shows word 0 = 014541 and word 1 (the owner) = 014541. 014541B is the RT description of **NKNAME**, the NUCLEUS name
server (segment 107, 107-S3INKNA):
- symbol `NKNAM=014541` in `SYMBOLS/L07/SYMBOL-2-LIST.SYMB.TXT` (see `re/domino-nucleus-io/NUCLEUS-SEGMENTS-RECON.md` section 3);
- entry 106662B of the server table in the S3CP image, `014541 000000 NKNAME` (`re/command-processor/LIST-RT/README.md` section 4a);
- LIST-RT-PROGRAMS printed `NKNAME 14541B 30 PASSIVE` (`re/domino-nucleus-io/PROMAN-AUTORUN-RECON.md`).

NKNAME does not reserve CLFIE in its own code, so it was in the middle of a page or segment fetch from disc [from the code, not
seen directly]. Why it was fetching at that moment is not known.

## Why escape stays off afterwards

The call leaves through M61RE with the program's P moved back onto the MON 323. The restore at 071043 is
never reached, so DFLAG keeps 5IESC set. The new call keeps "already off" at 071042 and its restore
leaves it off. Counted in that run: 295 sets, 45 clears. See `ESCAPE-IGNORED.md`.

## Not read

071775 and M61RE 010335 beyond its first lines.

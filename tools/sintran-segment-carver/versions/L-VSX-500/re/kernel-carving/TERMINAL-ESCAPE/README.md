# ESCAPE: how the L07 terminal input driver decides break or byte

Carved 2026-12-13 from the L07 bytes. All addresses and values octal. Question asked (ndmonlib BUGS M129,
sintranx BUGS S79): when a byte is typed, what decides whether it is taken as an ESCAPE break or kept as
a byte?

Tags: **[V]** read in the carved bytes; **[S]** a symbol name from `SYMBOL-1-LIST` / `SYMBOL-2-LIST` (L07,
5 characters, first match of several, see the note on names); **[OPEN]** not read.

## 1. Where it is

| What | Where | Evidence |
|---|---|---|
| The call site, `CALL ESCAPE; GO NXCHR` (NPL `MP-P2-TERM-DRIV.NPL` line 51, 054756 in the NPL revision) | `026-S3IMPIT` (base 032000) at **055134** `135046 JPL I 46` -> pointer 055202 = **007050** | [V] the word at 055202 is 007050 |
| `ESCAPE` itself | **007050** in `SINTRAN-DATA_commoncode` (base 0) | [S] `ESCAP=007050` (SYMBOL-1-LIST); [V] the routine uses the same terminal datafield offsets as the call site (B-16, B-12, B-7, B+42) |
| Other callers | pointers holding 007050 in `026-S3IMPIT` at 060073, 062040, 065237 (and 076532, 076740) | [V] word scan; these match the NPL's other `CALL ESCAPE` lines (057646, 061616, 065020); the callers behind each pointer not read [OPEN] |

Datafield names for the offsets (B = the terminal's input datafield) [S]: B-16 `CESCP`, B-12 `DFLAG`,
B-7 `LAST` (the byte just typed), B+42 `FLAGB`. B+0, B+1, B+3, B+22, B+24 have many names in the lists and
are not named here [OPEN].

Bit names [S]: `5IESC`=15 (DFLAG bit 13, escape off), `5SPEC`=2, `5CTRLO`=5 (DFLAG bits).

## 2. The call site (026-S3IMPIT 055127-055135) [V]

```
055127 LDT ,B -12        T := DFLAG
055130 BSKP ZRO 20 DT    DFLAG bit 2 (5SPEC) set -> skip the call
055132 BSKP ZRO 50 DT    DFLAG bit 5 (5CTRLO) set -> skip the call
055134 JPL I 46          CALL ESCAPE (007050)
055135 JMP -101          the normal return: GO NXCHR (the byte is used up)
                         the skip return (L+1) goes on with the byte
```

## 3. ESCAPE, 007050 [V]

`BSKP` bits below are already divided by 8 (nd100-dis prints bit<<3). `RADD AD1 CLD SL DP` is P := L+1,
the skip return: the caller goes on with the byte as an ordinary byte. `EXIT` is the normal return: the
caller takes `GO NXCHR`, the byte is not stored.

| Address | What it does |
|---|---|
| 007050-007056 | A := (B+3 bit 11 set ? word 1 of the block B+0 points at : B+1) |
| 007057-007063 | A not 0 and A not equal to B+24 -> **skip return (byte)** |
| 007064-007067 | **DFLAG bit 13 (`5IESC`) set -> skip return (byte)**. This is the only test of 5IESC in the routine. |
| 007070-007101 | LAST = 177777 -> FLAGB bit 3 set, bits 7 and 6 cleared, then on to the escape action at 007152 |
| 007102-007136 | LAST = CESCP high byte (the LOCAL character) -> the local path: FLAGB bit 6 clear -> 007207; FLAGB bit 8 set -> set FLAGB bit 10, normal return; else (B+22 = 1 or 12 and FLAGB bit 1 set) -> jump to `XS5ES` with T := 004000 (literal at 007221; 007131-007132), else activate `LOCAC` 033134 |
| 007137-007143 | LAST = CESCP AND 377 (the ESCAPE character, literal 000377 at 007224) -> on; else -> 007207 |
| 007144-007151 | FLAGB bit 8 set -> set FLAGB bit 9, normal return (byte dropped, no activation here) |
| 007152-007167 | B+22 = 1 or 12, FLAGB bit 1 set -> T := 4, jump to `XS5ES` 005212 (the ND-500 escape path) [S]; else FLAGB bit 1 cleared |
| 007170-007206 | B+22 = 2 -> B+22 + 1. FLAGB bit 7 set -> B+22 := 2, activate `USESC` 033145; else activate `MESCA` 033156 |
| 007043-007047 | the activation: B+3 bit 11 clear -> `JMP I` to `CXRTA` 012025; set -> B+6 := A, `JMP I` to `RTACT` 013552 [S]. The RT program named in A is started; the break itself happens there, on a program level, later. |
| 007207-007212 | not the escape or local character: B+22 = 0 -> normal return, else skip return |

## 4. What this answers for M129

- **[V] The choice break-or-byte is made when ESCAPE runs, i.e. when the driver handles the typed byte,
  from DFLAG bit 13 (5IESC) at that moment.** 5IESC set -> the byte is kept as a byte (skip return). There
  is no queue of "escape typed while off" in this routine; nothing here looks at time.
- Before 5IESC, one more test can keep the byte: the word chosen by B+3 bit 11 (B+1, or word 1 of the
  block at B+0) is not 0 and is not B+24. What those words are is [OPEN]; it may decide for some ESCAPEs.
- FLAGB bit 8 set drops an ESCAPE (sets FLAGB bit 9) without starting anything [V]; who reads bit 9 is [OPEN].
- The break is not done here: an RT program (`MESCA`, or `USESC` when FLAGB bit 7 is set) is activated [V
  for the jump, S for the names].
- So the 2 breaks out of 11 ESCAPEs on lane 2 (nd-lang `docs/measurements/escape-during-323b-loop-lane2-2026-12-12.md`)
  are not explained by this routine alone. What is left to read: the B+1/B+24 test, the FLAGB bit 8 path,
  and where 5IESC is really clear during a 323B loop (RP-P2-SEGADM 071043/071072 in the NPL revision).
  [OPEN]

## Note on names

The symbol lists keep 5 characters, and an offset value like 177766 carries ten names. The names above are
the ones the NPL call site uses for the same offsets (`DFLAG`, `CESCP`, `LAST`, `FLAGB`); the others were
not checked against a second table.

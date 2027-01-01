# MON 65B (octal) - ErrorMessage (QERMS)

Displays a **file-system error message** for the input error number (appendix A lists the message
for each number) and then **terminates the program**. The message is written to the terminal; RT
programs write it to the error device (normally the console). Error number `0` is illegal. This is
an ND-100 monitor call and the **sibling** of [MON 64B WarningMessage](../64B-WarningMessage/README.md):
they share ONE worker body with two entry points - `ERMSG=16714B` (T:=0, warning, program continues)
and `QERMS=16716B` (T:=1, error, program terminates).

All addresses/values are **octal**. [V] read in the bytes, [I] inferred, [OPEN] not known.

- **Disassembly:** [`65B-ErrorMessage.ASM`](65B-ErrorMessage.ASM), region B (the shared `QERMS`/`ERMSG` worker body).
- **Model in C:** [`65B-ErrorMessage.pseudo.c`](65B-ErrorMessage.pseudo.c).
- The bytes are in [`../../segments-ref/`](../../segments-ref/).

Region A in the two files above, the stub `F1641` at `121345B` in `025-S3IRPIT`, is not part of this call (see below).

## Dispatch path [V]

```mermaid
flowchart LR
    A["User program<br/>MON 65B"] --> B["ENT14 level-14<br/>T = MON number"]
    B --> C["GOTAB[65B] = MFELL<br/>072114B"]
    C --> D["MCTAB[65B] = 016716B"]
    D --> E["QERMS worker (T:=1)<br/>resident :16716B"]
    E --> F["the error box<br/>S3ERRP: ERLIS 060033B"]
    class A blue
    class B,C,D teal
    class E green
    class F green
    classDef blue fill:#E3F2FD,stroke:#0D47A1,color:#0D47A1
    classDef teal fill:#E0F7FA,stroke:#00838F,color:#00838F
    classDef green fill:#E8F5E9,stroke:#2E7D32,color:#2E7D32
```

| Role | Segment | Address | Value |
|------|---------|---------|-------|
| GOTAB[65B] | `026-S3IMPIT` / `017-S3SMPIT` | `071320B` | `072114B` = MFELL |
| MCTAB[65B] | `044-S3IDPIT` | `005705B` | `016716B` = QERMS |
| QERMS/ERMSG worker body | [commoncode.asm](../../segments-ref/SINTRAN-DATA_commoncode/SINTRAN-DATA_commoncode.asm) · [.hex](../../segments-ref/SINTRAN-DATA_commoncode/SINTRAN-DATA_commoncode.hex) | `16714B-17037B` (body 16714-17020 + link cells) | byte offset 15256 |

MON 64B goes the same way, with MCTAB[64B] = `016714B`.

The word at `071320B` in the resident common-code image is `121345B`. That image is not where GOTAB is, so this word is not part of
the dispatch.

**Verify by hand:** the `QERMS` entry word:
`dd if=../../../resident/SINTRAN-DATA_commoncode.bin bs=1 skip=15260 count=2 2>/dev/null | od -An -tx1`
-> `f2 01` (= octal `171001`, `SAT 1` - the QERMS entry sets T:=1).

## The worker, QERMS/ERMSG (`16714-17037`)

- **Dual entry (`16714-16717`)** - `ERMSG=16714B` sets `T:=0` (`RADD CLD 0 DT`, MON 64B warning
  flavour) then `JMP 2 -> 16717`; the secondary entry `QERMS=16716B` sets `T:=1` (`SAT 1`, MON 65B
  error flavour) and falls into the same merge point `16717`.
- **Store parameters (`16717-16746`)** - the flavour flag and the caller error number are stored
  through pointer cells (`16717 STT I 102`, `16722 STT I 101`, `16723 STA I 101`). `JAF`/`JAZ` tests
  then choose the message source/format path, calling the workers via indirect `JPL I`
  through the trailing link cells (`16731 JPL I 76 -> 17027`, `16737 JPL I 72 -> 17031`, ...).
- **Format + output + return (`16747-17020`)** - `16750 JPL I 63` / `16753 JPL I 62` format the
  message text; the `16766-17011` block (`JAZ` tests, `STATX`) routes output to the correct device;
  the routine restores context and returns at `17020 EXIT`. Words `17021-17037` are pointer/constant
  cells (link cells), not code.

## Parameters

Names and types are from [`65B_ErrorMessage.yaml`](../../../../../../../Developer/MON/calls/65B_ErrorMessage.yaml).

| Reg / field | Dir | Meaning | How sure |
|-------------|-----|---------|---------|
| `A` (ErrNumber) | in | error number of the message to display; **0 is illegal** (`MAC` example `LDA ERRNO`) | manual; stored by `16723 STA I 101` [V] |
| `T` (flavour) | internal | `1` at `QERMS` (MON 65B, error/terminate); `0` at `ERMSG` (MON 64B, warning/continue) | [V] `16716 SAT 1` / `16714 RADD CLD 0 DT` |
| output device | out | terminal (interactive) or error device (RT) | manual |
| return | out | program **terminates** (ErrorMessage) - vs MON 64B which continues | manual; the code returns via `17020 EXIT` for both entries |

## Who prints the error box, and where

- [V] QERMS calls M1MEX (017033, "change segment 1", per the RP-P2-MSYSU NPL comment) with T = 14B, which maps segment 14B, **S3ERRP**. It then calls **ERLIS 060033** in S3ERRP (the pointer at 017035). QERMS also goes to OPCAL (017037) on one branch, which was not followed.
- [V] ERLIS 060033 first reads the current RT description (M[CRTRE 146301]) and tests **bit 0 of its STATUS word (5BACK)**:
  - bit set: EENTR (060613) is called, and the result goes to word 30B of the block at B-146 and to B-74;
  - bit clear: word 25B of the RT description is followed (LDATX), then DF2 (042777) word 31B, and 9ERR (012210) is called [OPEN what 9ERR does; I: it is the path for RT programs, the error device].

  After that, both paths set A = 14B, T = 1 and do MON 261 (SYNCT) at 060067.
- [V] The box's characters go out through S3ERRP's byte routine at 060566: `LDT I` through the pointer at 060604 = **146273, TDVN** (SYMBOL-1-LIST), then **MON 2 (OutByte)** with T = M[TDVN]. CR (15B) and LF (12B) are sent through the same routine (060546-060553). No other MON 2 is in ERLIS's part of S3ERRP (060033-062000).
- [V] TDVN sits next to CUSER (146274) in the 146xxx block, the block that holds the current terminal program's own values. [I] So the box goes to the calling program's own terminal.

### A test on UEFLG can stop the box [V]

At 060071 `LDA I 147` reads through the pointer at 060240, which holds **UEFLG (145462)**, so A = M[UEFLG]. Then `BSKP ZRO 20 DA` follows.
- Bit 2 = 0: skip to 060074 `JPL I 145`, which calls ECRLF (060546, the pointer at 060241; it sends 15B then 12B). Then the code goes on at 060075 toward the box text.
- Bit 2 = 1: 060073 `JMP 144` to 060237, then `JMP I 34` through the word at 060273, which holds 060701. The code at 060701 changes B-word -116 by -13 and tests X-26. It either jumps on through 060740 or loads the frame and does EXIT at 060723. No ECRLF call is on the straight path from 060701 to 060723.

### Seen on SINTRAN III L on the nd100x emulator

- A background program run at the console and calling 65B: the box comes **after** the next `@` prompt, and its lines are mixed into the echo of the next typed
  command. So it is written by something that runs after the program has ended, at the same time as the command processor [I].
- The same program at terminal 2 (error number 10041B): **no box**, on terminal 2 or on the console. The call was reached, ERLIS did its MON 261 (return at P+1, A = 240B), and
  then only two CR LF pairs (215B 012B) were written, to the program's own terminal.

What decides the difference is [OPEN]: the value of UEFLG bit 2 was not read in either case, what the bit means is not known (the name
suggests the User Environment), and the code from 060075 and 060740 on was not read.

Method: [../../../../../EXTRACTING-RESIDENT-CODE.md](../../../../../EXTRACTING-RESIDENT-CODE.md) · dispatch:
[../../TASK-05-mismatches.md](../../TASK-05-mismatches.md) · master map: [../../MON-CALL-INDEX.md](../../MON-CALL-INDEX.md).

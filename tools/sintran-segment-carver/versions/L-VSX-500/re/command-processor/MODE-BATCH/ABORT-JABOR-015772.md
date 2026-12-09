# The job abort: JABOR `015772` (resident), the text `067057`, the unwinding `050015` (S3CP)

Marks as in `MODE-102555.md`. JABOR is read from `../../../resident/SINTRAN-DATA_commoncode.dis`; that
image is the resident as carved, and its low part matches the label JABOR = `015772` and TOUS = `015503`
[label], so it is used here only for these few words.

## Who jumps to JABOR [byte]

- ILLEGAL COMMAND printer `066755`: `LDA 5` (`066762` = `031073` "$ILLEGAL COMMAND"), print, `JMP I 3` ->
  M[`066764`] = `015772`. The entry `066757` prints `033235` "ILLEGAL PARAMETER" the same way.
- MODE stack overflow `102564`-`102566`: print `102510` "$ MODE STACK OVERFLOW", `JMP I` -> `015772`.
- GCOM `035641` jumps to `066755` when a job line does not start with `@`.

## JABOR `015772` [byte]

```
015772  044045  LDA 45                A := M[016037] = 144200
015773  146153  RADD CLD SA DB        B := 144200 (the command processor's frame)
015774  044675  LDA ,B -103
015775  142005  SKP IF DA UEQ 0
015776  125042  JMP I 42              B-103 = 0 -> M[016040] = 015503 (TOUS)
015777  135042  JPL I 42              in a job: call M[016041] = 022256
016000  171003  SAT 3
016001  135041  JPL I 41              call M[016042] = 004735
016002  135041  JPL I 41              call M[016043] = 067057 (the text below)
```

## `067057` - `*** BATCH JOB ABORTED ***` [byte]

```
067057  044017  LDA 17                A := M[067076] = 144566
067060  004662  STA ,B -116           reset the local stack
067061  044016  LDA 16                A := M[067077] = 031054 "$ *** BATCH JOB ABORTED ***$"
067062  135743  JPL I ,B -35          print
067063  044675  LDA ,B -103
067064  171002  SAT 2
067065  142065  SKP IF DA UEQ ST
067066  125012  JMP I 12              MODE job -> M[067100] = 015503 (TOUS)
067067  054632  LDX ,B -146           batch:
067070  056012  LDX ,X 12
067071  002024  STZ ,X 24             [DFOPP]+24 := 0
067072  171001  SAT 1
067073  153001  MON 1                 read file 1 ...
067074  124001  JMP 1
067075  124376  JMP -2                ... for ever (both returns loop)
```

GCOM also jumps here directly in batch when the batch state word is negative (`035612`).

## The unwinding after TOUS, `050015`-`050116` [byte]

TOUS `015503` (resident) sets [B-146]+22 := 3 and [DFOPP]+24 := 3 and goes on; that it comes back to the
command processor's restart at `050015` is [inferred: the restart is the only code that tests B-103 = 2
and unwinds; the jump between them was not traced].

```
050015  LDA ,B -103 ; JAF 12          in a job -> 050030
...     (B-103 = 0: MON 13 CIBUF and MON 14 COBUF on TTNO, then on)
050030  LDA I 146 ; BSKP ONE 60 DA ; JMP 13 ; BSKP ONE 0 DA ; JMP 11    (a flag word, not decoded)
050035  B-103 is 1 -> 050044 ; B-103 is 2 -> 050044 (call 050177 = 050544)
050045  B-103 is 1 or -1 -> JMP I -> 066663 (the batch end, BATCH-103047.md)
050054  B-103 != 2 -> 050117
050057  JPL I 122                     call M[050201] = 026750: write CR LF
050060  STZ ,B -103                   no job any more
050061  CLOSE RIFIL (MON 43) ; RIFIL := 0
050066  CLOSE ROFIL (MON 43) ; ROFIL := 0
050073  while (B-52 > 0) { B-52 -= 2 ; A,D := stack[B-52] ; CLOSE A ; CLOSE D }
050111  JPL I 66 (call 050544) ; then on to the prompt
```

## Pseudo-C

```c
void jabor_015772(void)                        /* resident */
{
    B = 0144200;
    if (BCHFL == 0) goto tous_015503;           /* at the terminal: plain error return */
    call_022256(); call_004735(/*T=*/3);
    batch_job_aborted_067057();                 /* does not return */
}

void batch_job_aborted_067057(void)
{
    B116 = 0144566;
    print("$ *** BATCH JOB ABORTED ***$");      /* CR LF, the text, CR LF */
    if (BCHFL == 2) goto tous_015503;
    out->word24 = 0;
    for (;;) mon1_inbt(1);                      /* batch: read the job's input on and on */
}

void restart_after_abort_050015(void)           /* the MODE part */
{
    if (BCHFL == 2) {
        put_byte('\r'); put_byte('\n');        /* 026750 */
        BCHFL = 0;
        mon43_close(tt->rifil); tt->rifil = 0;
        mon43_close(out->rofil); out->rofil = 0;
        while (B52 > 0) { B52 -= 2; mon43_close(stack[B52]); mon43_close(stack[B52 + 1]); }
        call_050544();
    }
}
```

## What follows

- **An abort ends every MODE level at once** (`050073`) and closes every file of every level [byte;
  lane 2: an abort inside a nested job ends the outer job too].
- The bytes of an abort in a MODE job: `\r\nILLEGAL COMMAND` (the printer), `\r\n *** BATCH JOB ABORTED ***\r\n`
  (`067057`), `\r\n` (`050057`) - lane 2 gives exactly
  `\r\nILLEGAL COMMAND\r\n *** BATCH JOB ABORTED ***\r\n\r\n`, and with the stack overflow
  `\r\n MODE STACK OVERFLOW\r\n *** BATCH JOB ABORTED ***\r\n\r\n` [byte + lane 2]. The `$` in a text is CR LF
  [inferred from these bytes; the print routine B-35 is not carved].
- Where the abort text goes: the ROFIL of the moment, which for a failed inner MODE is still the outer
  job's output (the switch at `102671` is never reached) [byte + lane 2 vector Q1].
- **In batch the abort does not unwind at once**: it reads the job's input on and on (`067073`) until the
  monitor ends the read; what the monitor does at the end of a batch input file is [not carved].
- **Which errors abort**: only those that reach JABOR - ILLEGAL COMMAND (a job line without `@`, and an
  answer without `@`, vector Q1), MODE STACK OVERFLOW, a MODE whose file does not open (MODE's error exit
  B-40 in a job, lane 2 MMB/MP6), and in batch a negative state word. **A command's own error** (MON 64
  inside a command, then back to the loop) does not pass JABOR and the job goes on [byte for JABOR; that
  B-40 reaches JABOR in a job and MON 64 does not is inferred from lane 2].

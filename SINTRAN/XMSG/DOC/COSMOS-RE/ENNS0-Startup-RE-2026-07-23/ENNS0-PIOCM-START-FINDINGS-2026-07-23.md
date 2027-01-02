# How SINTRAN starts the ND Ethernet II card: MON 255B (PIOCM) and the PRKEY test

The monitor call MON 255B (`PIOCM`), its use by the COSMOS Ethernet server ENNS0, and the start
sequence `PISTA`. **[V]** = decoded bytes or read source, **[I]** = inferred.

**In short:** the start is not controlled by the card's status register or by the level-12 interrupt.
It is controlled by one cell in the card's memory: **logical word 1002B must become
PRKEY = 052163B**. `PISTA` in the SINTRAN kernel polls that cell for 3 seconds, and only when it
reads PRKEY does it write the request word (`MPIOC` = 5 at mailbox + `NPFUN`). Firmware that does not
write PRKEY after a reset is never given a start request.

---

## 1. The MON 255B driver

`SINTRAN/NPL-SOURCE/NPL/RP-P2-PIOC.NPL` (589 lines). This code does the IOXT to the Ethernet card;
ENNS0 only calls it.

[V] Calling convention (RP-P2-PIOC.NPL lines 21-35):
```
T = FUNCTION     X = PIOC LDN     A = PARAM POINTER
IF T = -1  -> A points to an instruction-block to execute (EXEL special fn)
ELSE       -> parameters in registers
RETURN: STATUS IN T
```
[V] Function dispatch table (line 37):
`PIENT := (PIRES, PIREL, PIKIC, PIWKI, PILOA, PIUNL, PISTA, PISTO, PIDIS)`
indexed by T. So **T=6 -> PISTA = "START PIOC"** is the server-start call.

The wrappers in ENNS0 (section 2) select the action through the T register.

### Device registers used by the kernel driver (symbol table L07)
[V] `HDEV`   = status register (IOXT read; `SHA ZIN SHR 10` extracts the bank number)
[V] `HDEV+3` = control register `PWCR` (IOXT write): 60B = halt/reset, 0 = initiate,
    11B = start command, `PWCR BONE BNDC` = kick.

### PIOC-memory access is memory-mapped, not IOX (lines 156-165)
[V] `PREAD: A:=K1024; X+A; T:=PIOCA; *LDATX`  (K1024=2000B, PIOCA=13B datafield cell)
    `PWRIT: T:=PIOCA; *STATX`
    -> the kernel maps the PIOC's DRAM into an ND-100 bank and reads/writes it with
    LDATX/STATX at offset (X + 2000B). Logical PIOC word `N` lives at bank window `N+2000B`.

---

## 2. The PIOCM wrappers in ENNS0 (encos-err-i-b01.brf)

[V] All 10 wrappers disassembled at 032703-033147. Each loads X=param-block ptr, sets
T=function via `SAT`, executes `MON 255`, returns status via `STT`. Confirmed T codes:

| Wrapper  | addr(oct) | T (SAT) | -> PIENT entry | meaning              |
|----------|-----------|---------|----------------|----------------------|
| READPIO  | 032703    | -1      | EXEL           | execute-instr / read |
| (unnamed)| 032734    | -1      | EXEL           | 2nd read block       |
| INT2GET  | 033003    | (none)  | -              | builds block, no MON |
| RES_SLO  | 033023    | 0       | PIRES          | reserve slot         |
| REL_SLO  | 033035    | 5       | PIUNL          | unload/release       |
| SEND_KI  | 033047    | 7       | PISTO          | (stop/send)          |
| REC_KIC  | 033063    | 3       | PIWKI          | wait-for-info        |
| SEGLOAD  | 033077    | 4       | PILOA          | LOAD firmware seg    |
| UNLOAD   | 033113    | 5       | PIUNL          | unload seg           |
| **START_P** | **033124** | **6** | **PISTA**   | **START PIOC**       |
| STOP_PI  | 033137    | 7       | PISTO          | stop PIOC            |

[V] START_P body (033124):
```
033127 054606  LDX -122,B      ; X = caller's PIOC LDN
033130 044607  LDA -121,B      ; A = start address arg
033131 171006  SAT 6           ; T = 6  -> PISTA
033132 153255  MON 255
033133 004611  STA -119,B      ; save returned A
033134 010613  STT -117,B      ; save returned status T
```
The T values of REL_SLO (5) and SEND_KI (7) are what the instructions say (`171005` at 033042,
`171007` at 033056); by the table on line 37 that is PIUNL and PISTO, not PIREL (1) and PIKIC (2).
Why the two names do not fit their functions is not known.

[V] ENNS0 has **no IOX and no IOXT**. It builds no mailbox words itself; `PISTA` in the kernel writes
them all.

[V] No wrapper is called from inside `encos-err-i`: in the whole linked image of 174 units the only
word that looks like a reference, 017427 -> REC_KIC, is text in a message table. This module is the
library of wrappers and the error messages; the caller is another program (`encos-in-b01.prog` is the
main program image of the kit [I]).

---

## 3. What PISTA does

[V] `PISTA` (RP-P2-PIOC.NPL lines 337-414). Sequence:
```
114703  T:=HDEV;  *IOXT              ; read status -> PIOC bank number  (=PIOCA)
114712  X:=1002; A:=0; CALL PWRIT    ; ZERO the readiness/INITFLAG cell (PIOC word 1002B)
114715  T:=HDEV+3; A:=60;  *IOXT     ; HALT AND RESET  (write PWCR=60B)
114721  A:=0=:PWCR;        *IOXT     ; INITIATE        (write PWCR=0)   <-- the one doorbell
114724  %WAIT FOR PIOC TO GET READY
        -3 =: TMR                    ; arm 3-second timeout
        DO  A:=-500=:DELAY;*MIN;JMP*-1 ; inner spin
            X:=1002; CALL PREAD      ; read PIOC word 1002B
          WHILE A = 0  OD            ; loop while still zero
        0 =: TMR
114737  IF A >< PRKEY THEN PPROM; GO PIRET FI   ; must equal PRKEY=052163B, else error
        ... reads PIOC datafield pointer (word 1001B) and lays out all mailbox pointers ...
114767  ...  MASTA = "NORD -> PIOC mailbox" (from datafield word NPOPC)
        %  SO WE CAN GIVE THE START COMMAND
115067  X:=MASTA; *AAX NPFUN; A:=MPIOC; CALL PWRIT   ; REQUEST  = MPIOC(=5) at mailbox+1
115073  X:=MASTA; *AAX NPTIG; A:=TRIG;  CALL PWRIT   ; TRIGGER  = TRIG(=1)  at mailbox+0
115077  A:=11; T:=HDEV+3; *IOXT                      ; ring control-reg doorbell (start)
115103  3 =: PISTT                                   ; mark STARTED
```

[V] Constants (symbol tables, all versions K03/L07/M06 identical):
```
PRKEY = 052163B (=0x5473)   readiness key firmware must post to word 1002B
MPIOC = 000005              the REQUEST/function value written to the mailbox   <-- non-zero!
TRIG  = 000001              the trigger value
NPFUN = 000001              mailbox offset of the FUNCTION/REQUEST word
NPTIG = 000000              mailbox offset of the TRIGGER word
NPOPC = 000001              datafield offset giving MASTA (NORD->PIOC mailbox base)
K1024 = 002000B  PIOCA=000013B  MASTA=000014B  HDEV=177775
```
So the request value is `MPIOC` = 5, written by the kernel (PISTA line 115067), not by ENNS0. It is one
word plus a trigger.

---

## 4. What the start waits for

[V] PISTA polls **one cell in the card's memory (logical word 1002B, physical offset
1002B+2000B = 3002B, read with LDATX in PREAD) for the value PRKEY = 052163B**, with a 3-second limit
(TMR = -3). It does **not** wait for status bit 2 or for an interrupt.

- The `IOXT` read of `HDEV` at 114703 gives the status word, for example `$1001` (bank 16 in the upper
  byte, and the interrupt-enable bit). It is read for the bank number.
- Status bit 2 and the level-12 interrupt belong to the later kick and mailbox traffic
  (PIKIC/PIWKI) [I].

## 5. What the firmware must do after reset

After RESET (PWCR = 60B) and INITIATE (PWCR = 0) the firmware must

1. put the pointer to the PIOC datafield in word 1001B, and
2. write PRKEY (052163B) in word 1002B.

Only then does the kernel write MPIOC and ring the start command (PWCR = 11B, line 115077). At the
INITIATE order the request word is still 0, and that is right: firmware (or an emulator) must not take
it as a bad request.

[I] In the firmware's own memory map the request word is at 0x406 and STARTED_FLAG at 0x4C0. That
0x406 is the same cell as MASTA+NPFUN has not been checked byte by byte.

Symbols: `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`; the K03 and M06 lists have the same
values for these constants. The firmware side is in
`Installation/Communication/Ethernet/x/stripped/docs/`.

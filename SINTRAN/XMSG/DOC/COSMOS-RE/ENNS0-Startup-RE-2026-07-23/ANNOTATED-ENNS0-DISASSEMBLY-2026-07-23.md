# ENNS0 annotated disassembly: what the program does and does not do

Disassembly of the ND-100 program ENNS0,
`Installation/Communication/Ethernet/x/encos-err-i-b01.brf` (PLANC/BRF, MAIN = ENNS0 @ octal 031655).

**[V]** = decoded from the linked image or read from source. **[I]** = reasoned.

**In short:** ENNS0 loads and starts the Ethernet card through SINTRAN's PIOCM driver. It contains no
code that gives a port a name in XROUT. The name `*XM-ENNS0` is made by the server on the card
([ennS0-exchange/README.md](../ennS0-exchange/README.md)).

[V] The whole image contains exactly **two** MON 200B (XMSG) instructions:
```
030227  171000   SAT  0        ; T := 0  = XFDUM  (function 0: dummy / get-config)
030230  153200   MON  200      ; XMSG XFDUM  - probe: is the message system up?
030231  010607   STT  -121,B   ; save returned status T -> local(-121)
030232  171001   SAT  1        ; T := 1  = XFDCT  (function 1: disconnect from msg system)
030233  153200   MON  200      ; XMSG XFDCT  - disconnect the probe connection
030234  044607   LDA  -121,B   ; A := saved XFDUM status -> test it below
```

In MON 200B the T register is the XMSG function code (`XMSG-API.md` section 6.1): `0 = XFDUM` (dummy / get
config), `1 = XFDCT` (disconnect). So ENNS0 only tests that XMSG is running.

To name a port a program must do `XFGET` (T=2, get message space) -> `XFWRI` (T=7, write the service
number and the name) -> `XFSND` (T=12, send to XROUT, port 0). The service numbers (`XSNAM = 66`,
`XSCRS = 80`) are byte 1 of the message body (`XMSG-API.md` section 6.4). None of these calls is in ENNS0.

---

## 1. The start-up part, annotated

MAIN = ENNS0 @ 031655; the start-up part is at **030200-030710**. Each step has the PLANC form
`<operation> ; SKP IF DB UEQ SP ; JPL I *nn (error-handler pointer) ; ... ; STF *147 (-> next-step
pointer)`. On a bad status a step goes to its error handler and the remaining steps are skipped. The
`JPL I *nn` / `STF *147` targets are pointer words between the instructions, so which status gives which
message is [I]; the monitor calls, the loop and the two MON 200B are [V].

### 1a. The steps

```
030222  153135   MON 135      ; [V] get RT/segment info (setup)
030227  171000   SAT 0        ; ---- XMSG STAGE (the only XMSG in ENNS0) ----
030230  153200   MON 200      ; [V] XFDUM (T=0) : probe message system / get config
030231  010607   STT -121,B   ; save XFDUM status
030232  171001   SAT 1
030233  153200   MON 200      ; [V] XFDCT (T=1) : disconnect the probe
030234  044607   LDA -121,B   ; reload XFDUM status
030236  142065   SKP IF DA LST SB ; status ok? (A <= B)
030237  124015   JMP =030254  ;   yes -> continue
030240..030253               ;   no  -> build "XMSG unavailable" error msg (idx 0/1),
030253/030255 JPL I ..        ;         fork to error handler, then STF-chain skips rest
030260  030147   STF *147 =030427   ; next-stage pointer

030375  153322   MON 322      ; [V] (RT/COMMON connect-type call) ; status -> -118,B
030427  153124   MON 124      ; [V] status -> -114,B ; JAZ error fork @030432
030472  153125   MON 125      ; [V] status check @030475 ; fork on bad status

030507-030556 :   controller-slot / RES_SLO staging (builds param blocks, STF *147 chain)
030562-030632 :   SEGLOAD staging  (LDD param, JPL wrappers, STF *147 -> 031001)
030636-030656 :   START_P staging  (JAF status test @030640/030645)

030657  045120   LDA I *120 =030777   ; ---- RETRY / READINESS POLL LOOP ----
030662  170404   SAA 4               ;   retry count / function arg = 4
030664/030665    JPL I wrappers       ;   call PIOCM (SEGLOAD/START_P/status)
030674  142065   SKP IF DA LST SB     ;   status within limit?
030675  124004   JMP =030701          ;     ok -> exit loop, advance
030700  124357   JMP *-17 =030657     ;     retry -> loop back  [V backward branch]
030710  135073   JPL I *73 =031003    ;   post-loop stage
```

[V] Count over the whole linked image: **IOX=0, IOXT=0, MON 200 x2 (030230/030233), MON 255 x10**. ENNS0
never touches the Ethernet registers itself; all access to the card is through the MON 255B (PIOCM)
wrappers.

### 1b. The PIOCM (MON 255B) wrappers @ 032703-033147

Each wrapper: load X = PIOC-LDN param ptr, `SAT <fn>`, `MON 255`, save status in T.
The function selects the kernel `PISTA/PILOA/...` dispatch (RP-P2-PIOC.NPL).

```
032703 READPIO  SAT -1  (EXEL execute-instruction block / read)
032734 (2nd read block) SAT -1
033003 INT2GET  (builds block, no MON)
033023 RES_SLO  SAT 0   PIRES  reserve slot
033035 REL_SLO  SAT 5   PIUNL  release
033047 SEND_KI  SAT 7   PISTO
033063 REC_KIC  SAT 3   PIWKI  wait-for-info
033077 SEGLOAD  SAT 4   PILOA  load firmware segment
033113 UNLOAD   SAT 5   PIUNL  unload segment
033124 START_P  SAT 6   PISTA  START PIOC       <-- controller start
033137 STOP_PI  SAT 7   PISTO  stop PIOC
```

START_P body (VERIFIED bytes):
```
033124 146547 START_P: SKP IF DB UEQ SP     ; guard
033125 135012          JPL I *12 =033137     ; (skip if guarded)
033127 054606          LDX -122,B            ; X = caller PIOC LDN
033130 044607          LDA -121,B            ; A = start-address arg
033131 171006          SAT 6                 ; T = 6 -> kernel PISTA
033132 153255          MON 255               ; PIOCM START
033133 004611          STA -119,B            ; save returned A
033134 010613          STT -117,B            ; save returned status T
```

The wait for the card (poll word 1002B for PRKEY=052163B, 3 s limit, then write MPIOC=5 and TRIG=1 and give
the start command 11B) is done by the **kernel** in PISTA (`RP-P2-PIOC.NPL` @ 114703-115103). [V]

---

## 2. Texts in the image that are easily misread [V]

- `" XROUT   ID  "`, `" subfunction getMagic"`, `"**SUBFUNCTION UNKNOWN**"`, `" MONTR   ID  "` at
  021063-021072 are labels for the listing of a COSMOS trace, not a request to XROUT.
- `$INCOMPATIBLE TRACE - VERSION` (023200) and `$INCOMPATIBLE STATISTICS - VERSION` (025227) belong to the
  trace and statistics listing, which compares the version of a dump file. They are not a test of the
  XMSG version.

---

## 3. The start command and its answer

`PISTA` writes the request word `MPIOC=5`. The firmware reads it as REQUEST=1, SUBFUNCTION=5 and answers
MON_CODE=1, PARAM=0x001E (30) in the monitor postbox. That answer means **OK** (seen on the RetroCore
emulator in a start that succeeded). ENNS0 does not read 0x40C/0x40E itself; PISTA gives back a status in T,
which ENNS0 tests at 030636-030656.

---

## 4. Words the disassembler gets wrong

PLANC puts pointer and constant words between the instructions, and the disassembler shows them as
`STZ/BITOP/.WORD`. `031000`, `031001`, `030777`, `030557`, `030627`, `030631` are pointer words. For example
`030700 JMP *-17 =030657` is a real loop, but `JPL I *120 =030777` at 030657 goes through the pointer at
030777.

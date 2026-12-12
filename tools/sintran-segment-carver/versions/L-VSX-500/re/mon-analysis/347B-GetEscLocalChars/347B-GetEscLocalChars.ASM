; ============================================================================
; MON 347B (octal) - in L07 the SAME worker as MON 230B: MGDAE = 047072B
; (get escape / local characters). MON 227B is its set twin MSDAE = 047070B.
; SINTRAN III VSX/500 L07, segment 025-S3IRPIT (RPIT image, load 032000B);
; 016-S3SRPIT byte-identical over 047070B-047116B and 044327B-044366B.
;
; Dispatch, byte-proven:
;   GOTAB[347B] (026-S3IMPIT 071602B) = 072114B = MFELL  -> monitor level, MCTAB
;   MCTAB[347B] (044-S3IDPIT 006167B) = 047072B = MGDAE
;   MCTAB[230B] (006050B) = 047072B, MCTAB[227B] (006047B) = 047070B = MSDAE
; So the manual's "NucleusFunction" name for 347B does not describe what L07 runs.
; <NAME> column = symbol VALUE collisions (SERVE also = 047072B, BPOPE, PROPE ...).
;
;  047070 MSDAE: BSET ONE SSK (set);  047072 MGDAE: BSET ZRO SSK (get)
;  047073 JPL I -> FDATA (044327): X := the device's datafield, or a plain return to the
;         program (RET) on a bad device - see FDATA below
;  set:   047076 DF[CESCP -16B] := caller's A (ZAREG, B+12B); if DF word 3 bit 4 (TAD):
;         XISTA, T := B, CMSDAE (120746B; source RP-P2-TAD.NPL CSDAE "SEND CHANGE" of
;         41ITAD.CESCP AND 377B)
;  get:   047110 ZAREG := DF[CESCP -16B]
;  047112 JMP I -> RET (010341): NO skip return, both ways
;
; FDATA 044327B (listing at the end):
;  044327 T := L; STT ,X 20 / 044357 JMP I ,B 20: the link is kept at X+20 and the
;         return goes through B+20, so X = B at entry [INFERRED from these two words]
;  044331 GET0 (no parameter list)
;  044332 BACKG (004004) <> 0: T := BFIEL(144200)[-103B], X := BFIEL[-146B]; return
;  044340 device := ZTREG (caller's T); (device AND 177700B) = 100B -> RET (A unchanged)
;  044346 LOGPH; A = 0 -> RET (A unchanged)
;  044351 X := A-datafield; word 3 bit 13B = 0 -> RET (A unchanged)
;  044355 XSETB (004046B, commoncode: maps the datafield through DF words -4/-3 with
;         STATX and leaves X at the mapped address [purpose INFERRED]); T := 0; return
; ============================================================================
047070  174220  	BSET ONE SSK                                <MSDAE>
047071  124002  	JMP 2		; -> 047073
047072  174020  	BSET ZRO SSK                                <MGDAE,SERVE>
047073  135020  	JPL I 20		; -> 047113   [047113]=044327 FDATA
047074  175220  	BSKP ONE SSK                                <BPOPE>
047075  124013  	JMP 13		; -> 047110
047076  044412  	LDA ,B 12                                   <PROPE>
047077  006362  	STA ,X -16
047100  046003  	LDA ,X 3
047101  175245  	BSKP ONE 40 DA
047102  124005  	JMP 5		; -> 047107
047103  135011  	JPL I 11		; -> 047114   [047114]=017624 XISTA/2
047104  146136  	RADD CLD SB DT                              <T1P08>
047105  135010  	JPL I 10		; -> 047115   [047115]=120746 CMSDA/2
047106  144400  	RAND 0 0
047107  124003  	JMP 3		; -> 047112
047110  046362  	LDA ,X -16                                  <S1U0R/2>
047111  004412  	STA ,B 12
047112  125004  	JMP I 4		; -> 047116   [047116]=010341 RET
047113  044327  	LDA -51
047114  017624  	STX I ,B ,X -154
047115  120746  	MPY ,B -32
047116  010341  	STT -37
;
; ---- FDATA (shared with MON 71B MCDES / 72B MCEES) ----
044327  146146  	RADD CLD SL DT                              <FDATA>
044330  012020  	STT ,X 20
044331  135027  	JPL I 27		; -> 044360   [044360]=000374 VDCSE,7WHO,ER237,GET0
044332  045027  	LDA I 27
044333  131005  	JAZ 5		; -> 044340
044334  054026  	LDX 26
044335  052275  	LDT ,X -103
044336  056232  	LDX ,X -146
044337  124020  	JMP 20		; -> 044357
044340  044411  	LDA ,B 11
044341  070022  	AND 22
044342  171100  	SAT 100
044343  142065  	SKP IF DA UEQ ST
044344  125020  	JMP I 20		; -> 044364   [044364]=010341 RET
044345  044411  	LDA ,B 11
044346  135017  	JPL I 17		; -> 044365   [044365]=010376 LOGPH
044347  142005  	SKP IF DA UEQ 0
044350  125014  	JMP I 14		; -> 044364   [044364]=010341 RET
044351  146157  	RADD CLD SA DX
044352  046003  	LDA ,X 3
044353  175335  	BSKP ONE 130 DA
044354  125010  	JMP I 10		; -> 044364                       <NKICK>   [044364]=010341 RET
044355  135011  	JPL I 11		; -> 044366                       <DALM1/2>   [044366]=004046 RTLPA,XSETB
044356  146106  	RADD CLD 0 DT
044357  125420  	JMP I ,B 20		; -> 044377
044360  000374  	STZ -4
044361  004004  	STA 4
044362  144200  	SWAP CM1 0 0                                <XP131/2>
044363  177700  	BORA 
044364  010341  	STT -37                                     <XDILF/2>
044365  010376  	STT -2
044366  004046  	STA 46

; UESUS at 106365B, 10 words (to the next FILSYS label 106377B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106365  021143  	STD I 143
106366  146145  	RADD CLD SL DA
106367  146131  	RADD CLD SB DD
106370  170032  	SAB 32
106371  135140  	JPL I 140		; -> 106531   ; ptr 106531 holds 003752 = resident:EMCOM/SPUSH
106372  044140  	LDA 140
106373  146035  	RADD SB DA
106374  171044  	SAT 44
106375  135136  	JPL I 136		; -> 106533   ; ptr 106533 holds 030104 = COPYS
106376  124066  	JMP 66		; -> 106464

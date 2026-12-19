; RBUF at 071771B, 19 words (to the next FILSYS label 072014B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

071771  021017  	STD I 17
071772  146145  	RADD CLD SL DA
071773  146131  	RADD CLD SB DD
071774  170006  	SAB 6
071775  135014  	JPL I 14		; -> 072011   ; ptr 072011 holds 003752 = resident:EMCOM/SPUSH
071776  054014  	LDX 14
071777  173401  	AAX 1
072000  046377  	LDA ,X -1
072001  131003  	JAZ 3		; -> 072004
072002  146157  	RADD CLD SA DX
072003  124375  	JMP -3		; -> 072000
072004  044400  	LDA ,B 0
072005  006377  	STA ,X -1
072006  170772  	SAA -6
072007  125004  	JMP I 4		; -> 072013   ; ptr 072013 holds 003776 = resident:SPOP
072010  147417  	ROP NOOP
072011  003752  	STZ I ,B ,X -26
072012  147510  	ROP NOOP
072013  003776  	STZ I ,B ,X -2

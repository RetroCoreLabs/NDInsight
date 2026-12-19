; INITQ at 034202B, 17 words (to the next FILSYS label 034223B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034202  021013  	STD I 13
034203  146145  	RADD CLD SL DA
034204  146131  	RADD CLD SB DD
034205  170011  	SAB 11
034206  135010  	JPL I 10		; -> 034216   ; ptr 034216 holds 003752 = resident:EMCOM/SPUSH
034207  135010  	JPL I 10		; -> 034217   ; ptr 034217 holds 004735 = resident:M1MEX/MTOMA
034210  135010  	JPL I 10		; -> 034220   ; ptr 034220 holds 026003 = INIQ
034211  055010  	LDX I 10
034212  002014  	STZ ,X 14
034213  170767  	SAA -11
034214  125006  	JMP I 6		; -> 034222   ; ptr 034222 holds 003776 = resident:SPOP
034215  147417  	ROP NOOP
034216  003752  	STZ I ,B ,X -26
034217  004735  	STA ,B -43
034220  026003  	LDD ,X 3
034221  004007  	STA 7
034222  003776  	STZ I ,B ,X -2

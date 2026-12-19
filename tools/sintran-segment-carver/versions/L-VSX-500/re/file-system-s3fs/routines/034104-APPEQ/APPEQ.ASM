; APPEQ at 034104B, 7 words (to the next FILSYS label 034113B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034104  021033  	STD I 33
034105  146145  	RADD CLD SL DA
034106  146131  	RADD CLD SB DD
034107  170013  	SAB 13
034110  135030  	JPL I 30		; -> 034140   ; ptr 034140 holds 003752 = resident:EMCOM/SPUSH
034111  044030  	LDA 30
034112  124007  	JMP 7		; -> 034121

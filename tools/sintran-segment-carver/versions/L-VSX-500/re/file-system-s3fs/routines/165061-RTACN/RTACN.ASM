; RTACN at 165061B, 10 words (to the next FILSYS label 165073B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165061  146645  	RSUB SL DA
165062  130006  	JAP 6		; -> 165070
165063  045022  	LDA I 22
165064  135024  	JPL I 24		; -> 165110   ; ptr 165110 holds 010506 = resident:UNLOC/XUNLO
165065  044024  	LDA 24
165066  124010  	JMP 10		; -> 165076
165067  124007  	JMP 7		; -> 165076
165070  021017  	STD I 17
165071  045014  	LDA I 14
165072  135016  	JPL I 16		; -> 165110   ; ptr 165110 holds 010506 = resident:UNLOC/XUNLO

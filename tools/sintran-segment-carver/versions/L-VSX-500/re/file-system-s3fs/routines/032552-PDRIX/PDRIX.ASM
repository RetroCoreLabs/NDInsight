; PDRIX at 032552B, 14 words (to the next FILSYS label 032570B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032552  146141  	RADD CLD SL DD
032553  135056  	JPL I 56		; -> 032631   ; ptr 032631 holds 040730 = OUTRC
032554  042151  	MIN ,X 151
032555  071145  	AND I 145
032556  061564  	ADD I ,B 164
032557  067562  	SUB I ,B ,X 162
032560  074440  	ORA ,B 40
032561  064556  	SUB ,B 156
032562  062145  	ADD ,X 145
032563  074072  	ORA 72
032564  020040  	STD 40
032565  020047  	STD 47
032566  044424  	LDA ,B 24
032567  124035  	JMP 35		; -> 032624

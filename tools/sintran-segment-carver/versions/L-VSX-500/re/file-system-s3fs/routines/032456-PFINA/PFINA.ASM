; PFINA at 032456B, 10 words (to the next FILSYS label 032470B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032456  146141  	RADD CLD SL DD
032457  135046  	JPL I 46		; -> 032525   ; ptr 032525 holds 040730 = OUTRC
032460  043151  	MIN I ,X 151
032461  066145  	SUB ,X 145
032462  020156  	STD 156
032463  060555  	ADD ,B 155
032464  062472  	ADD ,X ,B 72
032465  020040  	STD 40
032466  020047  	STD 47
032467  124027  	JMP 27		; -> 032516

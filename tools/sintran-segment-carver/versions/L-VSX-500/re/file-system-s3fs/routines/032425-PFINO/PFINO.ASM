; PFINO at 032425B, 11 words (to the next FILSYS label 032440B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032425  146141  	RADD CLD SL DD
032426  135077  	JPL I 77		; -> 032525   ; ptr 032525 holds 040730 = OUTRC
032427  043151  	MIN I ,X 151
032430  066145  	SUB ,X 145
032431  020156  	STD 156
032432  072555  	AND ,X ,B 155
032433  061145  	ADD I 145
032434  071072  	AND I 72
032435  020047  	STD 47
032436  044423  	LDA ,B 23
032437  125067  	JMP I 67		; -> 032526   ; ptr 032526 holds 032624 = POBIX+16

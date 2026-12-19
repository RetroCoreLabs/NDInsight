; POFIN at 032440B, 14 words (to the next FILSYS label 032456B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032440  146141  	RADD CLD SL DD
032441  135064  	JPL I 64		; -> 032525   ; ptr 032525 holds 040730 = OUTRC
032442  047560  	LDA I ,B ,X 160
032443  062556  	ADD ,X ,B 156
032444  020146  	STD 146
032445  064554  	SUB ,B 154
032446  062440  	ADD ,X ,B 40
032447  067165  	SUB I ,X 165
032450  066542  	SUB ,X ,B 142
032451  062562  	ADD ,X ,B 162
032452  035040  	LDF I 40
032453  023400  	STD I ,B ,X 0
032454  044423  	LDA ,B 23
032455  125051  	JMP I 51		; -> 032526   ; ptr 032526 holds 032624 = POBIX+16

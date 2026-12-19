; PUSNA at 032470B, 10 words (to the next FILSYS label 032502B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032470  146141  	RADD CLD SL DD
032471  135034  	JPL I 34		; -> 032525   ; ptr 032525 holds 040730 = OUTRC
032472  052563  	LDT ,X ,B 163
032473  062562  	ADD ,X ,B 162
032474  020156  	STD 156
032475  060555  	ADD ,B 155
032476  062472  	ADD ,X ,B 72
032477  020040  	STD 40
032500  020047  	STD 47
032501  124015  	JMP 15		; -> 032516

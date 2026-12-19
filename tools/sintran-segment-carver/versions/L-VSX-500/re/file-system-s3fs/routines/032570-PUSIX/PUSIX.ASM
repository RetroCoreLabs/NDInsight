; PUSIX at 032570B, 14 words (to the next FILSYS label 032606B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032570  146141  	RADD CLD SL DD
032571  135040  	JPL I 40		; -> 032631   ; ptr 032631 holds 040730 = OUTRC
032572  052563  	LDT ,X ,B 163
032573  062562  	ADD ,X ,B 162
032574  020151  	STD 151
032575  067144  	SUB I ,X 144
032576  062570  	ADD ,X ,B 170
032577  035040  	LDF I 40
032600  020040  	STD 40
032601  020040  	STD 40
032602  020040  	STD 40
032603  020047  	STD 47
032604  044425  	LDA ,B 25
032605  124017  	JMP 17		; -> 032624

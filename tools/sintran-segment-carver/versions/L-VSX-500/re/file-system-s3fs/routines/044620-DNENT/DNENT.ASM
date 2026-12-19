; DNENT at 044620B, 11 words (to the next FILSYS label 044633B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044620  044504  	LDA ,B 104
044621  047125  	LDA I ,X 125
044622  046502  	LDA ,X ,B 102
044623  042522  	MIN ,X ,B 122
044624  020117  	STD 117
044625  043040  	MIN I ,X 40
044626  042516  	MIN ,X ,B 116
044627  052122  	LDT ,X 122
044630  044505  	LDA ,B 105
044631  051472  	LDT I ,B 72
044632  020047  	STD 47

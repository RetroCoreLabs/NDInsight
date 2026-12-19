; NSPIT at 044000B, 5 words (to the next FILSYS label 044005B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044000  052524  	LDT ,X ,B 124
044001  020106  	STD 106
044002  044514  	LDA ,B 114
044003  042472  	MIN ,X ,B 72
044004  020047  	STD 47

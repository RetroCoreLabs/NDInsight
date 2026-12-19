; DTYPE at 044226B, 11 words (to the next FILSYS label 044241B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044226  051501  	LDT I ,B 101
044227  042105  	MIN ,X 105
044230  051524  	LDT I ,B 124
044231  044516  	LDA ,B 116
044232  040524  	MIN ,B 124
044233  044517  	LDA ,B 117
044234  047040  	LDA I ,X 40
044235  052131  	LDT ,X 131
044236  050105  	LDT 105
044237  035040  	LDF I 40
044240  023400  	STD I ,B ,X 0

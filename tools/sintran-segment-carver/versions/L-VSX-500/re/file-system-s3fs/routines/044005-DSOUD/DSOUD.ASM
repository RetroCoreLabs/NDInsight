; DSOUD at 044005B, 11 words (to the next FILSYS label 044020B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044005  051501  	LDT I ,B 101
044006  051517  	LDT I ,B 117
044007  052522  	LDT ,X ,B 122
044010  041505  	MIN I ,B 105
044011  020104  	STD 104
044012  044522  	LDA ,B 122
044013  042503  	MIN ,X ,B 103
044014  052117  	LDT ,X 117
044015  051131  	LDT I 131
044016  035040  	LDF I 40
044017  023400  	STD I ,B ,X 0

; DRSND at 044556B, 12 words (to the next FILSYS label 044572B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044556  051501  	LDT I ,B 101
044557  051105  	LDT I 105
044560  046517  	LDA ,X ,B 117
044561  052105  	LDT ,X 105
044562  020123  	STD 123
044563  054523  	LDX ,B 123
044564  052105  	LDT ,X 105
044565  046440  	LDA ,X ,B 40
044566  047101  	LDA I ,X 101
044567  046505  	LDA ,X ,B 105
044570  035040  	LDF I 40
044571  023400  	STD I ,B ,X 0

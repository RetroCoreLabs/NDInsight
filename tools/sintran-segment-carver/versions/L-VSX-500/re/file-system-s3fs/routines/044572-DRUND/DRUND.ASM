; DRUND at 044572B, 11 words (to the next FILSYS label 044605B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044572  051525  	LDT I ,B 125
044573  051105  	LDT I 105
044574  046517  	LDA ,X ,B 117
044575  052105  	LDT ,X 105
044576  020125  	STD 125
044577  051505  	LDT I ,B 105
044600  051040  	LDT I 40
044601  047101  	LDA I ,X 101
044602  046505  	LDA ,X ,B 105
044603  035040  	LDF I 40
044604  023400  	STD I ,B ,X 0

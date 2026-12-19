; DDESF at 044045B, 11 words (to the next FILSYS label 044060B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044045  051506  	LDT I ,B 106
044046  042105  	MIN ,X 105
044047  051524  	LDT I ,B 124
044050  044516  	LDA ,B 116
044051  040524  	MIN ,B 124
044052  044517  	LDA ,B 117
044053  047040  	LDA I ,X 40
044054  043111  	MIN I ,X 111
044055  046105  	LDA ,X 105
044056  035040  	LDF I 40
044057  023400  	STD I ,B ,X 0

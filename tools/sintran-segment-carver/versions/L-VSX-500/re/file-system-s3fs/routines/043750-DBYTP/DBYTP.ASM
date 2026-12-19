; DBYTP at 043750B, 12 words (to the next FILSYS label 043764B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043750  044502  	LDA ,B 102
043751  041131  	MIN I 131
043752  052105  	LDT ,X 105
043753  020120  	STD 120
043754  047511  	LDA I ,B ,X 111
043755  047124  	LDA I ,X 124
043756  042522  	MIN ,X ,B 122
043757  020050  	STD 50
043760  047503  	LDA I ,B ,X 103
043761  052051  	LDT ,X 51
043762  035040  	LDF I 40
043763  023400  	STD I ,B ,X 0

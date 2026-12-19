; DPAGE at 043503B, 12 words (to the next FILSYS label 043517B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043503  044502  	LDA ,B 102
043504  050101  	LDT 101
043505  043505  	MIN I ,B ,X 105
043506  020101  	STD 101
043507  042104  	MIN ,X 104
043510  051105  	LDT I 105
043511  051523  	LDT I ,B 123
043512  020050  	STD 50
043513  047503  	LDA I ,B ,X 103
043514  052051  	LDT ,X 51
043515  035040  	LDF I 40
043516  023400  	STD I ,B ,X 0

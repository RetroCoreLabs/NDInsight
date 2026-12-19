; DNUCO at 044122B, 11 words (to the next FILSYS label 044135B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044122  044504  	LDA ,B 104
044123  047125  	LDA I ,X 125
044124  046502  	LDA ,X ,B 102
044125  042522  	MIN ,X ,B 122
044126  020117  	STD 117
044127  043040  	MIN I ,X 40
044130  041517  	MIN I ,B 117
044131  050111  	LDT 111
044132  042523  	MIN ,X ,B 123
044133  035040  	LDF I 40
044134  023400  	STD I ,B ,X 0

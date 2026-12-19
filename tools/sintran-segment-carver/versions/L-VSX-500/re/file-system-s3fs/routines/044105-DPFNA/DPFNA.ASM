; DPFNA at 044105B, 13 words (to the next FILSYS label 044122B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044105  051506  	LDT I ,B 106
044106  050105  	LDT 105
044107  051111  	LDT I 111
044110  050110  	LDT 110
044111  042522  	MIN ,X ,B 122
044112  040514  	MIN ,B 114
044113  020106  	STD 106
044114  044514  	LDA ,B 114
044115  042440  	MIN ,X ,B 40
044116  047101  	LDA I ,X 101
044117  046505  	LDA ,X ,B 105
044120  035040  	LDF I 40
044121  023400  	STD I ,B ,X 0

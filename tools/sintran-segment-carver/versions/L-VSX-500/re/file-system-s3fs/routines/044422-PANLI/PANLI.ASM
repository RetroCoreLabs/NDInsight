; PANLI at 044422B, 10 words (to the next FILSYS label 044434B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044422  044504  	LDA ,B 104
044423  047125  	LDA I ,X 125
044424  046502  	LDA ,X ,B 102
044425  042522  	MIN ,X ,B 122
044426  020117  	STD 117
044427  043040  	MIN I ,X 40
044430  046111  	LDA ,X 111
044431  047105  	LDA I ,X 105
044432  051472  	LDT I ,B 72
044433  020047  	STD 47

; DNOBL at 044633B, 14 words (to the next FILSYS label 044651B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044633  044504  	LDA ,B 104
044634  047125  	LDA I ,X 125
044635  046502  	LDA ,X ,B 102
044636  042522  	MIN ,X ,B 122
044637  020117  	STD 117
044640  043040  	MIN I ,X 40
044641  047502  	LDA I ,B ,X 102
044642  045105  	LDA I 105
044643  041524  	MIN I ,B 124
044644  020102  	STD 102
044645  046117  	LDA ,X 117
044646  041513  	MIN I ,B 113
044647  051472  	LDT I ,B 72
044650  020047  	STD 47

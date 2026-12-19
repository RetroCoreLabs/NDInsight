; PNPAG at 044410B, 10 words (to the next FILSYS label 044422B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044410  044504  	LDA ,B 104
044411  047125  	LDA I ,X 125
044412  046502  	LDA ,X ,B 102
044413  042522  	MIN ,X ,B 122
044414  020117  	STD 117
044415  043040  	MIN I ,X 40
044416  050101  	LDT 101
044417  043505  	MIN I ,B ,X 105
044420  051472  	LDT I ,B 72
044421  020047  	STD 47

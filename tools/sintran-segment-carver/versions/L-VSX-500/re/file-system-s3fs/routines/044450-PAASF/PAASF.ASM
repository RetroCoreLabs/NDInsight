; PAASF at 044450B, 11 words (to the next FILSYS label 044463B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044450  051506  	LDT I ,B 106
044451  040520  	MIN ,B 120
044452  050105  	LDT 105
044453  047104  	LDA I ,X 104
044454  020101  	STD 101
044455  043124  	MIN I ,X 124
044456  042522  	MIN ,X ,B 122
044457  020106  	STD 106
044460  044514  	LDA ,B 114
044461  042472  	MIN ,X ,B 72
044462  020047  	STD 47

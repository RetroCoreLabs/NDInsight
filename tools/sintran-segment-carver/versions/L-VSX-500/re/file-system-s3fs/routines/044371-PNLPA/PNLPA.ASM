; PNLPA at 044371B, 15 words (to the next FILSYS label 044410B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044371  044504  	LDA ,B 104
044372  047125  	LDA I ,X 125
044373  046502  	LDA ,X ,B 102
044374  042522  	MIN ,X ,B 122
044375  020117  	STD 117
044376  043040  	MIN I ,X 40
044377  046111  	LDA ,X 111
044400  047105  	LDA I ,X 105
044401  051440  	LDT I ,B 40
044402  050105  	LDT 105
044403  051040  	LDT I 40
044404  050101  	LDT 101
044405  043505  	MIN I ,B ,X 105
044406  035040  	LDF I 40
044407  023400  	STD I ,B ,X 0

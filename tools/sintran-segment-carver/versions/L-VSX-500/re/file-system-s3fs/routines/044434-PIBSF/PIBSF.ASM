; PIBSF at 044434B, 12 words (to the next FILSYS label 044450B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044434  051506  	LDT I ,B 106
044435  044516  	LDA ,B 116
044436  051505  	LDT I ,B 105
044437  051124  	LDT I 124
044440  020102  	STD 102
044441  042506  	MIN ,X ,B 106
044442  047522  	LDA I ,B ,X 122
044443  042440  	MIN ,X ,B 40
044444  043111  	MIN I ,X 111
044445  046105  	LDA ,X 105
044446  035040  	LDF I 40
044447  023400  	STD I ,B ,X 0

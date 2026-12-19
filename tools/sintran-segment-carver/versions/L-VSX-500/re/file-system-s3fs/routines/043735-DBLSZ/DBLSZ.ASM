; DBLSZ at 043735B, 11 words (to the next FILSYS label 043750B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043735  044502  	LDA ,B 102
043736  041114  	MIN I 114
043737  047503  	LDA I ,B ,X 103
043740  045440  	LDA I ,B 40
043741  051511  	LDT I ,B 111
043742  055105  	LDX I 105
043743  020050  	STD 50
043744  047503  	LDA I ,B ,X 103
043745  052051  	LDT ,X 51
043746  035040  	LDF I 40
043747  023400  	STD I ,B ,X 0

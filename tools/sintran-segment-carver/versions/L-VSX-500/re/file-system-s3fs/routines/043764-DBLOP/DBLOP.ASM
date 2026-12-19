; DBLOP at 043764B, 9 words (to the next FILSYS label 043775B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043764  044504  	LDA ,B 104
043765  041114  	MIN I 114
043766  047503  	LDA I ,B ,X 103
043767  045440  	LDA I ,B 40
043770  047125  	LDA I ,X 125
043771  046502  	LDA ,X ,B 102
043772  042522  	MIN ,X ,B 122
043773  035040  	LDF I 40
043774  023400  	STD I ,B ,X 0

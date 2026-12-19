; DSPAC at 043343B, 10 words (to the next FILSYS label 043355B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043343  044504  	LDA ,B 104
043344  047125  	LDA I ,X 125
043345  046502  	LDA ,X ,B 102
043346  042522  	MIN ,X ,B 122
043347  020117  	STD 117
043350  043040  	MIN I ,X 40
043351  050101  	LDT 101
043352  043505  	MIN I ,B ,X 105
043353  051472  	LDT I ,B 72
043354  020047  	STD 47

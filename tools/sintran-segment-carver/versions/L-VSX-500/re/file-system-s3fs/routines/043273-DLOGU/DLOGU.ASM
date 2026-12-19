; DLOGU at 043273B, 8 words (to the next FILSYS label 043303B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043273  044504  	LDA ,B 104
043274  042105  	MIN ,X 105
043275  053111  	LDT I ,X 111
043276  041505  	MIN I ,B 105
043277  020125  	STD 125
043300  047111  	LDA I ,X 111
043301  052072  	LDT ,X 72
043302  020047  	STD 47

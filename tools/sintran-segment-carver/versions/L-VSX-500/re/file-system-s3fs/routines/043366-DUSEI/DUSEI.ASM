; DUSEI at 043366B, 8 words (to the next FILSYS label 043376B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043366  044504  	LDA ,B 104
043367  052523  	LDT ,X ,B 123
043370  042522  	MIN ,X ,B 122
043371  020111  	STD 111
043372  047104  	LDA I ,X 104
043373  042530  	MIN ,X ,B 130
043374  035040  	LDF I 40
043375  023400  	STD I ,B ,X 0

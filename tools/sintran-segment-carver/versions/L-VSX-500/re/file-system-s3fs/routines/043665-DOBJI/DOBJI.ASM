; DOBJI at 043665B, 9 words (to the next FILSYS label 043676B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043665  044504  	LDA ,B 104
043666  047502  	LDA I ,B ,X 102
043667  045105  	LDA I 105
043670  041524  	MIN I ,B 124
043671  020111  	STD 111
043672  047104  	LDA I ,X 104
043673  042530  	MIN ,X ,B 130
043674  035040  	LDF I 40
043675  023400  	STD I ,B ,X 0

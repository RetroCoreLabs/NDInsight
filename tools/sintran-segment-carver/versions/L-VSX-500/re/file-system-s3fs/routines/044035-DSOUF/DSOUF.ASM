; DSOUF at 044035B, 8 words (to the next FILSYS label 044045B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044035  051506  	LDT I ,B 106
044036  051517  	LDT I ,B 117
044037  052522  	LDT ,X ,B 122
044040  041505  	MIN I ,B 105
044041  020106  	STD 106
044042  044514  	LDA ,B 114
044043  042472  	MIN ,X ,B 72
044044  020047  	STD 47

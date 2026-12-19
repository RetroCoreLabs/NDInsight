; DNUSE at 043355B, 9 words (to the next FILSYS label 043366B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043355  051501  	LDT I ,B 101
043356  047105  	LDA I ,X 105
043357  053440  	LDT I ,B ,X 40
043360  052523  	LDT ,X ,B 123
043361  042522  	MIN ,X ,B 122
043362  020116  	STD 116
043363  040515  	MIN ,B 115
043364  042472  	MIN ,X ,B 72
043365  020047  	STD 47

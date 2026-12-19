; SCDEV at 044074B, 9 words (to the next FILSYS label 044105B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044074  051501  	LDT I ,B 101
044075  051517  	LDT I ,B 117
044076  052522  	LDT ,X ,B 122
044077  041505  	MIN I ,B 105
044100  020104  	STD 104
044101  042526  	MIN ,X ,B 126
044102  044503  	LDA ,B 103
044103  042472  	MIN ,X ,B 72
044104  020047  	STD 47

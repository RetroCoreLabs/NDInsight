; STYPE at 044204B, 8 words (to the next FILSYS label 044214B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044204  051501  	LDT I ,B 101
044205  051517  	LDT I ,B 117
044206  052522  	LDT ,X ,B 122
044207  041505  	MIN I ,B 105
044210  020124  	STD 124
044211  054520  	LDX ,B 120
044212  042472  	MIN ,X ,B 72
044213  020047  	STD 47

; GDIEN at 107111B, 3 words (to the next FILSYS label 107114B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

107111  174020  	BSET ZRO SSK
107112  174070  	BSET ZRO SSM
107113  124003  	JMP 3		; -> 107116

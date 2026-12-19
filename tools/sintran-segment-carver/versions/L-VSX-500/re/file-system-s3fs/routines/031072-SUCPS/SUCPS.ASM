; SUCPS at 031072B, 3 words (to the next FILSYS label 031075B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

031072  174020  	BSET ZRO SSK
031073  174070  	BSET ZRO SSM
031074  124003  	JMP 3		; -> 031077

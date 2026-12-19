; DSDEV at 044060B, 12 words (to the next FILSYS label 044074B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044060  051501  	LDT I ,B 101
044061  042105  	MIN ,X 105
044062  051524  	LDT I ,B 124
044063  044516  	LDA ,B 116
044064  040524  	MIN ,B 124
044065  044517  	LDA ,B 117
044066  047040  	LDA I ,X 40
044067  042105  	MIN ,X 105
044070  053111  	LDT I ,X 111
044071  041505  	MIN I ,B 105
044072  035040  	LDF I 40
044073  023400  	STD I ,B ,X 0

; WRIQ at 026130B, 4 words (to the next FILSYS label 026134B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026130  174020  	BSET ZRO SSK
026131  045014  	LDA I 14
026132  146151  	RADD CLD SA DD
026133  124046  	JMP 46		; -> 026201

; LIOPF at 124000B, 2 words (to the next FILSYS label 124002B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

124000  174020  	BSET ZRO SSK
124001  124002  	JMP 2		; -> 124003

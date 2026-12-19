; REAQ at 026125B, 3 words (to the next FILSYS label 026130B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026125  174020  	BSET ZRO SSK
026126  146101  	RADD CLD 0 DD
026127  124052  	JMP 52		; -> 026201

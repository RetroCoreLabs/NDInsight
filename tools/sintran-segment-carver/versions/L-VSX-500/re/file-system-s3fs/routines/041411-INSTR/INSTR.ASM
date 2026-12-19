; INSTR at 041411B, 2 words (to the next FILSYS label 041413B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

041411  174020  	BSET ZRO SSK
041412  124002  	JMP 2		; -> 041414

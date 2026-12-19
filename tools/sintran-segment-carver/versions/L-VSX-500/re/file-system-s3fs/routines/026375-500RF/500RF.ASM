; 500RF at 026375B, 4 words (to the next FILSYS label 026401B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026375  170402  	SAA 2
026376  006027  	STA ,X 27
026377  146105  	RADD CLD 0 DA
026400  124011  	JMP 11		; -> 026411

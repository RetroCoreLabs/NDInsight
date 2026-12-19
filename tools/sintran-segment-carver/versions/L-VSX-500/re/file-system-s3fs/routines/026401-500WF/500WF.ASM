; 500WF at 026401B, 4 words (to the next FILSYS label 026405B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026401  170402  	SAA 2
026402  006027  	STA ,X 27
026403  170401  	SAA 1
026404  124005  	JMP 5		; -> 026411

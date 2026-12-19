; 500MT at 026351B, 3 words (to the next FILSYS label 026354B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026351  170402  	SAA 2
026352  006027  	STA ,X 27
026353  124002  	JMP 2		; -> 026355

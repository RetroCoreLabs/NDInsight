; MCRFI at 115430B, 3 words (to the next FILSYS label 115433B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

115430  174020  	BSET ZRO SSK
115431  174270  	BSET ONE SSM
115432  124006  	JMP 6		; -> 115440

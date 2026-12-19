; PRSTR at 165055B, 4 words (to the next FILSYS label 165061B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165055  025032  	LDD I 32
165056  146661  	RSUB ST DD
165057  147155  	RADD ADC CLD SA DA
165060  172777  	AAA -1

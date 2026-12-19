; GESTR at 165050B, 5 words (to the next FILSYS label 165055B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165050  045035  	LDA I 35
165051  135035  	JPL I 35		; -> 165106   ; ptr 165106 holds 010500 = resident:LOCK/XLOCK
165052  024406  	LDD ,B 6
165053  146154  	RADD CLD SA DL
165054  146116  	RADD CLD SD DT

; GFIAC at 057771B, 7 words (to the next FILSYS label 060000B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

057771  021134  	STD I 134
057772  146145  	RADD CLD SL DA
057773  146131  	RADD CLD SB DD
057774  170024  	SAB 24
057775  135131  	JPL I 131		; -> 060126   ; ptr 060126 holds 003752 = resident:EMCOM/SPUSH
057776  146175  	RADD CLD SX DA
057777  070130  	AND 130

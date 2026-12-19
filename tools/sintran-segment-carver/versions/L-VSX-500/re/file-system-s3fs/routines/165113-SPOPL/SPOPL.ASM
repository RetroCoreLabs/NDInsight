; SPOPL at 165113B, 8 words (to the next FILSYS label 165123B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165113  021040  	STD I 40
165114  146145  	RADD CLD SL DA
165115  146131  	RADD CLD SB DD
165116  170006  	SAB 6
165117  135035  	JPL I 35		; -> 165154   ; ptr 165154 holds 003752 = resident:EMCOM/SPUSH
165120  135035  	JPL I 35		; -> 165155   ; ptr 165155 holds 040730 = OUTRC
165121  022047  	STD ,X 47
165122  025034  	LDD I 34

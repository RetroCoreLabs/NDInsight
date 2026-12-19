; INCTS at 101120B, 7 words (to the next FILSYS label 101127B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

101120  021047  	STD I 47
101121  146145  	RADD CLD SL DA
101122  146131  	RADD CLD SB DD
101123  170007  	SAB 7
101124  135044  	JPL I 44		; -> 101170   ; ptr 101170 holds 003752 = resident:EMCOM/SPUSH
101125  170401  	SAA 1
101126  124007  	JMP 7		; -> 101135

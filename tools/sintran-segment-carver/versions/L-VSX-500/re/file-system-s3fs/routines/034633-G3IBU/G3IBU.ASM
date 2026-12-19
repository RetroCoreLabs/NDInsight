; G3IBU at 034633B, 8 words (to the next FILSYS label 034643B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034633  021036  	STD I 36
034634  146145  	RADD CLD SL DA
034635  146131  	RADD CLD SB DD
034636  170014  	SAB 14
034637  135033  	JPL I 33		; -> 034672   ; ptr 034672 holds 003752 = resident:EMCOM/SPUSH
034640  170402  	SAA 2
034641  004411  	STA ,B 11
034642  124010  	JMP 10		; -> 034652

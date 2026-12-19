; MDEAB at 061044B, 11 words (to the next FILSYS label 061057B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

061044  021137  	STD I 137
061045  146145  	RADD CLD SL DA
061046  146131  	RADD CLD SB DD
061047  170032  	SAB 32
061050  135134  	JPL I 134		; -> 061204   ; ptr 061204 holds 003752 = resident:EMCOM/SPUSH
061051  146115  	RADD CLD SD DA
061052  004427  	STA ,B 27
061053  170402  	SAA 2
061054  004407  	STA ,B 7
061055  044401  	LDA ,B 1
061056  124034  	JMP 34		; -> 061112

; OUTST at 041013B, 7 words (to the next FILSYS label 041022B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

041013  021047  	STD I 47
041014  146145  	RADD CLD SL DA
041015  146131  	RADD CLD SB DD
041016  170007  	SAB 7
041017  135044  	JPL I 44		; -> 041063   ; ptr 041063 holds 003752 = resident:EMCOM/SPUSH
041020  045044  	LDA I 44
041021  124007  	JMP 7		; -> 041030

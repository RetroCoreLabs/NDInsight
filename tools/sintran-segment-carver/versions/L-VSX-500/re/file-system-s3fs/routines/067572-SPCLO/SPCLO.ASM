; SPCLO at 067572B, 8 words (to the next FILSYS label 067602B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

067572  021131  	STD I 131
067573  146145  	RADD CLD SL DA
067574  146131  	RADD CLD SB DD
067575  170164  	SAB 164
067576  135126  	JPL I 126		; -> 067724   ; ptr 067724 holds 003752 = resident:EMCOM/SPUSH
067577  170402  	SAA 2
067600  004442  	STA ,B 42
067601  124017  	JMP 17		; -> 067620

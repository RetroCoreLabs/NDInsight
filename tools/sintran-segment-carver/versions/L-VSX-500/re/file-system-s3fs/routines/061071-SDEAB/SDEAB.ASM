; SDEAB at 061071B, 8 words (to the next FILSYS label 061101B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

061071  021112  	STD I 112
061072  146145  	RADD CLD SL DA
061073  146131  	RADD CLD SB DD
061074  170032  	SAB 32
061075  135107  	JPL I 107		; -> 061204   ; ptr 061204 holds 003752 = resident:EMCOM/SPUSH
061076  000427  	STZ ,B 27
061077  170404  	SAA 4
061100  124010  	JMP 10		; -> 061110

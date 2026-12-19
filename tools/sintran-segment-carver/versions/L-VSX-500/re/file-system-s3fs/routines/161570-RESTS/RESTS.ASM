; RESTS at 161570B, 8 words (to the next FILSYS label 161600B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

161570  021030  	STD I 30
161571  146145  	RADD CLD SL DA
161572  146131  	RADD CLD SB DD
161573  170034  	SAB 34
161574  135025  	JPL I 25		; -> 161621   ; ptr 161621 holds 003752 = resident:EMCOM/SPUSH
161575  170402  	SAA 2
161576  004422  	STA ,B 22
161577  124031  	JMP 31		; -> 161630

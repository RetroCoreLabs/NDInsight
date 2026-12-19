; ABORS at 161600B, 8 words (to the next FILSYS label 161610B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

161600  021020  	STD I 20
161601  146145  	RADD CLD SL DA
161602  146131  	RADD CLD SB DD
161603  170034  	SAB 34
161604  135015  	JPL I 15		; -> 161621   ; ptr 161621 holds 003752 = resident:EMCOM/SPUSH
161605  170401  	SAA 1
161606  004422  	STA ,B 22
161607  124021  	JMP 21		; -> 161630

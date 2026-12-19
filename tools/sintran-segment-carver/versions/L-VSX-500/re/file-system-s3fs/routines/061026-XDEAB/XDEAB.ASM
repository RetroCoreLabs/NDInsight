; XDEAB at 061026B, 14 words (to the next FILSYS label 061044B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

061026  021155  	STD I 155
061027  146145  	RADD CLD SL DA
061030  146131  	RADD CLD SB DD
061031  170032  	SAB 32
061032  135152  	JPL I 152		; -> 061204   ; ptr 061204 holds 003752 = resident:EMCOM/SPUSH
061033  010406  	STT ,B 6
061034  014411  	STX ,B 11
061035  146115  	RADD CLD SD DA
061036  004412  	STA ,B 12
061037  156570  	SHA ZIN SHR 10
061040  004410  	STA ,B 10
061041  170401  	SAA 1
061042  004407  	STA ,B 7
061043  124151  	JMP 151		; -> 061214

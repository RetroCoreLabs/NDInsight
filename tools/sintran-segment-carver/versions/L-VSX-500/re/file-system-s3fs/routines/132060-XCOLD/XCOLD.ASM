; XCOLD at 132060B, 8 words (to the next FILSYS label 132070B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

132060  021155  	STD I 155
132061  146145  	RADD CLD SL DA
132062  146131  	RADD CLD SB DD
132063  170035  	SAB 35
132064  135152  	JPL I 152		; -> 132236   ; ptr 132236 holds 003752 = resident:EMCOM/SPUSH
132065  171001  	SAT 1
132066  010417  	STT ,B 17
132067  124020  	JMP 20		; -> 132107

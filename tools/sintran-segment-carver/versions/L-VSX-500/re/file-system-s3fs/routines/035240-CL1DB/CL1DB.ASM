; CL1DB at 035240B, 8 words (to the next FILSYS label 035250B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

035240  021115  	STD I 115
035241  146145  	RADD CLD SL DA
035242  146131  	RADD CLD SB DD
035243  170011  	SAB 11
035244  135112  	JPL I 112		; -> 035356   ; ptr 035356 holds 003752 = resident:EMCOM/SPUSH
035245  170401  	SAA 1
035246  004410  	STA ,B 10
035247  124010  	JMP 10		; -> 035257

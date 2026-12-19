; STPRI at 161610B, 10 words (to the next FILSYS label 161622B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

161610  021010  	STD I 10
161611  146145  	RADD CLD SL DA
161612  146131  	RADD CLD SB DD
161613  170034  	SAB 34
161614  135005  	JPL I 5		; -> 161621   ; ptr 161621 holds 003752 = resident:EMCOM/SPUSH
161615  170403  	SAA 3
161616  004422  	STA ,B 22
161617  124011  	JMP 11		; -> 161630
161620  147417  	ROP NOOP
161621  003752  	STZ I ,B ,X -26

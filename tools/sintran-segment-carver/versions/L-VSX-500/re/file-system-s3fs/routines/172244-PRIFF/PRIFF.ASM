; PRIFF at 172244B, 11 words (to the next FILSYS label 172257B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

172244  146147  	RADD CLD SL DX
172245  044402  	LDA ,B 2
172246  135055  	JPL I 55		; -> 172323   ; ptr 172323 holds 010376 = resident:LOGPH
172247  131003  	JAZ 3		; -> 172252
172250  140001  	SKP IF DD EQL 0
172251  124002  	JMP 2		; -> 172253
172252  124364  	JMP -14		; -> 172236
172253  146136  	RADD CLD SB DT
172254  146113  	RADD CLD SD DB
172255  146174  	RADD CLD SX DL
172256  146142  	EXIT

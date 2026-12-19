; XSVCA at 123510B, 13 words (to the next FILSYS label 123525B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

123510  055011  	LDX I 11
123511  002014  	STZ ,X 14
123512  002021  	STZ ,X 21
123513  146147  	RADD CLD SL DX
123514  045006  	LDA I 6
123515  131403  	JAF 3		; -> 123520
123516  171005  	SAT 5
123517  135004  	JPL I 4		; -> 123523   ; ptr 123523 holds 004762 = resident:M2MEX
123520  146172  	RADD CLD SX DP
123521  004007  	STA 7
123522  004004  	STA 4
123523  004762  	STA ,B -16
123524  004735  	STA ,B -43

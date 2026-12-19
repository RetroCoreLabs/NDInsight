; XRSCA at 123473B, 13 words (to the next FILSYS label 123510B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

123473  044432  	LDA ,B 32
123474  055025  	LDX I 25
123475  006021  	STA ,X 21
123476  050444  	LDT ,B 44
123477  012014  	STT ,X 14
123500  146147  	RADD CLD SL DX
123501  045021  	LDA I 21
123502  131404  	JAF 4		; -> 123506
123503  050445  	LDT ,B 45
123504  135017  	JPL I 17		; -> 123523   ; ptr 123523 holds 004762 = resident:M2MEX
123505  124002  	JMP 2		; -> 123507
123506  135016  	JPL I 16		; -> 123524   ; ptr 123524 holds 004735 = resident:M1MEX/MTOMA
123507  146172  	RADD CLD SX DP

; EDIER at 106121B, 15 words (to the next FILSYS label 106140B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106121  124007  	JMP 7		; -> 106130
106122  044061  	LDA 61
106123  146035  	RADD SB DA
106124  171026  	SAT 26
106125  054402  	LDX ,B 2
106126  135054  	JPL I 54		; -> 106202   ; ptr 106202 holds 031075 = USCPS
106127  124045  	JMP 45		; -> 106174
106130  054050  	LDX 50
106131  146037  	RADD SB DX
106132  044523  	LDA ,B 123
106133  131404  	JAF 4		; -> 106137
106134  135050  	JPL I 50		; -> 106204   ; ptr 106204 holds 120067 = MODLF
106135  124037  	JMP 37		; -> 106174
106136  124033  	JMP 33		; -> 106171
106137  044523  	LDA ,B 123

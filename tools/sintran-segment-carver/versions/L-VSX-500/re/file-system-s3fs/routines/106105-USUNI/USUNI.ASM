; USUNI at 106105B, 11 words (to the next FILSYS label 106120B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106105  124002  	JMP 2		; -> 106107
106106  146105  	RADD CLD 0 DA
106107  004523  	STA ,B 123
106110  044070  	LDA 70
106111  146035  	RADD SB DA
106112  050067  	LDT 67
106113  054400  	LDX ,B 0
106114  135066  	JPL I 66		; -> 106202   ; ptr 106202 holds 031075 = USCPS
106115  124057  	JMP 57		; -> 106174
106116  044523  	LDA ,B 123
106117  171001  	SAT 1

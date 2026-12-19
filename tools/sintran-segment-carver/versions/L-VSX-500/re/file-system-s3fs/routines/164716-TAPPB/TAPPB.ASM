; TAPPB at 164716B, 8 words (to the next FILSYS label 164726B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164716  050413  	LDT ,B 13
164717  142065  	SKP IF DA UEQ ST
164720  124007  	JMP 7		; -> 164727
164721  044412  	LDA ,B 12
164722  142065  	SKP IF DA UEQ ST
164723  124004  	JMP 4		; -> 164727
164724  044414  	LDA ,B 14
164725  004412  	STA ,B 12

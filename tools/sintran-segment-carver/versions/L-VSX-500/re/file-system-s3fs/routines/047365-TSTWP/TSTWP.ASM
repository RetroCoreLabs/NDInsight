; TSTWP at 047365B, 13 words (to the next FILSYS label 047402B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

047365  171175  	SAT 175
047366  142065  	SKP IF DA UEQ ST
047367  124007  	JMP 7		; -> 047376
047370  171106  	SAT 106
047371  142065  	SKP IF DA UEQ ST
047372  124004  	JMP 4		; -> 047376
047373  171154  	SAT 154
047374  140065  	SKP IF DA EQL ST
047375  124004  	JMP 4		; -> 047401
047376  040404  	MIN ,B 4
047377  146404  	RADD AD1 0 DL
047400  146542  	RADD AD1 CLD SL DP
047401  146142  	EXIT

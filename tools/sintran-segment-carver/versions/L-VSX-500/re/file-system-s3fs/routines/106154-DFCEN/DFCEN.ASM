; DFCEN at 106154B, 4 words (to the next FILSYS label 106160B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106154  044402  	LDA ,B 2
106155  135031  	JPL I 31		; -> 106206   ; ptr 106206 holds 120470 = MSPER
106156  124016  	JMP 16		; -> 106174
106157  124012  	JMP 12		; -> 106171

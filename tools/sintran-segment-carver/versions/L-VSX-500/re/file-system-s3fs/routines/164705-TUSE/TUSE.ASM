; TUSE at 164705B, 9 words (to the next FILSYS label 164716B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164705  124365  	JMP -13		; -> 164672
164706  004402  	STA ,B 2
164707  124373  	JMP -5		; -> 164702
164710  004402  	STA ,B 2
164711  050557  	LDT ,B 157
164712  135026  	JPL I 26		; -> 164740   ; ptr 164740 holds 034062 = UNLCQ
164713  124365  	JMP -13		; -> 164700
164714  124364  	JMP -14		; -> 164700
164715  044410  	LDA ,B 10

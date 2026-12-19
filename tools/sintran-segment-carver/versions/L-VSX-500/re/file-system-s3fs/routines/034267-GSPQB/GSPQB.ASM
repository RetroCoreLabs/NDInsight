; GSPQB at 034267B, 14 words (to the next FILSYS label 034305B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034267  021026  	STD I 26
034270  146145  	RADD CLD SL DA
034271  146131  	RADD CLD SB DD
034272  170006  	SAB 6
034273  135023  	JPL I 23		; -> 034316   ; ptr 034316 holds 003752 = resident:EMCOM/SPUSH
034274  044023  	LDA 23
034275  135023  	JPL I 23		; -> 034320   ; ptr 034320 holds 034643 = G3BUF
034276  124005  	JMP 5		; -> 034303
034277  020402  	STD ,B 2
034300  040404  	MIN ,B 4
034301  170772  	SAA -6
034302  125017  	JMP I 17		; -> 034321   ; ptr 034321 holds 003776 = resident:SPOP
034303  004402  	STA ,B 2
034304  124375  	JMP -3		; -> 034301

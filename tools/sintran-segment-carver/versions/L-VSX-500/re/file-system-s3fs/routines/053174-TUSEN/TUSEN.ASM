; TUSEN at 053174B, 19 words (to the next FILSYS label 053217B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

053174  021016  	STD I 16
053175  146145  	RADD CLD SL DA
053176  146131  	RADD CLD SB DD
053177  170006  	SAB 6
053200  135013  	JPL I 13		; -> 053213   ; ptr 053213 holds 003752 = resident:EMCOM/SPUSH
053201  045013  	LDA I 13
053202  130003  	JAP 3		; -> 053205
053203  170462  	SAA 62
053204  124003  	JMP 3		; -> 053207
053205  040404  	MIN ,B 4
053206  070007  	AND 7
053207  004402  	STA ,B 2
053210  170772  	SAA -6
053211  125005  	JMP I 5		; -> 053216   ; ptr 053216 holds 003776 = resident:SPOP
053212  147417  	ROP NOOP
053213  003752  	STZ I ,B ,X -26
053214  146274  	RADD CM1 SX DL
053215  000377  	STZ -1
053216  003776  	STZ I ,B ,X -2

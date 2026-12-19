; CHDAV at 040265B, 19 words (to the next FILSYS label 040310B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

040265  021017  	STD I 17
040266  146145  	RADD CLD SL DA
040267  146131  	RADD CLD SB DD
040270  170006  	SAB 6
040271  135014  	JPL I 14		; -> 040305   ; ptr 040305 holds 003752 = resident:EMCOM/SPUSH
040272  135014  	JPL I 14		; -> 040306   ; ptr 040306 holds 030225 = GDIRA
040273  046027  	LDA ,X 27
040274  175175  	BSKP ZRO 170 DA
040275  124003  	JMP 3		; -> 040300
040276  040404  	MIN ,B 4
040277  124003  	JMP 3		; -> 040302
040300  170470  	SAA 70
040301  004402  	STA ,B 2
040302  170772  	SAA -6
040303  125004  	JMP I 4		; -> 040307   ; ptr 040307 holds 003776 = resident:SPOP
040304  147417  	ROP NOOP
040305  003752  	STZ I ,B ,X -26
040306  030225  	STF -153
040307  003776  	STZ I ,B ,X -2

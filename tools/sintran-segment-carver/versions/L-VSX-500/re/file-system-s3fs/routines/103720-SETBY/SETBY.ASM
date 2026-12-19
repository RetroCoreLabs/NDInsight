; SETBY at 103720B, 13 words (to the next FILSYS label 103735B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

103720  021103  	STD I 103
103721  146145  	RADD CLD SL DA
103722  146131  	RADD CLD SB DD
103723  170006  	SAB 6
103724  135100  	JPL I 100		; -> 104024   ; ptr 104024 holds 003752 = resident:EMCOM/SPUSH
103725  011100  	STT I 100
103726  135101  	JPL I 101		; -> 104027   ; ptr 104027 holds 072622 = SBYTE
103727  124004  	JMP 4		; -> 103733
103730  040404  	MIN ,B 4
103731  170772  	SAA -6
103732  125076  	JMP I 76		; -> 104030   ; ptr 104030 holds 003776 = resident:SPOP
103733  004402  	STA ,B 2
103734  124375  	JMP -3		; -> 103731

; SBSIZ at 103752B, 13 words (to the next FILSYS label 103767B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

103752  021051  	STD I 51
103753  146145  	RADD CLD SL DA
103754  146131  	RADD CLD SB DD
103755  170006  	SAB 6
103756  135046  	JPL I 46		; -> 104024   ; ptr 104024 holds 003752 = resident:EMCOM/SPUSH
103757  011046  	STT I 46
103760  135052  	JPL I 52		; -> 104032   ; ptr 104032 holds 072351 = SBLSZ
103761  124004  	JMP 4		; -> 103765
103762  040404  	MIN ,B 4
103763  170772  	SAA -6
103764  125044  	JMP I 44		; -> 104030   ; ptr 104030 holds 003776 = resident:SPOP
103765  004402  	STA ,B 2
103766  124375  	JMP -3		; -> 103763

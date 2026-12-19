; SETBC at 103735B, 13 words (to the next FILSYS label 103752B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

103735  021066  	STD I 66
103736  146145  	RADD CLD SL DA
103737  146131  	RADD CLD SB DD
103740  170006  	SAB 6
103741  135063  	JPL I 63		; -> 104024   ; ptr 104024 holds 003752 = resident:EMCOM/SPUSH
103742  011063  	STT I 63
103743  135066  	JPL I 66		; -> 104031   ; ptr 104031 holds 072072 = SBLOP
103744  124004  	JMP 4		; -> 103750
103745  040404  	MIN ,B 4
103746  170772  	SAA -6
103747  125061  	JMP I 61		; -> 104030   ; ptr 104030 holds 003776 = resident:SPOP
103750  004402  	STA ,B 2
103751  124375  	JMP -3		; -> 103746

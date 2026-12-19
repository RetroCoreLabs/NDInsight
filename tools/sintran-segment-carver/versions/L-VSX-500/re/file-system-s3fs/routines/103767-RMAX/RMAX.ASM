; RMAX at 103767B, 14 words (to the next FILSYS label 104005B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

103767  021034  	STD I 34
103770  146145  	RADD CLD SL DA
103771  146131  	RADD CLD SB DD
103772  170006  	SAB 6
103773  135031  	JPL I 31		; -> 104024   ; ptr 104024 holds 003752 = resident:EMCOM/SPUSH
103774  011031  	STT I 31
103775  135036  	JPL I 36		; -> 104033   ; ptr 104033 holds 072016 = RMAXB
103776  124005  	JMP 5		; -> 104003
103777  020402  	STD ,B 2
104000  040404  	MIN ,B 4
104001  170772  	SAA -6
104002  125026  	JMP I 26		; -> 104030   ; ptr 104030 holds 003776 = resident:SPOP
104003  004402  	STA ,B 2
104004  124375  	JMP -3		; -> 104001

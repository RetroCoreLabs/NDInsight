; ACOPY at 030150B, 12 words (to the next FILSYS label 030164B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030150  021010  	STD I 10
030151  146145  	RADD CLD SL DA
030152  146131  	RADD CLD SB DD
030153  170006  	SAB 6
030154  135005  	JPL I 5		; -> 030161   ; ptr 030161 holds 003752 = resident:EMCOM/SPUSH
030155  135005  	JPL I 5		; -> 030162   ; ptr 030162 holds 001557 = resident:COPFU
030156  170772  	SAA -6
030157  125004  	JMP I 4		; -> 030163   ; ptr 030163 holds 003776 = resident:SPOP
030160  147417  	ROP NOOP
030161  003752  	STZ I ,B ,X -26
030162  001557  	STZ I ,B 157
030163  003776  	STZ I ,B ,X -2

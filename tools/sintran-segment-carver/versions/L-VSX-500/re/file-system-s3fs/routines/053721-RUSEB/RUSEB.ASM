; RUSEB at 053721B, 15 words (to the next FILSYS label 053740B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

053721  021012  	STD I 12
053722  146145  	RADD CLD SL DA
053723  146131  	RADD CLD SB DD
053724  170006  	SAB 6
053725  135007  	JPL I 7		; -> 053734   ; ptr 053734 holds 003752 = resident:EMCOM/SPUSH
053726  135007  	JPL I 7		; -> 053735   ; ptr 053735 holds 053243 = FUSEB
053727  046000  	LDA ,X 0
053730  135006  	JPL I 6		; -> 053736   ; ptr 053736 holds 010506 = resident:UNLOC/XUNLO
053731  170772  	SAA -6
053732  125005  	JMP I 5		; -> 053737   ; ptr 053737 holds 003776 = resident:SPOP
053733  147417  	ROP NOOP
053734  003752  	STZ I ,B ,X -26
053735  053243  	LDT I ,X -135
053736  010506  	STT ,B 106
053737  003776  	STZ I ,B ,X -2

; DDMUL at 034006B, 20 words (to the next FILSYS label 034032B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034006  021020  	STD I 20
034007  146145  	RADD CLD SL DA
034010  146131  	RADD CLD SB DD
034011  170010  	SAB 10
034012  135015  	JPL I 15		; -> 034027   ; ptr 034027 holds 003752 = resident:EMCOM/SPUSH
034013  146176  	RADD CLD SX DT
034014  135014  	JPL I 14		; -> 034030   ; ptr 034030 holds 033761 = DMULT
034015  020406  	STD ,B 6
034016  050401  	LDT ,B 1
034017  135011  	JPL I 11		; -> 034030   ; ptr 034030 holds 033761 = DMULT
034020  146117  	RADD CLD SD DX
034021  024406  	LDD ,B 6
034022  146075  	RADD SX DA
034023  020402  	STD ,B 2
034024  170770  	SAA -10
034025  125004  	JMP I 4		; -> 034031   ; ptr 034031 holds 003776 = resident:SPOP
034026  147417  	ROP NOOP
034027  003752  	STZ I ,B ,X -26
034030  033761  	STF I ,B ,X -17
034031  003776  	STZ I ,B ,X -2

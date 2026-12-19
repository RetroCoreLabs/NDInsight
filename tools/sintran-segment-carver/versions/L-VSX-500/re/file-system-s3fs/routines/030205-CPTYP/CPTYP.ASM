; CPTYP at 030205B, 16 words (to the next FILSYS label 030225B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030205  021013  	STD I 13
030206  146145  	RADD CLD SL DA
030207  146131  	RADD CLD SB DD
030210  170006  	SAB 6
030211  135010  	JPL I 10		; -> 030221   ; ptr 030221 holds 003752 = resident:EMCOM/SPUSH
030212  146157  	RADD CLD SA DX
030213  044007  	LDA 7
030214  171004  	SAT 4
030215  135006  	JPL I 6		; -> 030223   ; ptr 030223 holds 030104 = COPYS
030216  170772  	SAA -6
030217  125005  	JMP I 5		; -> 030224   ; ptr 030224 holds 003776 = resident:SPOP
030220  147417  	ROP NOOP
030221  003752  	STZ I ,B ,X -26
030222  147506  	ROP NOOP
030223  030104  	STF 104
030224  003776  	STZ I ,B ,X -2

; FERRO at 046120B, 13 words (to the next FILSYS label 046135B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

046120  021011  	STD I 11
046121  146145  	RADD CLD SL DA
046122  146131  	RADD CLD SB DD
046123  170006  	SAB 6
046124  135006  	JPL I 6		; -> 046132   ; ptr 046132 holds 003752 = resident:EMCOM/SPUSH
046125  135006  	JPL I 6		; -> 046133   ; ptr 046133 holds 016306 = resident:EOPCA
046126  060033  	ADD 33
046127  170772  	SAA -6
046130  125004  	JMP I 4		; -> 046134   ; ptr 046134 holds 003776 = resident:SPOP
046131  147417  	ROP NOOP
046132  003752  	STZ I ,B ,X -26
046133  016306  	STX ,X -72
046134  003776  	STZ I ,B ,X -2

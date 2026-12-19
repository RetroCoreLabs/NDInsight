; OCTAL at 040336B, 19 words (to the next FILSYS label 040361B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

040336  021014  	STD I 14
040337  146145  	RADD CLD SL DA
040340  146131  	RADD CLD SB DD
040341  170011  	SAB 11
040342  135011  	JPL I 11		; -> 040353   ; ptr 040353 holds 003752 = resident:EMCOM/SPUSH
040343  054013  	LDX 13
040344  146037  	RADD SB DX
040345  146106  	RADD CLD 0 DT
040346  135011  	JPL I 11		; -> 040357   ; ptr 040357 holds 040310 = MOCTA
040347  135011  	JPL I 11		; -> 040360   ; ptr 040360 holds 041013 = OUTST
040350  170767  	SAA -11
040351  125004  	JMP I 4		; -> 040355   ; ptr 040355 holds 003776 = resident:SPOP
040352  147417  	ROP NOOP
040353  003752  	STZ I ,B ,X -26
040354  030100  	STF 100
040355  003776  	STZ I ,B ,X -2
040356  000006  	STZ 6
040357  040310  	MIN -70
040360  041013  	MIN I 13

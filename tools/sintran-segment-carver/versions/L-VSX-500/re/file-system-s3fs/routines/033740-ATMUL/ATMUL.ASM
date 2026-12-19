; ATMUL at 033740B, 17 words (to the next FILSYS label 033761B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

033740  021015  	STD I 15
033741  146145  	RADD CLD SL DA
033742  146131  	RADD CLD SB DD
033743  170006  	SAB 6
033744  135012  	JPL I 12		; -> 033756   ; ptr 033756 holds 003752 = resident:EMCOM/SPUSH
033745  146151  	RADD CLD SA DD
033746  146105  	RADD CLD 0 DA
033747  146167  	RADD CLD ST DX
033750  146106  	RADD CLD 0 DT
033751  135006  	JPL I 6		; -> 033757   ; ptr 033757 holds 034006 = DDMUL
033752  020402  	STD ,B 2
033753  170772  	SAA -6
033754  125004  	JMP I 4		; -> 033760   ; ptr 033760 holds 003776 = resident:SPOP
033755  147417  	ROP NOOP
033756  003752  	STZ I ,B ,X -26
033757  034006  	LDF 6
033760  003776  	STZ I ,B ,X -2

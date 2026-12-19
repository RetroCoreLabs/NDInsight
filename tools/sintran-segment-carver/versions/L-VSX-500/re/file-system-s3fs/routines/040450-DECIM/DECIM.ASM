; DECIM at 040450B, 19 words (to the next FILSYS label 040473B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

040450  021040  	STD I 40
040451  146145  	RADD CLD SL DA
040452  146131  	RADD CLD SB DD
040453  170012  	SAB 12
040454  135035  	JPL I 35		; -> 040511   ; ptr 040511 holds 003752 = resident:EMCOM/SPUSH
040455  000411  	STZ ,B 11
040456  054037  	LDX 37
040457  146037  	RADD SB DX
040460  146106  	RADD CLD 0 DT
040461  135035  	JPL I 35		; -> 040516   ; ptr 040516 holds 040361 = MDECI
040462  044411  	LDA ,B 11
040463  131403  	JAF 3		; -> 040466
040464  135033  	JPL I 33		; -> 040517   ; ptr 040517 holds 041013 = OUTST
040465  124004  	JMP 4		; -> 040471
040466  044401  	LDA ,B 1
040467  146151  	RADD CLD SA DD
040470  135030  	JPL I 30		; -> 040520   ; ptr 040520 holds 041022 = SRTOU
040471  170766  	SAA -12
040472  125022  	JMP I 22		; -> 040514   ; ptr 040514 holds 003776 = resident:SPOP

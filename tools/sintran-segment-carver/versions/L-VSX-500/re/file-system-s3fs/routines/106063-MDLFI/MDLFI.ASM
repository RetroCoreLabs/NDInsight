; MDLFI at 106063B, 16 words (to the next FILSYS label 106103B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106063  174070  	BSET ZRO SSM
106064  174020  	BSET ZRO SSK
106065  021111  	STD I 111
106066  146145  	RADD CLD SL DA
106067  146131  	RADD CLD SB DD
106070  170125  	SAB 125
106071  135106  	JPL I 106		; -> 106177   ; ptr 106177 holds 003752 = resident:EMCOM/SPUSH
106072  175270  	BSKP ONE SSM
106073  124007  	JMP 7		; -> 106102
106074  175220  	BSKP ONE SSK
106075  124003  	JMP 3		; -> 106100
106076  170403  	SAA 3
106077  124002  	JMP 2		; -> 106101
106100  170402  	SAA 2
106101  124006  	JMP 6		; -> 106107
106102  175220  	BSKP ONE SSK

; 500WD at 107436B, 9 words (to the next FILSYS label 107447B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

107436  174220  	BSET ONE SSK
107437  021062  	STD I 62
107440  146145  	RADD CLD SL DA
107441  146131  	RADD CLD SB DD
107442  170022  	SAB 22
107443  135057  	JPL I 57		; -> 107522   ; ptr 107522 holds 003752 = resident:EMCOM/SPUSH
107444  170401  	SAA 1
107445  004421  	STA ,B 21
107446  124012  	JMP 12		; -> 107460

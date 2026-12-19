; XFCLO at 067602B, 8 words (to the next FILSYS label 067612B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

067602  021121  	STD I 121
067603  146145  	RADD CLD SL DA
067604  146131  	RADD CLD SB DD
067605  170164  	SAB 164
067606  135116  	JPL I 116		; -> 067724   ; ptr 067724 holds 003752 = resident:EMCOM/SPUSH
067607  170401  	SAA 1
067610  004442  	STA ,B 42
067611  124007  	JMP 7		; -> 067620

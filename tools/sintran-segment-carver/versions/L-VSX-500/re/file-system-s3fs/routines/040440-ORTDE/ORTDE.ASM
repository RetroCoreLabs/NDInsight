; ORTDE at 040440B, 8 words (to the next FILSYS label 040450B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

040440  021050  	STD I 50
040441  146145  	RADD CLD SL DA
040442  146131  	RADD CLD SB DD
040443  170012  	SAB 12
040444  135045  	JPL I 45		; -> 040511   ; ptr 040511 holds 003752 = resident:EMCOM/SPUSH
040445  171001  	SAT 1
040446  010411  	STT ,B 11
040447  124007  	JMP 7		; -> 040456

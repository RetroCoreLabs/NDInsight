; MSDIU at 160176B, 8 words (to the next FILSYS label 160206B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

160176  170401  	SAA 1
160177  021063  	STD I 63
160200  146145  	RADD CLD SL DA
160201  146131  	RADD CLD SB DD
160202  170022  	SAB 22
160203  135060  	JPL I 60		; -> 160263   ; ptr 160263 holds 003752 = resident:EMCOM/SPUSH
160204  004416  	STA ,B 16
160205  124022  	JMP 22		; -> 160227

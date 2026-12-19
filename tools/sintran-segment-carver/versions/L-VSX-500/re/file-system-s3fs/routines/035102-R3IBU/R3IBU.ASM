; R3IBU at 035102B, 8 words (to the next FILSYS label 035112B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

035102  021116  	STD I 116
035103  146145  	RADD CLD SL DA
035104  146131  	RADD CLD SB DD
035105  170011  	SAB 11
035106  135113  	JPL I 113		; -> 035221   ; ptr 035221 holds 003752 = resident:EMCOM/SPUSH
035107  170402  	SAA 2
035110  004410  	STA ,B 10
035111  124010  	JMP 10		; -> 035121

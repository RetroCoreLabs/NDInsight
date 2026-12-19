; CLADV at 035231B, 7 words (to the next FILSYS label 035240B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

035231  021124  	STD I 124
035232  146145  	RADD CLD SL DA
035233  146131  	RADD CLD SB DD
035234  170011  	SAB 11
035235  135121  	JPL I 121		; -> 035356   ; ptr 035356 holds 003752 = resident:EMCOM/SPUSH
035236  000410  	STZ ,B 10
035237  124020  	JMP 20		; -> 035257

; FWSPR at 166532B, 7 words (to the next FILSYS label 166541B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

166532  021042  	STD I 42
166533  146145  	RADD CLD SL DA
166534  146131  	RADD CLD SB DD
166535  170032  	SAB 32
166536  135037  	JPL I 37		; -> 166575   ; ptr 166575 holds 003752 = resident:EMCOM/SPUSH
166537  170404  	SAA 4
166540  124007  	JMP 7		; -> 166547

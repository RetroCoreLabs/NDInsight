; DEUFI at 155466B, 8 words (to the next FILSYS label 155476B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

155466  021076  	STD I 76
155467  146145  	RADD CLD SL DA
155470  146131  	RADD CLD SB DD
155471  170177  	SAB 177
155472  135073  	JPL I 73		; -> 155565   ; ptr 155565 holds 003752 = resident:EMCOM/SPUSH
155473  170777  	SAA -1
155474  004574  	STA ,B 174
155475  124017  	JMP 17		; -> 155514

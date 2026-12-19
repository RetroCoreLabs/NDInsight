; SETBL at 030164B, 17 words (to the next FILSYS label 030205B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030164  021016  	STD I 16
030165  146145  	RADD CLD SL DA
030166  146131  	RADD CLD SB DD
030167  170006  	SAB 6
030170  135013  	JPL I 13		; -> 030203   ; ptr 030203 holds 003752 = resident:EMCOM/SPUSH
030171  146076  	RADD SX DT
030172  173377  	AAT -1
030173  141076  	SKP IF DT GRE SX
030174  124004  	JMP 4		; -> 030200
030175  006000  	STA ,X 0
030176  173401  	AAX 1
030177  124374  	JMP -4		; -> 030173
030200  170772  	SAA -6
030201  125003  	JMP I 3		; -> 030204   ; ptr 030204 holds 003776 = resident:SPOP
030202  147417  	ROP NOOP
030203  003752  	STZ I ,B ,X -26
030204  003776  	STZ I ,B ,X -2

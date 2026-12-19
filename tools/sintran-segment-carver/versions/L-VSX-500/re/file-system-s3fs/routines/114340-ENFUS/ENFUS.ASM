; ENFUS at 114340B, 8 words (to the next FILSYS label 114350B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

114340  021104  	STD I 104
114341  146145  	RADD CLD SL DA
114342  146131  	RADD CLD SB DD
114343  170041  	SAB 41
114344  135101  	JPL I 101		; -> 114445   ; ptr 114445 holds 003752 = resident:EMCOM/SPUSH
114345  004440  	STA ,B 40
114346  170776  	SAA -2
114347  124037  	JMP 37		; -> 114406

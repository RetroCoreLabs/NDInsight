; SETTF at 106043B, 7 words (to the next FILSYS label 106052B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106043  021133  	STD I 133
106044  146145  	RADD CLD SL DA
106045  146131  	RADD CLD SB DD
106046  170125  	SAB 125
106047  135130  	JPL I 130		; -> 106177   ; ptr 106177 holds 003752 = resident:EMCOM/SPUSH
106050  170404  	SAA 4
106051  124036  	JMP 36		; -> 106107

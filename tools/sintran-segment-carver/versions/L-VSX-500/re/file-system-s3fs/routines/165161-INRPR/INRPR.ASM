; INRPR at 165161B, 6 words (to the next FILSYS label 165167B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165161  021107  	STD I 107
165162  146145  	RADD CLD SL DA
165163  146131  	RADD CLD SB DD
165164  170051  	SAB 51
165165  135104  	JPL I 104		; -> 165271   ; ptr 165271 holds 003752 = resident:EMCOM/SPUSH
165166  124031  	JMP 31		; -> 165217

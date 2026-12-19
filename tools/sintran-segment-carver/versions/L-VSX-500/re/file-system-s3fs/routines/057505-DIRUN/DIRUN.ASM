; DIRUN at 057505B, 18 words (to the next FILSYS label 057527B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

057505  021013  	STD I 13
057506  146145  	RADD CLD SL DA
057507  146131  	RADD CLD SB DD
057510  170006  	SAB 6
057511  135010  	JPL I 10		; -> 057521   ; ptr 057521 holds 003752 = resident:EMCOM/SPUSH
057512  054010  	LDX 10
057513  135010  	JPL I 10		; -> 057523   ; ptr 057523 holds 050124 = GDIRT
057514  135010  	JPL I 10		; -> 057524   ; ptr 057524 holds 000215 = resident:ER126/ERRFA
057515  135010  	JPL I 10		; -> 057525   ; ptr 057525 holds 010506 = resident:UNLOC/XUNLO
057516  170772  	SAA -6
057517  125007  	JMP I 7		; -> 057526   ; ptr 057526 holds 003776 = resident:SPOP
057520  147417  	ROP NOOP
057521  003752  	STZ I ,B ,X -26
057522  000003  	STZ 3
057523  050124  	LDT 124
057524  000215  	STZ -163
057525  010506  	STT ,B 106
057526  003776  	STZ I ,B ,X -2

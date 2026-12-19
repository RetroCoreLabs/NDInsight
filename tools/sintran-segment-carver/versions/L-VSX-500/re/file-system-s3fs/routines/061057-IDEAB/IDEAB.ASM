; IDEAB at 061057B, 10 words (to the next FILSYS label 061071B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

061057  021124  	STD I 124
061060  146145  	RADD CLD SL DA
061061  146131  	RADD CLD SB DD
061062  170032  	SAB 32
061063  135121  	JPL I 121		; -> 061204   ; ptr 061204 holds 003752 = resident:EMCOM/SPUSH
061064  146115  	RADD CLD SD DA
061065  004427  	STA ,B 27
061066  000407  	STZ ,B 7
061067  044116  	LDA 116
061070  124022  	JMP 22		; -> 061112

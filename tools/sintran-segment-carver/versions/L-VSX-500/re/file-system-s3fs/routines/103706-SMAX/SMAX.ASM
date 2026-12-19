; SMAX at 103706B, 10 words (to the next FILSYS label 103720B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

103706  021115  	STD I 115
103707  146145  	RADD CLD SL DA
103710  146131  	RADD CLD SB DD
103711  170006  	SAB 6
103712  135112  	JPL I 112		; -> 104024   ; ptr 104024 holds 003752 = resident:EMCOM/SPUSH
103713  011112  	STT I 112
103714  135112  	JPL I 112		; -> 104026   ; ptr 104026 holds 072620 = SMAXB
103715  124016  	JMP 16		; -> 103733
103716  040404  	MIN ,B 4
103717  124012  	JMP 12		; -> 103731

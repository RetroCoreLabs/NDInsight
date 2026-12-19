; DSHIN at 135711B, 18 words (to the next FILSYS label 135733B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

135711  054020  	LDX 20
135712  002000  	STZ ,X 0
135713  170430  	SAA 30
135714  006001  	STA ,X 1
135715  045015  	LDA I 15
135716  146151  	RADD CLD SA DD
135717  146105  	RADD CLD 0 DA
135720  022002  	STD ,X 2
135721  022004  	STD ,X 4
135722  022006  	STD ,X 6
135723  170777  	SAA -1
135724  006010  	STA ,X 10
135725  006011  	STA ,X 11
135726  002016  	STZ ,X 16
135727  002017  	STZ ,X 17
135730  146142  	EXIT
135731  041152  	MIN I 152
135732  004010  	STA 10

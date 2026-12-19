; TWODE at 040704B, 20 words (to the next FILSYS label 040730B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

040704  021014  	STD I 14
040705  146145  	RADD CLD SL DA
040706  146131  	RADD CLD SB DD
040707  170007  	SAB 7
040710  135011  	JPL I 11		; -> 040721   ; ptr 040721 holds 003752 = resident:EMCOM/SPUSH
040711  054014  	LDX 14
040712  146037  	RADD SB DX
040713  146106  	RADD CLD 0 DT
040714  135012  	JPL I 12		; -> 040726   ; ptr 040726 holds 040652 = MTWOD
040715  135012  	JPL I 12		; -> 040727   ; ptr 040727 holds 041013 = OUTST
040716  170771  	SAA -7
040717  125005  	JMP I 5		; -> 040724   ; ptr 040724 holds 003776 = resident:SPOP
040720  147417  	ROP NOOP
040721  003752  	STZ I ,B ,X -26
040722  030100  	STF 100
040723  000012  	STZ 12
040724  003776  	STZ I ,B ,X -2
040725  000006  	STZ 6
040726  040652  	MIN ,B -126
040727  041013  	MIN I 13

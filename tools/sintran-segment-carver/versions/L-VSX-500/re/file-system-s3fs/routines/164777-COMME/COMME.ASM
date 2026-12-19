; COMME at 164777B, 18 words (to the next FILSYS label 165021B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164777  146035  	RADD SB DA
165000  171401  	SAX 1
165001  006406  	STA ,X ,B 6
165002  000410  	STZ ,B 10
165003  044024  	LDA 24
165004  146035  	RADD SB DA
165005  153125  	MON 125		; ForceRelease / PRLRS (125B)
165006  045014  	LDA I 14
165007  135021  	JPL I 21		; -> 165030   ; ptr 165030 holds 010506 = resident:UNLOC/XUNLO
165010  040404  	MIN ,B 4
165011  170765  	SAA -13
165012  125017  	JMP I 17		; -> 165031   ; ptr 165031 holds 003776 = resident:SPOP
165013  004402  	STA ,B 2
165014  124375  	JMP -3		; -> 165011
165015  147417  	ROP NOOP
165016  003752  	STZ I ,B ,X -26
165017  053047  	LDT I ,X 47
165020  043343  	MIN I ,X -35

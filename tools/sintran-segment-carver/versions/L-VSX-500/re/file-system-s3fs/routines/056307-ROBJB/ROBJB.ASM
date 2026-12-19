; ROBJB at 056307B, 15 words (to the next FILSYS label 056326B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

056307  021012  	STD I 12
056310  146145  	RADD CLD SL DA
056311  146131  	RADD CLD SB DD
056312  170006  	SAB 6
056313  135007  	JPL I 7		; -> 056322   ; ptr 056322 holds 003752 = resident:EMCOM/SPUSH
056314  135007  	JPL I 7		; -> 056323   ; ptr 056323 holds 055563 = FOBJB
056315  046000  	LDA ,X 0
056316  135006  	JPL I 6		; -> 056324   ; ptr 056324 holds 010506 = resident:UNLOC/XUNLO
056317  170772  	SAA -6
056320  125005  	JMP I 5		; -> 056325   ; ptr 056325 holds 003776 = resident:SPOP
056321  147417  	ROP NOOP
056322  003752  	STZ I ,B ,X -26
056323  055563  	LDX I ,B 163
056324  010506  	STT ,B 106
056325  003776  	STZ I ,B ,X -2

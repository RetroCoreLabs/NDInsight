; GSYSI at 055540B, 19 words (to the next FILSYS label 055563B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

055540  021016  	STD I 16
055541  146145  	RADD CLD SL DA
055542  146131  	RADD CLD SB DD
055543  170006  	SAB 6
055544  135013  	JPL I 13		; -> 055557   ; ptr 055557 holds 003752 = resident:EMCOM/SPUSH
055545  054013  	LDX 13
055546  135013  	JPL I 13		; -> 055561   ; ptr 055561 holds 054527 = GMUSI
055547  124005  	JMP 5		; -> 055554
055550  010401  	STT ,B 1
055551  040404  	MIN ,B 4
055552  170772  	SAA -6
055553  125007  	JMP I 7		; -> 055562   ; ptr 055562 holds 003776 = resident:SPOP
055554  004402  	STA ,B 2
055555  124375  	JMP -3		; -> 055552
055556  147417  	ROP NOOP
055557  003752  	STZ I ,B ,X -26
055560  010017  	STT 17
055561  054527  	LDX ,B 127
055562  003776  	STZ I ,B ,X -2

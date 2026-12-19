; ACNAM at 165073B, 13 words (to the next FILSYS label 165110B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165073  040404  	MIN ,B 4
165074  170770  	SAA -10
165075  125015  	JMP I 15		; -> 165112   ; ptr 165112 holds 003776 = resident:SPOP
165076  004402  	STA ,B 2
165077  124375  	JMP -3		; -> 165074
165100  147417  	ROP NOOP
165101  003752  	STZ I ,B ,X -26
165102  053047  	LDT I ,X 47
165103  043343  	MIN I ,X -35
165104  044777  	LDA ,B -1
165105  120022  	MPY 22
165106  010500  	STT ,B 100
165107  004172  	STA 172

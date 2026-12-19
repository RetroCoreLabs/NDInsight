; RUSPW at 053217B, 20 words (to the next FILSYS label 053243B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

053217  021017  	STD I 17
053220  146145  	RADD CLD SL DA
053221  146131  	RADD CLD SB DD
053222  170006  	SAB 6
053223  135014  	JPL I 14		; -> 053237   ; ptr 053237 holds 003752 = resident:EMCOM/SPUSH
053224  135014  	JPL I 14		; -> 053240   ; ptr 053240 holds 053246 = RUSER
053225  124007  	JMP 7		; -> 053234
053226  056036  	LDX ,X 36
053227  135012  	JPL I 12		; -> 053241   ; ptr 053241 holds 053721 = RUSEB
053230  014402  	STX ,B 2
053231  040404  	MIN ,B 4
053232  170772  	SAA -6
053233  125007  	JMP I 7		; -> 053242   ; ptr 053242 holds 003776 = resident:SPOP
053234  004402  	STA ,B 2
053235  124375  	JMP -3		; -> 053232
053236  147417  	ROP NOOP
053237  003752  	STZ I ,B ,X -26
053240  053246  	LDT I ,X -132
053241  053721  	LDT I ,B ,X -57
053242  003776  	STZ I ,B ,X -2

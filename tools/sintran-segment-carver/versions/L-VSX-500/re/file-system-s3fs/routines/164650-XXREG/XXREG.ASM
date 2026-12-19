; XXREG at 164650B, 8 words (to the next FILSYS label 164660B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164650  000160  	STZ 160
164651  170401  	SAA 1
164652  004556  	STA ,B 156
164653  054415  	LDX ,B 15
164654  046044  	LDA ,X 44
164655  175025  	BSKP ZRO 20 DA
164656  124002  	JMP 2		; -> 164660
164657  000556  	STZ ,B 156

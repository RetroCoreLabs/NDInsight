; GNAMA at 030235B, 8 words (to the next FILSYS label 030245B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030235  146157  	RADD CLD SA DX
030236  146165  	RADD CLD ST DA
030237  120004  	MPY 4
030240  060004  	ADD 4
030241  144075  	SWAP SX DA
030242  146142  	EXIT
030243  000016  	STZ 16
030244  127510  	JMP I ,B ,X 110		; -> 030354

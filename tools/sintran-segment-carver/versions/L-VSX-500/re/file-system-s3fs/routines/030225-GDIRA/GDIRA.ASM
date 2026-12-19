; GDIRA at 030225B, 8 words (to the next FILSYS label 030235B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030225  146157  	RADD CLD SA DX
030226  146165  	RADD CLD ST DA
030227  120004  	MPY 4
030230  060004  	ADD 4
030231  144075  	SWAP SX DA
030232  146142  	EXIT
030233  000030  	STZ 30
030234  130143  	JAP 143		; -> 030377

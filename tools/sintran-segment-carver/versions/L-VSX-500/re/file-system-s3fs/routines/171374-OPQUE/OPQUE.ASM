; OPQUE at 171374B, 9 words (to the next FILSYS label 171405B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

171374  146156  	RADD CLD SA DT
171375  146145  	RADD CLD SL DA
171376  004461  	STA ,B 61
171377  146164  	RADD CLD ST DL
171400  054154  	LDX 154
171401  146037  	RADD SB DX
171402  144024  	SWAP SP DL
171403  153065  	MON 65		; ErrorMessage / QERMS (65B)
171404  125461  	JMP I ,B 61		; -> 171465

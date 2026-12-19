; UTTEX at 171606B, 4 words (to the next FILSYS label 171612B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

171606  146107  	RADD CLD 0 DX
171607  044056  	LDA 56
171610  141075  	SKP IF DA GRE SX
171611  124015  	JMP 15		; -> 171626

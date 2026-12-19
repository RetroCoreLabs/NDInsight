; IOPA1 at 164615B, 4 words (to the next FILSYS label 164621B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164615  006026  	STA ,X 26
164616  146105  	RADD CLD 0 DA
164617  146151  	RADD CLD SA DD
164620  022060  	STD ,X 60

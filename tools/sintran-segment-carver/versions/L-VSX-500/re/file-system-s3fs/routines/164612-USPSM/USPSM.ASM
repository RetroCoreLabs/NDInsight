; USPSM at 164612B, 3 words (to the next FILSYS label 164615B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164612  054415  	LDX ,B 15
164613  046026  	LDA ,X 26
164614  174145  	BSET ZRO 140 DA

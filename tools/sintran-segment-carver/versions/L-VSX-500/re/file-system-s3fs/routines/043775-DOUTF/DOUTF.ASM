; DOUTF at 043775B, 3 words (to the next FILSYS label 044000B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043775  051506  	LDT I ,B 106
043776  047525  	LDA I ,B ,X 125
043777  052120  	LDT ,X 120

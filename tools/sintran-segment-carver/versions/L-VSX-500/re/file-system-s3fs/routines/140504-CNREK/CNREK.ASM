; CNREK at 140504B, 4 words (to the next FILSYS label 140510B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

140504  141056  	SKP IF DT GRE SA
140505  124115  	JMP 115		; -> 140622
140506  050426  	LDT ,B 26
140507  044421  	LDA ,B 21

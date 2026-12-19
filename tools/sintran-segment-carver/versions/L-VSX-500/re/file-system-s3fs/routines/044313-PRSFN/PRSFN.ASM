; PRSFN at 044313B, 18 words (to the next FILSYS label 044335B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044313  051501  	LDT I ,B 101
044314  050122  	LDT 122
044315  044516  	LDA ,B 116
044316  052111  	LDT ,X 111
044317  047107  	LDA I ,X 107
044320  020116  	STD 116
044321  040515  	MIN ,B 115
044322  042440  	MIN ,X ,B 40
044323  047506  	LDA I ,B ,X 106
044324  020123  	STD 123
044325  050117  	LDT 117
044326  047514  	LDA I ,B ,X 114
044327  044516  	LDA ,B 116
044330  043440  	MIN I ,B ,X 40
044331  043111  	MIN I ,X 111
044332  046105  	LDA ,X 105
044333  051477  	LDT I ,B 77
044334  020047  	STD 47

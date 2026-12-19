; PFOID at 044532B, 17 words (to the next FILSYS label 044553B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044532  054040  	LDX 40
044533  051520  	LDT I ,B 120
044534  047517  	LDA I ,B ,X 117
044535  046111  	LDA ,X 111
044536  047107  	LDA I ,X 107
044537  020106  	STD 106
044540  047522  	LDA I ,B ,X 122
044541  046440  	LDA ,X ,B 40
044542  044504  	LDA ,B 104
044543  042516  	MIN ,X ,B 116
044544  052111  	LDT ,X 111
044545  043111  	MIN I ,X 111
044546  041501  	MIN I ,B 101
044547  052111  	LDT ,X 111
044550  047516  	LDA I ,B ,X 116
044551  035040  	LDF I 40
044552  023400  	STD I ,B ,X 0

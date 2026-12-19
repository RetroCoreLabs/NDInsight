; DPPAW at 044605B, 11 words (to the next FILSYS label 044620B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044605  050120  	LDT 120
044606  050122  	LDT 122
044607  047512  	LDA I ,B ,X 112
044610  042503  	MIN ,X ,B 103
044611  052040  	LDT ,X 40
044612  050101  	LDT 101
044613  051523  	LDT I ,B 123
044614  053517  	LDT I ,B ,X 117
044615  051104  	LDT I 104
044616  035040  	LDF I 40
044617  023400  	STD I ,B ,X 0

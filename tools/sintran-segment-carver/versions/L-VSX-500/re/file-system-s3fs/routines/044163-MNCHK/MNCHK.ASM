; MNCHK at 044163B, 9 words (to the next FILSYS label 044174B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044163  051501  	LDT I ,B 101
044164  046501  	LDA ,X ,B 101
044165  047125  	LDA I ,X 125
044166  040514  	MIN ,B 114
044167  020103  	STD 103
044170  044105  	LDA 105
044171  041513  	MIN I ,B 113
044172  037440  	LDF I ,B ,X 40
044173  023400  	STD I ,B ,X 0

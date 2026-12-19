; PINAP at 044463B, 11 words (to the next FILSYS label 044476B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044463  051501  	LDT I ,B 101
044464  044516  	LDA ,B 116
044465  051505  	LDT I ,B 105
044466  051124  	LDT I 124
044467  020117  	STD 117
044470  051040  	LDT I 40
044471  040520  	MIN ,B 120
044472  050105  	LDT 105
044473  047104  	LDA I ,X 104
044474  037440  	LDF I ,B ,X 40
044475  023400  	STD I ,B ,X 0

; DDIRN at 043221B, 10 words (to the next FILSYS label 043233B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043221  051501  	LDT I ,B 101
043222  042111  	MIN ,X 111
043223  051105  	LDT I 105
043224  041524  	MIN I ,B 124
043225  047522  	LDA I ,B ,X 122
043226  054440  	LDX ,B 40
043227  047101  	LDA I ,X 101
043230  046505  	LDA ,X ,B 105
043231  035040  	LDF I 40
043232  023400  	STD I ,B ,X 0

; DOLDD at 043233B, 12 words (to the next FILSYS label 043247B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043233  051501  	LDT I ,B 101
043234  047514  	LDA I ,B ,X 114
043235  042040  	MIN ,X 40
043236  042111  	MIN ,X 111
043237  051105  	LDT I 105
043240  041524  	MIN I ,B 124
043241  047522  	LDA I ,B ,X 122
043242  054440  	LDX ,B 40
043243  047101  	LDA I ,X 101
043244  046505  	LDA ,X ,B 105
043245  035040  	LDF I 40
043246  023400  	STD I ,B ,X 0

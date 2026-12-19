; DNEWD at 043247B, 12 words (to the next FILSYS label 043263B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043247  051501  	LDT I ,B 101
043250  047105  	LDA I ,X 105
043251  053440  	LDT I ,B ,X 40
043252  042111  	MIN ,X 111
043253  051105  	LDT I 105
043254  041524  	MIN I ,B 124
043255  047522  	LDA I ,B ,X 122
043256  054440  	LDX ,B 40
043257  047101  	LDA I ,X 101
043260  046505  	LDA ,X ,B 105
043261  035040  	LDF I 40
043262  023400  	STD I ,B ,X 0

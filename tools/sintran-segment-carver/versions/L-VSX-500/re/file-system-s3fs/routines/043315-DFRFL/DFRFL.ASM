; DFRFL at 043315B, 15 words (to the next FILSYS label 043334B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043315  051501  	LDT I ,B 101
043316  043111  	MIN I ,X 111
043317  054105  	LDX 105
043320  042050  	MIN ,X 50
043321  043051  	MIN I ,X 51
043322  020117  	STD 117
043323  051040  	LDT I 40
043324  051105  	LDT I 105
043325  046517  	LDA ,X ,B 117
043326  053101  	LDT I ,X 101
043327  041114  	MIN I 114
043330  042450  	MIN ,X ,B 50
043331  051051  	LDT I 51
043332  035040  	LDF I 40
043333  023400  	STD I ,B ,X 0

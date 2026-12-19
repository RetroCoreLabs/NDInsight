; SDLOG at 043303B, 10 words (to the next FILSYS label 043315B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043303  044504  	LDA ,B 104
043304  042105  	MIN ,X 105
043305  053111  	LDT I ,X 111
043306  041505  	MIN I ,B 105
043307  020123  	STD 123
043310  052502  	LDT ,X ,B 102
043311  026525  	LDD ,X ,B 125
043312  047111  	LDA I ,X 111
043313  052072  	LDT ,X 72
043314  020047  	STD 47

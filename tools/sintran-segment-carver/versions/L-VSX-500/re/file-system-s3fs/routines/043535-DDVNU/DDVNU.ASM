; DDVNU at 043535B, 12 words (to the next FILSYS label 043551B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043535  044502  	LDA ,B 102
043536  042105  	MIN ,X 105
043537  053111  	LDT I ,X 111
043540  041505  	MIN I ,B 105
043541  020116  	STD 116
043542  052515  	LDT ,X ,B 115
043543  041105  	MIN I 105
043544  051040  	LDT I 40
043545  024117  	LDD 117
043546  041524  	MIN I ,B 124
043547  024472  	LDD ,B 72
043550  020047  	STD 47

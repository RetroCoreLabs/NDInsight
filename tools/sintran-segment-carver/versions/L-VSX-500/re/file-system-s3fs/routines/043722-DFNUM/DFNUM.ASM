; DFNUM at 043722B, 11 words (to the next FILSYS label 043735B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043722  044502  	LDA ,B 102
043723  043111  	MIN I ,X 111
043724  046105  	LDA ,X 105
043725  020116  	STD 116
043726  052515  	LDT ,X ,B 115
043727  041105  	MIN I 105
043730  051040  	LDT I 40
043731  024117  	LDD 117
043732  041524  	MIN I ,B 124
043733  024472  	LDD ,B 72
043734  020047  	STD 47

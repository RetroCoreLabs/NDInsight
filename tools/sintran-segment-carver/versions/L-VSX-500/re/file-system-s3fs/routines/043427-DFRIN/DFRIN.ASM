; DFRIN at 043427B, 8 words (to the next FILSYS label 043437B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043427  051501  	LDT I ,B 101
043430  043122  	MIN I ,X 122
043431  044505  	LDA ,B 105
043432  047104  	LDA I ,X 104
043433  020116  	STD 116
043434  040515  	MIN ,B 115
043435  042472  	MIN ,X ,B 72
043436  020047  	STD 47

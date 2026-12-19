; VONA at 044174B, 8 words (to the next FILSYS label 044204B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044174  051501  	LDT I ,B 101
044175  053117  	LDT I ,X 117
044176  046125  	LDA ,X 125
044177  046505  	LDA ,X ,B 105
044200  020116  	STD 116
044201  040515  	MIN ,B 115
044202  042472  	MIN ,X ,B 72
044203  020047  	STD 47

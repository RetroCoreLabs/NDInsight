; DDESD at 044020B, 13 words (to the next FILSYS label 044035B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044020  051501  	LDT I ,B 101
044021  042105  	MIN ,X 105
044022  051524  	LDT I ,B 124
044023  044516  	LDA ,B 116
044024  040524  	MIN ,B 124
044025  044517  	LDA ,B 117
044026  047040  	LDA I ,X 40
044027  042111  	MIN ,X 111
044030  051105  	LDT I 105
044031  041524  	MIN I ,B 124
044032  047522  	LDA I ,B ,X 122
044033  054472  	LDX ,B 72
044034  020047  	STD 47

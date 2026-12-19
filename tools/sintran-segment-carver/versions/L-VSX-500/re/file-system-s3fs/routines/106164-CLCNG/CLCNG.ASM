; CLCNG at 106164B, 4 words (to the next FILSYS label 106170B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106164  135023  	JPL I 23		; -> 106207   ; ptr 106207 holds 120236 = MSTMP
106165  124007  	JMP 7		; -> 106174
106166  124003  	JMP 3		; -> 106171
106167  135021  	JPL I 21		; -> 106210   ; ptr 106210 holds 120233 = MSTRM

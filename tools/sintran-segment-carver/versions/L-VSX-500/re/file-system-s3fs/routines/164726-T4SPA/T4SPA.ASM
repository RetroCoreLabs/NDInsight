; T4SPA at 164726B, 3 words (to the next FILSYS label 164731B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164726  125013  	JMP I 13		; -> 164741   ; ptr 164741 holds 164214 = DELES+44
164727  044013  	LDA 13
164730  124354  	JMP -24		; -> 164704

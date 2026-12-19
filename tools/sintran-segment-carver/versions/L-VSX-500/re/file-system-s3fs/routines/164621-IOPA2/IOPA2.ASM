; IOPA2 at 164621B, 4 words (to the next FILSYS label 164625B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164621  022064  	STD ,X 64
164622  124027  	JMP 27		; -> 164651
164623  034062  	LDF 62
164624  164706  	IOX 706

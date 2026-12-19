; ILDWD at 106174B, 2 words (to the next FILSYS label 106176B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106174  004402  	STA ,B 2
106175  124375  	JMP -3		; -> 106172

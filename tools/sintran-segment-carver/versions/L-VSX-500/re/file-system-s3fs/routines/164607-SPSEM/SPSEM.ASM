; SPSEM at 164607B, 3 words (to the next FILSYS label 164612B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164607  044041  	LDA 41
164610  146035  	RADD SB DA
164611  153125  	MON 125		; ForceRelease / PRLRS (125B)

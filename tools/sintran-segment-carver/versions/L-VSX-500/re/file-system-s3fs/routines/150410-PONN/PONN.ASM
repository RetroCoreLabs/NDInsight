; PONN at 150410B, 2 words (to the next FILSYS label 150412B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

150410  054054  	LDX 54
150411  135054  	JPL I 54		; -> 150465   ; ptr 150465 holds 050121 = GDDRT

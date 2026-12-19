; UNLQ at 026277B, 3 words (to the next FILSYS label 026302B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026277  044005  	LDA 5
026300  153123  	MON 123		; ReleaseResource / RELES (123B)
026301  146142  	EXIT

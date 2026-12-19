; DUFQU at 044553B, 3 words (to the next FILSYS label 044556B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

044553  051501  	LDT I ,B 101
044554  037440  	LDF I ,B ,X 40
044555  023400  	STD I ,B ,X 0

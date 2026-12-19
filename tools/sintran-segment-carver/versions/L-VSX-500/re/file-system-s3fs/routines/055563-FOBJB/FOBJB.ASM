; FOBJB at 055563B, 3 words (to the next FILSYS label 055566B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

055563  054002  	LDX 2
055564  146142  	EXIT
055565  007635  	STA I ,B ,X -143

; OUSTR at 165025B, 5 words (to the next FILSYS label 165032B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165025  120025  	MPY 25
165026  000010  	STZ 10
165027  000006  	STZ 6
165030  010506  	STT ,B 106
165031  003776  	STZ I ,B ,X -2

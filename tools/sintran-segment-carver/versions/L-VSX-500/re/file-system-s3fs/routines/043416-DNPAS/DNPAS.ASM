; DNPAS at 043416B, 9 words (to the next FILSYS label 043427B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043416  050040  	LDT 40
043417  047105  	LDA I ,X 105
043420  053440  	LDT I ,B ,X 40
043421  050101  	LDT 101
043422  051523  	LDT I ,B 123
043423  053517  	LDT I ,B ,X 117
043424  051104  	LDT I 104
043425  035040  	LDF I 40
043426  023400  	STD I ,B ,X 0

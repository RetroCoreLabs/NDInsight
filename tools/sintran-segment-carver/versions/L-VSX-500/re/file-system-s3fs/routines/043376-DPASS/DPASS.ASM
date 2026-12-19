; DPASS at 043376B, 7 words (to the next FILSYS label 043405B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043376  050040  	LDT 40
043377  050101  	LDT 101
043400  051523  	LDT I ,B 123
043401  053517  	LDT I ,B ,X 117
043402  051104  	LDT I 104
043403  035040  	LDF I 40
043404  023400  	STD I ,B ,X 0

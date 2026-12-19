; TBYTS at 164740B, 3 words (to the next FILSYS label 164743B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164740  034062  	LDF 62
164741  164214  	IOX 214	; TERM18 Read (Returns 0) (Read)
164742  000211  	STZ -167

; RSPQB at 034305B, 14 words (to the next FILSYS label 034323B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034305  021010  	STD I 10
034306  146145  	RADD CLD SL DA
034307  146131  	RADD CLD SB DD
034310  170006  	SAB 6
034311  135005  	JPL I 5		; -> 034316   ; ptr 034316 holds 003752 = resident:EMCOM/SPUSH
034312  135010  	JPL I 10		; -> 034322   ; ptr 034322 holds 035112 = R3BUF
034313  124370  	JMP -10		; -> 034303
034314  124365  	JMP -13		; -> 034301
034315  147417  	ROP NOOP
034316  003752  	STZ I ,B ,X -26
034317  002000  	STZ ,X 0
034320  034643  	LDF ,B -135
034321  003776  	STZ I ,B ,X -2
034322  035112  	LDF I 112
